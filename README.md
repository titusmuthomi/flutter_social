# Flutter Social

A social media UI in Flutter: Flutter 101 project. Everything runs locally
with in-memory sample data; no network, assets or extra packages are needed.

## Features

- **Home feed** with a stories row (rings turn grey once viewed), pull to
  refresh, and an empty state when there are no posts.
- **Posts** with text and/or generated image (gradient "photo"), like,
  bookmark, relative timestamps, and delete (own posts, with confirmation).
- **Post detail** with the full post, a comment list, and an input to add
  comments (blank comments are ignored).
- **Compose** screen with a 280 character counter, optional photo, and a Post
  button that is disabled while the post would be empty or too long.
- **Explore** tab: search people and posts, grid of all posts, "no results"
  state.
- **Profiles** for every user: stats, follow/unfollow (follower count updates),
  post grid, and your own profile as a bottom-navigation tab.
- **Bottom navigation**: Home, Explore, Profile.

## Project layout

    lib/
      main.dart          app + bottom-navigation shell
      models.dart        User, Post, Comment, PostImage
      controller.dart    SocialController (ChangeNotifier) + seed data
      widgets.dart       Avatar, PostCard, StoriesRow, helpers, navigation
      pages/             feed, post detail, profile, explore, compose, story
    test/widget_test.dart  unit tests (helpers, controller) and widget tests

State lives in `SocialController`; pages rebuild through `AnimatedBuilder`.

## Run

    flutter pub get
    flutter run
    flutter test
    flutter analyze

The Dart SDK constraint is `>=2.18.1 <3.0.0`.
