import 'package:flutter/material.dart';

void main() {
  runApp(const SocialApp());
}

class SocialApp extends StatelessWidget {
  const SocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Social',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const FeedPage(),
    );
  }
}

class Post {
  Post({
    required this.author,
    required this.handle,
    required this.text,
    required this.color,
    this.likes = 0,
    this.comments = 0,
    this.liked = false,
  });

  final String author;
  final String handle;
  final String text;
  final Color color;
  int likes;
  int comments;
  bool liked;
}

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final List<Post> _posts = <Post>[
    Post(
      author: 'Ada Lovelace',
      handle: '@ada',
      text: 'Just finished my first Flutter layout. Everything is a widget!',
      color: Colors.purple,
      likes: 12,
      comments: 3,
    ),
    Post(
      author: 'Grace Hopper',
      handle: '@grace',
      text: 'Hot reload is the nicest debugging tool I have ever used.',
      color: Colors.teal,
      likes: 8,
      comments: 1,
    ),
    Post(
      author: 'Alan Turing',
      handle: '@alan',
      text: 'Building a social media UI to learn Flutter 101.',
      color: Colors.orange,
      likes: 21,
      comments: 5,
    ),
  ];

  void _toggleLike(Post post) {
    setState(() {
      post.liked = !post.liked;
      post.likes += post.liked ? 1 : -1;
    });
  }

  Future<void> _newPost() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New post'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(hintText: "What's happening?"),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Post'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty || !mounted) return;
    setState(() {
      _posts.insert(
        0,
        Post(author: 'You', handle: '@you', text: text, color: Colors.blue),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Social')),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          return PostCard(post: post, onLike: () => _toggleLike(post));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _newPost,
        tooltip: 'New post',
        child: const Icon(Icons.edit),
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, required this.onLike});

  final Post post;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: post.color,
                  child: Text(
                    post.author[0],
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  post.author,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 6),
                Text(post.handle, style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            Text(post.text),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                IconButton(
                  tooltip: 'Like',
                  onPressed: onLike,
                  icon: Icon(
                    post.liked ? Icons.favorite : Icons.favorite_border,
                    color: post.liked ? Colors.red : null,
                  ),
                ),
                Text('${post.likes}'),
                const SizedBox(width: 16),
                const Icon(Icons.chat_bubble_outline, size: 20),
                const SizedBox(width: 6),
                Text('${post.comments}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
