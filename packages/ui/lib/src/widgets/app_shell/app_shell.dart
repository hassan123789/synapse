import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:synapse_ui/src/widgets/app_shell/command_palette.dart';
import 'package:synapse_ui/src/widgets/app_shell/sidebar.dart';

/// App Shell レイアウト - Linear/Notion スタイル
///
/// 世界基準 2025:
/// - Collapsible Sidebar (200-300px)
/// - Command Palette (⌘K)
/// - 統合ヘッダー
///
/// ```dart
/// AppShell(
///   sidebar: SynapseSidebar(...),
///   titleBar: MyTitleBar(),
///   child: MyContent(),
/// )
/// ```
class AppShell extends StatefulWidget {
  /// サイドバーウィジェット
  final SynapseSidebar sidebar;

  /// メインコンテンツ
  final Widget child;

  /// カスタムタイトルバー (Windows用など)
  final Widget? titleBar;

  /// Command Palette の設定
  final CommandPaletteConfig? commandPaletteConfig;

  /// サイドバーの初期展開状態
  final bool initialSidebarExpanded;

  /// サイドバー展開状態変更時のコールバック
  final ValueChanged<bool>? onSidebarExpandedChanged;

  const AppShell({
    required this.sidebar,
    required this.child,
    super.key,
    this.titleBar,
    this.commandPaletteConfig,
    this.initialSidebarExpanded = true,
    this.onSidebarExpandedChanged,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late bool _sidebarExpanded;
  bool _commandPaletteOpen = false;

  @override
  void initState() {
    super.initState();
    _sidebarExpanded = widget.initialSidebarExpanded;
  }

  void _toggleSidebar() {
    setState(() {
      _sidebarExpanded = !_sidebarExpanded;
    });
    widget.onSidebarExpandedChanged?.call(_sidebarExpanded);
  }

  void _openCommandPalette() {
    if (widget.commandPaletteConfig != null) {
      setState(() => _commandPaletteOpen = true);
    }
  }

  void _closeCommandPalette() {
    setState(() => _commandPaletteOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return CallbackShortcuts(
      bindings: {
        // ⌘K / Ctrl+K for Command Palette
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _openCommandPalette,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _openCommandPalette,
        // ⌘B / Ctrl+B for Sidebar toggle
        const SingleActivator(LogicalKeyboardKey.keyB, meta: true):
            _toggleSidebar,
        const SingleActivator(LogicalKeyboardKey.keyB, control: true):
            _toggleSidebar,
      },
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            // Main Layout
            Scaffold(
              backgroundColor: colorScheme.surface,
              body: Column(
                children: [
                  // Title Bar (if provided)
                  if (widget.titleBar != null) widget.titleBar!,

                  // Main content with sidebar
                  Expanded(
                    child: Row(
                      children: [
                        // Animated Sidebar
                        _AnimatedSidebarContainer(
                          expanded: _sidebarExpanded,
                          onToggle: _toggleSidebar,
                          sidebar: widget.sidebar,
                        ),

                        // Divider
                        VerticalDivider(
                          thickness: 1,
                          width: 1,
                          color: colorScheme.outlineVariant,
                        ),

                        // Main Content
                        Expanded(child: widget.child),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Command Palette Overlay
            if (_commandPaletteOpen && widget.commandPaletteConfig != null)
              CommandPaletteOverlay(
                config: widget.commandPaletteConfig!,
                onClose: _closeCommandPalette,
              ),
          ],
        ),
      ),
    );
  }
}

/// アニメーション付きサイドバーコンテナ
class _AnimatedSidebarContainer extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final SynapseSidebar sidebar;

  const _AnimatedSidebarContainer({
    required this.expanded,
    required this.onToggle,
    required this.sidebar,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: expanded
          ? SynapseSidebarConstants.expandedWidth
          : SynapseSidebarConstants.collapsedWidth,
      child: sidebar.copyWith(
        expanded: expanded,
        onToggle: onToggle,
      ),
    );
  }
}

/// サイドバーを持つページのラッパー
///
/// InheritedWidget でサイドバーの状態を子に提供
class AppShellScope extends InheritedWidget {
  final bool sidebarExpanded;
  final VoidCallback toggleSidebar;
  final VoidCallback openCommandPalette;

  const AppShellScope({
    required this.sidebarExpanded,
    required this.toggleSidebar,
    required this.openCommandPalette,
    required super.child,
    super.key,
  });

  static AppShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppShellScope>();
  }

  static AppShellScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No AppShellScope found in context');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppShellScope oldWidget) {
    return sidebarExpanded != oldWidget.sidebarExpanded;
  }
}

/// AppShell のレイアウト定数
abstract final class AppShellConstants {
  /// ヘッダーの高さ
  static const double headerHeight = 48;

  /// ブレークポイント: サイドバー自動折りたたみ
  static const double autoCollapseBreakpoint = 800;

  /// ブレークポイント: 3カラムレイアウト
  static const double threeColumnBreakpoint = 1200;
}
