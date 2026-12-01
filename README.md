# Flutter Social

A social media UI in Flutter: Flutter 101 project. Everything runs locally
with sample data saved on the device; no network or assets are needed.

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
- **Persistence** across restarts (see below).

## Project layout

    lib/
      main.dart          app + bottom-navigation shell
      models.dart        User, Post, Comment, PostImage
      controller.dart    SocialController (ChangeNotifier) + seed data
      widgets.dart       Avatar, PostCard, StoriesRow, helpers, navigation
      pages/             feed, post detail, profile, explore, compose, story
    test/widget_test.dart  unit tests (helpers, controller) and widget tests

State lives in `SocialController`; pages rebuild through `AnimatedBuilder`.

## Setup

1. Install Flutter (Dart SDK `>=2.18.1 <3.0.0`).
2. `flutter pub get`

## Run

    flutter pub get
    flutter run
    flutter test
    flutter analyze

The Dart SDK constraint is `>=2.18.1 <3.0.0`.

## Tests

`test/widget_test.dart` covers the time/count helpers, `SocialController`
rules (likes, validation, follows, delete) and widget flows: feed and likes,
post detail and comments, compose, profile tab, explore search and follow,
stories, and deleting a post. They were written by static reading and have
not been executed in this environment.

## Persistence

State is saved with `shared_preferences` as one JSON string: your posts,
deletions, comments, likes, bookmarks, follows and viewed stories. A corrupt
or missing value falls back to the built-in sample data. Tests build the app
without preferences, so they run in memory.

## Identifiers

Dart package `flutter_social`; Android applicationId and iOS/macOS bundle id
`dev.fluttersocial.app`. Change them (and the Kotlin package path
`android/app/src/main/kotlin/dev/fluttersocial/app`) together if you publish
under your own domain.

## Release signing (Android)

Create `android/key.properties` (never commit it) with `storeFile`,
`storePassword`, `keyAlias` and `keyPassword`. If it is absent, release builds
are signed with the debug key so `flutter run --release` still works.

## Known limitations

- Persistence is local only: there is no backend, login or sync, and the
  sample users and their posts are fixed.
- "Photos" are generated gradients, and stories show a title card only.
- `pubspec.lock` has not been regenerated for the `shared_preferences`
  dependency (Flutter was not available); run `flutter pub get` once.
- The Flutter tool notes marked `TODO` in `linux/flutter/CMakeLists.txt` and
  `windows/flutter/CMakeLists.txt` are part of generated platform files and
  are left untouched. Real release signing needs your own keystore.
