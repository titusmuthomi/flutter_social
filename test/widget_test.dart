import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_social/controller.dart';
import 'package:flutter_social/main.dart';
import 'package:flutter_social/pages/profile_page.dart';
import 'package:flutter_social/widgets.dart';

Finder _tab(String label) => find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text(label),
    );

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const SocialApp());
}

void main() {
  group('helpers', () {
    test('timeAgo', () {
      final now = DateTime(2024, 1, 10, 12);
      expect(timeAgo(now.subtract(const Duration(seconds: 5)), now: now), 'now');
      expect(timeAgo(now.subtract(const Duration(minutes: 7)), now: now), '7m');
      expect(timeAgo(now.subtract(const Duration(hours: 3)), now: now), '3h');
      expect(timeAgo(now.subtract(const Duration(days: 2)), now: now), '2d');
      expect(timeAgo(now.subtract(const Duration(days: 15)), now: now), '2w');
    });

    test('compactCount', () {
      expect(compactCount(999), '999');
      expect(compactCount(1200), '1.2k');
      expect(compactCount(2500000), '2.5M');
    });
  });

  group('SocialController', () {
    test('like toggles count', () {
      final c = SocialController();
      final p = c.posts.first;
      final before = p.likes;
      c.toggleLike(p);
      expect(p.likes, before + 1);
      c.toggleLike(p);
      expect(p.likes, before);
    });

    test('addPost rejects empty and too long, accepts image only', () {
      final c = SocialController();
      final n = c.posts.length;
      expect(c.addPost('   '), isFalse);
      expect(c.addPost('x' * (kMaxPostLength + 1)), isFalse);
      expect(c.posts.length, n);
      expect(c.addPost('  hi  '), isTrue);
      expect(c.posts.first.text, 'hi');
      expect(c.addPost('', image: kImagePalette.first), isTrue);
      expect(c.posts.length, n + 2);
    });

    test('addComment rejects blank', () {
      final c = SocialController();
      final p = c.posts.first;
      final n = p.comments.length;
      expect(c.addComment(p, '  '), isFalse);
      expect(c.addComment(p, 'ok'), isTrue);
      expect(p.comments.length, n + 1);
    });

    test('follow toggles counts and ignores self', () {
      final c = SocialController();
      final linus = c.users.firstWhere((u) => u.id == 'linus');
      final followers = c.followersOf(linus);
      c.toggleFollow(linus);
      expect(c.isFollowing(linus), isTrue);
      expect(c.followersOf(linus), followers + 1);
      final following = c.followingOf(SocialController.me);
      c.toggleFollow(SocialController.me);
      expect(c.followingOf(SocialController.me), following);
    });

    test('deletePost removes it', () {
      final c = SocialController();
      final p = c.posts.first;
      c.deletePost(p);
      expect(c.posts.contains(p), isFalse);
    });
  });

  group('persistence', () {
    test('state survives a restart', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final a = SocialController(prefs: prefs);
      final linus = a.users.firstWhere((u) => u.id == 'linus');
      a.addPost('persisted', image: kImagePalette[2]);
      final newId = a.posts.first.id;
      a.toggleLike(a.posts.firstWhere((p) => p.id == 'p1'));
      a.toggleSaved(a.posts.firstWhere((p) => p.id == 'p2'));
      a.addComment(a.posts.firstWhere((p) => p.id == 'p3'), 'remember me');
      a.deletePost(a.posts.firstWhere((p) => p.id == 'p4'));
      a.toggleFollow(linus);
      a.markStoryViewed(linus);

      final b = SocialController(prefs: prefs);
      expect(b.posts.first.id, newId);
      expect(b.posts.first.text, 'persisted');
      expect(b.posts.first.image, kImagePalette[2]);
      final p1 = b.posts.firstWhere((p) => p.id == 'p1');
      expect(p1.liked, isTrue);
      expect(p1.likes, 13);
      expect(b.posts.firstWhere((p) => p.id == 'p2').saved, isTrue);
      expect(b.posts.firstWhere((p) => p.id == 'p3').comments.last.text,
          'remember me');
      expect(b.posts.any((p) => p.id == 'p4'), isFalse);
      expect(b.isFollowing(linus), isTrue);
      expect(b.hasViewedStory(linus), isTrue);
    });

    test('corrupt saved state falls back to seed data', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{kStateKey: '{oops'});
      final prefs = await SharedPreferences.getInstance();
      final c = SocialController(prefs: prefs);
      expect(c.posts.length, 5);
    });
  });

  group('UI', () {
    testWidgets('feed shows stories and posts; like toggles', (tester) async {
      await _pumpApp(tester);
      expect(find.text('Flutter Social'), findsOneWidget);
      expect(find.byKey(const ValueKey('story_ada')), findsOneWidget);
      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('like_p1')));
      await tester.pump();
      expect(find.text('13'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('like_p1')));
      await tester.pump();
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('post detail shows comments and adds one', (tester) async {
      await _pumpApp(tester);
      await tester.tap(find.byKey(const ValueKey('comment_p1')));
      await tester.pumpAndSettle();
      expect(find.text('Comments (3)'), findsOneWidget);
      expect(find.text('Welcome to the club!'), findsOneWidget);

      // Blank comments are ignored.
      await tester.tap(find.byKey(const ValueKey('send_comment')));
      await tester.pump();
      expect(find.text('Comments (3)'), findsOneWidget);

      await tester.enterText(
          find.byKey(const ValueKey('comment_field')), 'Great post');
      await tester.tap(find.byKey(const ValueKey('send_comment')));
      await tester.pump();
      expect(find.text('Comments (4)'), findsOneWidget);
      expect(find.text('Great post'), findsOneWidget);
    });

    testWidgets('compose: empty disabled, then posts to the top', (tester) async {
      await _pumpApp(tester);
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();

      TextButton postButton() =>
          tester.widget<TextButton>(find.byKey(const ValueKey('post_button')));
      expect(postButton().onPressed, isNull);

      await tester.enterText(
          find.byKey(const ValueKey('compose_field')), 'Hello world');
      await tester.pump();
      expect(postButton().onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('post_button')));
      await tester.pumpAndSettle();
      expect(find.text('Hello world'), findsOneWidget);
    });

    testWidgets('compose: photo alone enables posting', (tester) async {
      await _pumpApp(tester);
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add_photo')));
      await tester.pump();
      final button =
          tester.widget<TextButton>(find.byKey(const ValueKey('post_button')));
      expect(button.onPressed, isNotNull);
    });

    testWidgets('profile tab shows own stats and posts', (tester) async {
      await _pumpApp(tester);
      await tester.tap(_tab('Profile'));
      await tester.pump();
      expect(find.text('@you'), findsOneWidget);
      expect(find.text('Posts'), findsOneWidget);
      expect(find.byKey(const ValueKey('follow_button')), findsNothing);
      expect(find.byType(PostTile), findsOneWidget);
    });

    testWidgets('explore search: no results and user result + follow',
        (tester) async {
      await _pumpApp(tester);
      await tester.tap(_tab('Explore'));
      await tester.pump();

      await tester.enterText(
          find.byKey(const ValueKey('search_field')), 'zzzz');
      await tester.pump();
      expect(find.text('No results found.'), findsOneWidget);

      await tester.enterText(
          find.byKey(const ValueKey('search_field')), 'linus');
      await tester.pump();
      await tester.tap(find.widgetWithText(ListTile, 'Linus T.'));
      await tester.pumpAndSettle();

      expect(find.text('Follow'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('follow_button')));
      await tester.pump();
      expect(find.text('Following'), findsWidgets);
      expect(find.text('Follow'), findsNothing);
    });

    testWidgets('story opens and closes', (tester) async {
      await _pumpApp(tester);
      await tester.tap(find.byKey(const ValueKey('story_ada')));
      await tester.pumpAndSettle();
      expect(find.text("Ada's story"), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text("Ada's story"), findsNothing);
    });

    testWidgets('delete own post from detail', (tester) async {
      await _pumpApp(tester);
      await tester.tap(_tab('Profile'));
      await tester.pump();
      await tester.tap(find.byType(PostTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('delete_p5')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No posts yet.'), findsOneWidget);
    });
  });
}
