import 'package:flutter/material.dart';

import 'models.dart';

/// Maximum number of characters in a post or comment.
const int kMaxPostLength = 280;

const List<PostImage> kImagePalette = <PostImage>[
  PostImage(colors: [Color(0xFFFF9A9E), Color(0xFFFAD0C4)], icon: Icons.wb_sunny),
  PostImage(colors: [Color(0xFF667EEA), Color(0xFF764BA2)], icon: Icons.landscape),
  PostImage(colors: [Color(0xFF11998E), Color(0xFF38EF7D)], icon: Icons.park),
  PostImage(colors: [Color(0xFFF7971E), Color(0xFFFFD200)], icon: Icons.local_cafe),
  PostImage(colors: [Color(0xFF2193B0), Color(0xFF6DD5ED)], icon: Icons.beach_access),
];

/// Holds all app state: users, posts, follows and viewed stories.
class SocialController extends ChangeNotifier {
  SocialController() {
    _seed();
  }

  static const User me = User(
    id: 'me',
    name: 'You',
    handle: '@you',
    bio: 'Learning Flutter one widget at a time.',
    color: Colors.blue,
    followers: 42,
    following: 3,
    hasStory: true,
  );

  static const List<User> _others = <User>[
    User(
      id: 'ada',
      name: 'Ada Lovelace',
      handle: '@ada',
      bio: 'First programmer. Loves layouts.',
      color: Colors.purple,
      followers: 1200,
      following: 80,
      hasStory: true,
    ),
    User(
      id: 'grace',
      name: 'Grace Hopper',
      handle: '@grace',
      bio: 'Debugging since forever.',
      color: Colors.teal,
      followers: 980,
      following: 120,
      hasStory: true,
    ),
    User(
      id: 'alan',
      name: 'Alan Turing',
      handle: '@alan',
      bio: 'Thinking machines.',
      color: Colors.orange,
      followers: 1500,
      following: 15,
    ),
    User(
      id: 'linus',
      name: 'Linus T.',
      handle: '@linus',
      bio: 'Talk is cheap.',
      color: Colors.red,
      followers: 700,
      following: 5,
      hasStory: true,
    ),
  ];

  final List<Post> _posts = <Post>[];
  final Set<String> _following = <String>{'ada', 'grace', 'alan'};
  final Set<String> _viewedStories = <String>{};
  int _nextId = 100;

  List<User> get users => <User>[me, ..._others];
  List<Post> get posts => List<Post>.unmodifiable(_posts);
  List<Post> get savedPosts => _posts.where((p) => p.saved).toList();
  List<User> get storyUsers => users.where((u) => u.hasStory).toList();

  List<Post> postsBy(User user) =>
      _posts.where((p) => p.author.id == user.id).toList();

  bool isFollowing(User user) => _following.contains(user.id);
  bool isMe(User user) => user.id == me.id;
  bool hasViewedStory(User user) => _viewedStories.contains(user.id);

  int followersOf(User user) => user.followers + (isFollowing(user) ? 1 : 0);
  int followingOf(User user) => isMe(user) ? _following.length : user.following;

  void _seed() {
    final now = DateTime.now();
    Post make(String id, User a, String text, int minutesAgo,
        {PostImage? image, int likes = 0, List<Comment>? comments}) {
      return Post(
        id: id,
        author: a,
        text: text,
        createdAt: now.subtract(Duration(minutes: minutesAgo)),
        image: image,
        likes: likes,
        comments: comments,
      );
    }

    final ada = _others[0], grace = _others[1], alan = _others[2];
    _posts.addAll(<Post>[
      make('p1', ada, 'Just finished my first Flutter layout. Everything is a widget!', 25,
          likes: 12,
          comments: [
            Comment(author: grace, text: 'Welcome to the club!', createdAt: now.subtract(const Duration(minutes: 20))),
            Comment(author: alan, text: 'Nice. Try ListView next.', createdAt: now.subtract(const Duration(minutes: 10))),
            Comment(author: me, text: 'Congrats!', createdAt: now.subtract(const Duration(minutes: 5))),
          ]),
      make('p2', grace, 'Sunset after a long debugging session.', 180,
          image: kImagePalette[0], likes: 8, comments: [
            Comment(author: ada, text: 'Gorgeous.', createdAt: now.subtract(const Duration(hours: 2))),
          ]),
      make('p3', alan, 'Building a social media UI to learn Flutter 101.', 600, likes: 21),
      make('p4', _others[3], 'Hiking this weekend, no laptop.', 1500,
          image: kImagePalette[2], likes: 30),
      make('p5', me, 'Hello Flutter Social!', 3000, image: kImagePalette[1], likes: 4),
    ]);
  }

  void toggleLike(Post post) {
    post.liked = !post.liked;
    post.likes += post.liked ? 1 : -1;
    notifyListeners();
  }

  void toggleSaved(Post post) {
    post.saved = !post.saved;
    notifyListeners();
  }

  void toggleFollow(User user) {
    if (isMe(user)) return;
    if (!_following.remove(user.id)) _following.add(user.id);
    notifyListeners();
  }

  void markStoryViewed(User user) {
    if (_viewedStories.add(user.id)) notifyListeners();
  }

  /// Adds a post. Returns false (and does nothing) if it would be empty or
  /// too long.
  bool addPost(String text, {PostImage? image}) {
    final t = text.trim();
    if ((t.isEmpty && image == null) || t.length > kMaxPostLength) return false;
    _posts.insert(
      0,
      Post(
        id: 'p${_nextId++}',
        author: me,
        text: t,
        createdAt: DateTime.now(),
        image: image,
      ),
    );
    notifyListeners();
    return true;
  }

  void deletePost(Post post) {
    if (_posts.remove(post)) notifyListeners();
  }

  /// Adds a comment from the current user. Returns false for blank/too long.
  bool addComment(Post post, String text) {
    final t = text.trim();
    if (t.isEmpty || t.length > kMaxPostLength) return false;
    post.comments.add(Comment(author: me, text: t, createdAt: DateTime.now()));
    notifyListeners();
    return true;
  }

  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    notifyListeners();
  }
}
