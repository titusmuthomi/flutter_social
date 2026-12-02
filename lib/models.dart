import 'package:flutter/material.dart';

/// A person in the app.
class User {
  const User({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.color,
    this.followers = 0,
    this.following = 0,
    this.hasStory = false,
  });

  final String id;
  final String name;
  final String handle;
  final String bio;
  final Color color;
  final int followers;
  final int following;
  final bool hasStory;

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
}

/// A generated "photo": a gradient with an icon, so no network or assets are
/// needed.
class PostImage {
  const PostImage({required this.colors, required this.icon});

  final List<Color> colors;
  final IconData icon;
}

class Comment {
  Comment({
    required this.author,
    required this.text,
    required this.createdAt,
    this.seeded = false,
  });

  final User author;
  final String text;
  final DateTime createdAt;

  /// True for built-in sample comments (not persisted).
  final bool seeded;
}

class Post {
  Post({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
    this.image,
    this.likes = 0,
    this.liked = false,
    this.saved = false,
    List<Comment>? comments,
  }) : comments = comments ?? <Comment>[];

  final String id;
  final User author;
  final String text;
  final DateTime createdAt;
  final PostImage? image;
  int likes;
  bool liked;
  bool saved;
  final List<Comment> comments;
}
