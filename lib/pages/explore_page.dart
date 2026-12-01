import 'package:flutter/material.dart';

import '../controller.dart';
import '../models.dart';
import '../widgets.dart';
import 'profile_page.dart';

/// Search people and posts; shows a grid of all posts when the query is empty.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.controller});

  final SocialController controller;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            key: const ValueKey('search_field'),
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search people and posts',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: c,
            builder: (context, _) {
              final users = _query.isEmpty
                  ? const <User>[]
                  : c.users
                      .where((u) =>
                          u.name.toLowerCase().contains(_query) ||
                          u.handle.toLowerCase().contains(_query))
                      .toList();
              final posts = c.posts
                  .where((p) =>
                      _query.isEmpty || p.text.toLowerCase().contains(_query))
                  .toList();
              if (users.isEmpty && posts.isEmpty) {
                return const EmptyState(
                    icon: Icons.search_off, message: 'No results found.');
              }
              return CustomScrollView(
                slivers: <Widget>[
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final u = users[i];
                        return ListTile(
                          leading: Avatar(user: u),
                          title: Text(u.name),
                          subtitle: Text(u.handle),
                          onTap: () => openProfile(context, c, u),
                        );
                      },
                      childCount: users.length,
                    ),
                  ),
                  SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 2,
                      crossAxisSpacing: 2,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => PostTile(
                        post: posts[i],
                        onTap: () => openPost(context, c, posts[i]),
                      ),
                      childCount: posts.length,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
