import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tito_snap/main.dart';

void main() {
  testWidgets('Feed shows posts and likes toggle', (WidgetTester tester) async {
    await tester.pumpWidget(const SocialApp());

    expect(find.text('Flutter Social'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();

    expect(find.text('13'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('Can create a new post', (WidgetTester tester) async {
    await tester.pumpWidget(const SocialApp());

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hello world');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    expect(find.text('Hello world'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
  });
}
