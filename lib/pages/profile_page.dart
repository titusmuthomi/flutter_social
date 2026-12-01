import 'package:flutter/material.dart';

import '../controller.dart';
import '../models.dart';
import '../widgets.dart';

/// Profile of any user. When [isTab] is true it is embedded in the bottom
/// navigation and has no app bar of its own.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.controller,
    required this.user,
    this.isTab = false,
  });

  final SocialController controller;
  final User user;
  final bool isTab;

  @override
  Widget build(BuildContext context) {
    final body = AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final posts = controller.postsBy(user);
        return CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(child: _header(context, posts.length)),
            if (posts.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: EmptyState(
                      icon: Icons.photo_library_outlined,
                      message: 'No posts yet.'),
                ),
              )
            else
              SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => PostTile(
                    post: posts[i],
                    onTap: () => openPost(context, controller, posts[i]),
                  ),
                  childCount: posts.length,
                ),
              ),
          ],
        );
      },
    );
    if (isTab) return body;
    return Scaffold(appBar: AppBar(title: Text(user.handle)), body: body);
  }

  Widget _header(BuildContext context, int postCount) {
    final isMe = controller.isMe(user);
    final following = controller.isFollowing(user);
    Widget stat(String label, int n) => Expanded(
          child: Column(
            children: <Widget>[
              Text(compactCount(n),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: <Widget>[
          Avatar(user: user, radius: 40),
          const SizedBox(height: 12),
          Text(user.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(user.handle, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Text(user.bio, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Row(children: <Widget>[
            stat('Posts', postCount),
            stat('Followers', controller.followersOf(user)),
            stat('Following', controller.followingOf(user)),
          ]),
          const SizedBox(height: 16),
          if (!isMe)
            SizedBox(
              width: double.infinity,
              child: following
                  ? OutlinedButton(
                      key: const ValueKey('follow_button'),
                      onPressed: () => controller.toggleFollow(user),
                      child: const Text('Following'),
                    )
                  : ElevatedButton(
                      key: const ValueKey('follow_button'),
                      onPressed: () => controller.toggleFollow(user),
                      child: const Text('Follow'),
                    ),
            ),
        ],
      ),
    );
  }
}

/// Square thumbnail of a post (image, or text on a tinted background).
class PostTile extends StatelessWidget {
  const PostTile({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: post.image != null
          ? PostImageView(image: post.image!, aspectRatio: 1)
          : Container(
              color: post.author.color.withOpacity(0.15),
              padding: const EdgeInsets.all(8),
              child: Text(post.text,
                  maxLines: 5, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12)),
            ),
    );
  }
}
