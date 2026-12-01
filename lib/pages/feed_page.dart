import 'package:flutter/material.dart';

import '../controller.dart';
import '../widgets.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key, required this.controller});

  final SocialController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final posts = controller.posts;
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: posts.isEmpty ? 2 : posts.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) return StoriesRow(controller: controller);
              if (posts.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: EmptyState(
                    icon: Icons.dynamic_feed,
                    message: 'No posts yet.\nTap the pencil to write the first one.',
                  ),
                );
              }
              return PostCard(controller: controller, post: posts[i - 1]);
            },
          ),
        );
      },
    );
  }
}
