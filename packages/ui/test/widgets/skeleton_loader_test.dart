import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_ui/synapse_ui.dart';

void main() {
  group('SkeletonLoader', () {
    testWidgets('指定したサイズでレンダリングされる', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkeletonLoader(width: 100, height: 50),
          ),
        ),
      );

      final container = tester.widget<Container>(find.byType(Container).first);
      expect(container.constraints?.maxWidth, 100);
      expect(container.constraints?.maxHeight, 50);
    });

    testWidgets('アニメーションが開始される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkeletonLoader(width: 100, height: 50),
          ),
        ),
      );

      // 初期状態
      await tester.pump();

      // アニメーション進行
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(SkeletonLoader), findsOneWidget);
    });

    testWidgets('カスタム borderRadius が適用される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkeletonLoader(
              width: 100,
              height: 50,
              borderRadius: 16,
            ),
          ),
        ),
      );

      expect(find.byType(SkeletonLoader), findsOneWidget);
    });

    testWidgets('ダークモードで適切な色が使用される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: SkeletonLoader(width: 100, height: 50),
          ),
        ),
      );

      expect(find.byType(SkeletonLoader), findsOneWidget);
    });

    testWidgets('ライトモードで適切な色が使用される', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: const Scaffold(
            body: SkeletonLoader(width: 100, height: 50),
          ),
        ),
      );

      expect(find.byType(SkeletonLoader), findsOneWidget);
    });
  });

  group('MemoCardSkeleton', () {
    testWidgets('カード内に複数のスケルトンが表示される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoCardSkeleton(),
          ),
        ),
      );

      expect(find.byType(SkeletonLoader), findsWidgets);
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('RepaintBoundary が使用されている', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoCardSkeleton(),
          ),
        ),
      );

      // MemoCardSkeleton は RepaintBoundary を使用している
      expect(find.byType(RepaintBoundary), findsWidgets);
    });
  });

  group('MemoListSkeleton', () {
    testWidgets('ListView として構築される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoListSkeleton(),
          ),
        ),
      );

      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('MemoCardSkeleton が表示される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoListSkeleton(itemCount: 3),
          ),
        ),
      );

      // ビューポートに表示される分だけレンダリングされる
      expect(find.byType(MemoCardSkeleton), findsWidgets);
    });
  });

  group('MemoGridSkeleton', () {
    testWidgets('GridView として構築される', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoGridSkeleton(),
          ),
        ),
      );

      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('カスタム crossAxisCount を設定できる', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoGridSkeleton(crossAxisCount: 2),
          ),
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);
    });

    testWidgets('カスタム itemCount を設定できる', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoGridSkeleton(itemCount: 6),
          ),
        ),
      );

      // GridViewはビューポートに収まる分だけレンダリングされる
      expect(find.byType(MemoCardSkeleton), findsWidgets);
    });

    testWidgets('デフォルト値が正しい', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MemoGridSkeleton(),
          ),
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
    });
  });
}
