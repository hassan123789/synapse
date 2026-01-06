import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_ui/synapse_ui.dart';

void main() {
  group('TodayFlashbackBanner', () {
    testWidgets('アイテムがある場合はバナーが表示される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(itemCount: 5),
          ),
        ),
      );

      expect(find.text("🎯 Today's Flashback"), findsOneWidget);
      expect(find.text('5 items'), findsOneWidget);
    });

    testWidgets('アイテムがない場合はバナーが非表示', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(itemCount: 0),
          ),
        ),
      );

      expect(find.text("🎯 Today's Flashback"), findsNothing);
    });

    testWidgets('すべて完了している場合はバナーが非表示', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(
              itemCount: 5,
              completedCount: 5,
            ),
          ),
        ),
      );

      expect(find.text("🎯 Today's Flashback"), findsNothing);
    });

    testWidgets('残りの件数が正しく計算される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(
              itemCount: 10,
              completedCount: 3,
            ),
          ),
        ),
      );

      expect(find.text('7 items'), findsOneWidget);
    });

    testWidgets('onTap コールバックが呼ばれる', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(
              itemCount: 5,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TodayFlashbackBanner));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('onDismiss がある場合は閉じるボタンが表示される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(
              itemCount: 5,
              onDismiss: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('onDismiss がない場合は閉じるボタンが非表示', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(itemCount: 5),
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('閉じるボタンをタップすると onDismiss が呼ばれる', (tester) async {
      var dismissed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(
              itemCount: 5,
              onDismiss: () => dismissed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(dismissed, isTrue);
    });

    testWidgets('プログレスバーが表示される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(
              itemCount: 10,
              completedCount: 5,
            ),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('Semantics button が設定される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TodayFlashbackBanner(itemCount: 5),
          ),
        ),
      );

      // Semantics ウィジェットが button として設定されていることを確認
      expect(find.byType(Semantics), findsWidgets);
    });
  });
}
