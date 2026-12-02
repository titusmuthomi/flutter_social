import 'package:flutter/material.dart';

import 'controller.dart';
import 'models.dart';
import 'pages/post_detail_page.dart';
import 'pages/profile_page.dart';
import 'pages/story_page.dart';

String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inSeconds < 60) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';
  return '${diff.inDays ~/ 7}w';
}

String compactCount(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
  return '$n';
}

void openProfile(BuildContext context, SocialController c, User user) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => ProfilePage(controller: c, user: user),
  ));
}

void openPost(BuildContext context, SocialController c, Post post) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PostDetailPage(controller: c, post: post),
  ));
}

void openStory(BuildContext context, SocialController c, User user) {
  c.markStoryViewed(user);
  Navigator.of(context).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => StoryPage(user: user),
  ));
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.user, this.radius = 20});

  final User user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: user.color,
      child: Text(
        user.initial,
        style: TextStyle(color: Colors.white, fontSize: radius * 0.9),
      ),
    );
  }
}

class PostImageView extends StatelessWidget {
  const PostImageView({super.key, required this.image, this.aspectRatio = 4 / 3});

  final PostImage image;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: image.colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(image.icon, size: 56, color: Colors.white.withOpacity(0.9)),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

/// Horizontal row of story rings.
class StoriesRow extends StatelessWidget {
  const StoriesRow({super.key, required this.controller});

  final SocialController controller;

  @override
  Widget build(BuildContext context) {
    final users = controller.storyUsers;
    return SizedBox(
      height: 96,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: users.length,
        itemBuilder: (context, i) {
          final u = users[i];
          final viewed = controller.hasViewedStory(u);
          return InkWell(
            key: ValueKey('story_${u.id}'),
            onTap: () => openStory(context, controller, u),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: viewed ? Colors.grey.shade400 : Colors.pink,
                        width: 2.5,
                      ),
                    ),
                    child: Avatar(user: u, radius: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.isMe(u) ? 'Your story' : u.name.split(' ').first,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.controller,
    required this.post,
    this.inDetail = false,
  });

  final SocialController controller;
  final Post post;

  /// When true the card is shown on the detail page: tapping does not push
  /// another detail page and deleting pops the page.
  final bool inDetail;

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text('This cannot be undone.'),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    controller.deletePost(post);
    if (inDetail) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final author = post.author;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 0),
            child: Row(
              children: <Widget>[
                GestureDetector(
                  onTap: () => openProfile(context, controller, author),
                  child: Avatar(user: author),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => openProfile(context, controller, author),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(author.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('${author.handle} · ${timeAgo(post.createdAt)}',
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                if (controller.isMe(author))
                  IconButton(
                    key: ValueKey('delete_${post.id}'),
                    tooltip: 'Delete post',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(context),
                  )
                else
                  const SizedBox(width: 8),
              ],
            ),
          ),
          InkWell(
            onTap: inDetail ? null : () => openPost(context, controller, post),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (post.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    child: Text(post.text),
                  ),
                if (post.image != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: PostImageView(image: post.image!),
                  ),
              ],
            ),
          ),
          Row(
            children: <Widget>[
              IconButton(
                key: ValueKey('like_${post.id}'),
                tooltip: post.liked ? 'Unlike' : 'Like',
                onPressed: () => controller.toggleLike(post),
                icon: Icon(
                  post.liked ? Icons.favorite : Icons.favorite_border,
                  color: post.liked ? Colors.red : null,
                ),
              ),
              Text('${post.likes}', key: ValueKey('likes_${post.id}')),
              IconButton(
                key: ValueKey('comment_${post.id}'),
                tooltip: 'Comments',
                onPressed: inDetail ? null : () => openPost(context, controller, post),
                icon: const Icon(Icons.chat_bubble_outline),
              ),
              Text('${post.comments.length}'),
              const Spacer(),
              IconButton(
                key: ValueKey('save_${post.id}'),
                tooltip: post.saved ? 'Remove bookmark' : 'Bookmark',
                onPressed: () => controller.toggleSaved(post),
                icon: Icon(post.saved ? Icons.bookmark : Icons.bookmark_border),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
