import 'package:flutter/material.dart';

import '../controller.dart';
import '../models.dart';
import '../widgets.dart';

class PostDetailPage extends StatefulWidget {
  const PostDetailPage({super.key, required this.controller, required this.post});

  final SocialController controller;
  final Post post;

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    if (widget.controller.addComment(widget.post, _text.text)) {
      _text.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final post = widget.post;
    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: AnimatedBuilder(
        animation: c,
        builder: (context, _) {
          final comments = post.comments;
          return Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  children: <Widget>[
                    PostCard(controller: c, post: post, inDetail: true),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(
                        'Comments (${comments.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (comments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('No comments yet. Be the first!',
                              style: TextStyle(color: Colors.grey)),
                        ),
                      ),
                    for (final cm in comments)
                      ListTile(
                        leading: GestureDetector(
                          onTap: () => openProfile(context, c, cm.author),
                          child: Avatar(user: cm.author, radius: 16),
                        ),
                        title: Text('${cm.author.name} · ${timeAgo(cm.createdAt)}',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: Text(cm.text),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const ValueKey('comment_field'),
                          controller: _text,
                          maxLength: kMaxPostLength,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Add a comment...',
                            counterText: '',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('send_comment'),
                        tooltip: 'Send',
                        icon: const Icon(Icons.send),
                        onPressed: _send,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
