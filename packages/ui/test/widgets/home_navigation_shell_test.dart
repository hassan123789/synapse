import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_ui/synapse_ui.dart';

void main() {
  group('HomeDestination', () {
    test('has all expected values', () {
      expect(HomeDestination.values, hasLength(5));
      expect(HomeDestination.values, contains(HomeDestination.today));
      expect(HomeDestination.values, contains(HomeDestination.all));
      expect(HomeDestination.values, contains(HomeDestination.flashback));
      expect(HomeDestination.values, contains(HomeDestination.discover));
      expect(HomeDestination.values, contains(HomeDestination.memory));
    });
  });

  group('HomeNavigationItem', () {
    test('creates with required parameters', () {
      const item = HomeNavigationItem(
        destination: HomeDestination.all,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: 'Home',
      );

      expect(item.destination, HomeDestination.all);
      expect(item.icon, Icons.home_outlined);
      expect(item.selectedIcon, Icons.home);
      expect(item.label, 'Home');
    });
  });

  group('getDefaultHomeNavigationItems', () {
    test('has 5 items', () {
      expect(getDefaultHomeNavigationItems(), hasLength(5));
    });

    test('first item is Today', () {
      final item = getDefaultHomeNavigationItems()[0];
      expect(item.destination, HomeDestination.today);
      expect(item.label, 'Today');
    });

    test('second item is All', () {
      final item = getDefaultHomeNavigationItems()[1];
      expect(item.destination, HomeDestination.all);
      expect(item.label, 'All');
    });

    test('third item is Flashback', () {
      final item = getDefaultHomeNavigationItems()[2];
      expect(item.destination, HomeDestination.flashback);
      expect(item.label, 'Flashback');
    });

    test('fourth item is Discover', () {
      final item = getDefaultHomeNavigationItems()[3];
      expect(item.destination, HomeDestination.discover);
      expect(item.label, 'Discover');
    });

    test('fifth item is Memory', () {
      final item = getDefaultHomeNavigationItems()[4];
      expect(item.destination, HomeDestination.memory);
      expect(item.label, 'Memory');
    });
  });

  group('HomeNavigationShell', () {
    // ヘルパー：サーフェスサイズ設定付きでウィジェットを構築
    Future<void> pumpAppWithSize(
      WidgetTester tester, {
      required double width,
      required HomeDestination selectedDestination,
      required ValueChanged<HomeDestination> onDestinationChanged,
      List<HomeNavigationItem>? items,
      double railBreakpoint = 600,
      PreferredSizeWidget? appBar,
    }) async {
      await tester.binding.setSurfaceSize(Size(width, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: HomeNavigationShell(
            selectedDestination: selectedDestination,
            onDestinationChanged: onDestinationChanged,
            items: items ?? getDefaultHomeNavigationItems(),
            railBreakpoint: railBreakpoint,
            appBar: appBar,
            contentBuilder: (destination) => Center(
              child: Text('Content: ${destination.name}'),
            ),
          ),
        ),
      );
    }

    testWidgets('renders with default parameters', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
      );

      expect(find.byType(HomeNavigationShell), findsOneWidget);
    });

    testWidgets('shows NavigationRail on wide screens', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
      );

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('shows NavigationBar on narrow screens', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 400,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
      );

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('displays content for selected destination', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.flashback,
        onDestinationChanged: (_) {},
      );

      expect(find.text('Content: flashback'), findsOneWidget);
    });

    testWidgets('calls onDestinationChanged when rail item tapped', (
      tester,
    ) async {
      HomeDestination? changedTo;

      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (dest) => changedTo = dest,
      );

      // Find and tap the Flashback navigation destination
      final flashbackLabel = find.text('Flashback');
      expect(flashbackLabel, findsOneWidget);
      await tester.tap(flashbackLabel);
      await tester.pump();

      expect(changedTo, HomeDestination.flashback);
    });

    testWidgets('calls onDestinationChanged when bottom nav item tapped', (
      tester,
    ) async {
      HomeDestination? changedTo;

      await pumpAppWithSize(
        tester,
        width: 400,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (dest) => changedTo = dest,
      );

      // Find and tap the Discover navigation destination
      final discoverLabel = find.text('Discover');
      expect(discoverLabel, findsOneWidget);
      await tester.tap(discoverLabel);
      await tester.pump();

      expect(changedTo, HomeDestination.discover);
    });

    testWidgets('shows correct selected icon in rail', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
      );

      // Home should be selected
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.replay_outlined), findsOneWidget);
      expect(find.byIcon(Icons.explore_outlined), findsOneWidget);
    });

    testWidgets('shows correct selected icon in bottom nav', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 400,
        selectedDestination: HomeDestination.flashback,
        onDestinationChanged: (_) {},
      );

      // Flashback should be selected
      expect(find.byIcon(Icons.replay_circle_filled), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.explore_outlined), findsOneWidget);
    });

    testWidgets('displays custom appBar', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
        appBar: AppBar(title: const Text('Custom AppBar')),
      );

      expect(find.text('Custom AppBar'), findsOneWidget);
    });

    testWidgets('uses custom items when provided', (tester) async {
      const customItems = [
        HomeNavigationItem(
          destination: HomeDestination.all,
          icon: Icons.star_outline,
          selectedIcon: Icons.star,
          label: 'Custom',
        ),
      ];

      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
        items: customItems,
      );

      expect(find.text('Custom'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('respects custom railBreakpoint', (tester) async {
      // With breakpoint at 1000, width 800 should show bottom nav
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
        railBreakpoint: 1000,
      );

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('shows VerticalDivider in rail layout', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
      );

      expect(find.byType(VerticalDivider), findsOneWidget);
    });

    testWidgets('all navigation labels are visible', (tester) async {
      await pumpAppWithSize(
        tester,
        width: 800,
        selectedDestination: HomeDestination.all,
        onDestinationChanged: (_) {},
      );

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Flashback'), findsOneWidget);
      expect(find.text('Discover'), findsOneWidget);
    });

    group('edge cases', () {
      testWidgets('handles exactly at breakpoint', (tester) async {
        await pumpAppWithSize(
          tester,
          width: 600,
          selectedDestination: HomeDestination.all,
          onDestinationChanged: (_) {},
        );

        // At exactly breakpoint, should use rail
        expect(find.byType(NavigationRail), findsOneWidget);
      });

      testWidgets('handles just below breakpoint', (tester) async {
        await pumpAppWithSize(
          tester,
          width: 599,
          selectedDestination: HomeDestination.all,
          onDestinationChanged: (_) {},
        );

        expect(find.byType(NavigationBar), findsOneWidget);
      });

      testWidgets('switches correctly when destination changes', (
        tester,
      ) async {
        var currentDest = HomeDestination.all;

        await tester.binding.setSurfaceSize(const Size(800, 600));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) => MaterialApp(
              home: HomeNavigationShell(
                selectedDestination: currentDest,
                onDestinationChanged: (dest) {
                  setState(() => currentDest = dest);
                },
                contentBuilder: (dest) => Text('Content: ${dest.name}'),
              ),
            ),
          ),
        );

        expect(find.text('Content: all'), findsOneWidget);

        // Tap flashback
        await tester.tap(find.text('Flashback'));
        await tester.pump();

        expect(find.text('Content: flashback'), findsOneWidget);
      });
    });
  });
}
