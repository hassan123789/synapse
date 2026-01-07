import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_ui/synapse_ui.dart' show HomeDestination;

export 'package:synapse_ui/src/widgets/home_navigation_shell.dart'
    show HomeDestination;

/// ナビゲーション先の状態を管理する Notifier
class HomeDestinationNotifier extends Notifier<HomeDestination> {
  @override
  HomeDestination build() => HomeDestination.today;

  void set(HomeDestination destination) => state = destination;
}

/// 現在選択中のナビゲーション目的地
final homeDestinationProvider =
    NotifierProvider<HomeDestinationNotifier, HomeDestination>(
      HomeDestinationNotifier.new,
    );

/// サイドバー展開状態を管理する Notifier
class SidebarExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;

  void set({required bool expanded}) => state = expanded;
}

/// サイドバー展開状態
final sidebarExpandedProvider = NotifierProvider<SidebarExpandedNotifier, bool>(
  SidebarExpandedNotifier.new,
);
