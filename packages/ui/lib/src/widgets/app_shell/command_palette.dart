import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:synapse_ui/src/theme/tokens/radius.dart';
import 'package:synapse_ui/src/theme/tokens/shadows.dart';
import 'package:synapse_ui/src/theme/tokens/spacing.dart';

/// Command Palette 設定
class CommandPaletteConfig {
  /// 検索ヒント
  final String placeholder;

  /// アクションリスト
  final List<CommandAction> actions;

  /// 検索コールバック (メモ検索など)
  final Future<List<CommandSearchResult>> Function(String query)? onSearch;

  /// アクション実行時のコールバック
  final void Function(CommandAction action)? onActionSelected;

  /// 検索結果選択時のコールバック
  final void Function(CommandSearchResult result)? onSearchResultSelected;

  const CommandPaletteConfig({
    this.placeholder = '検索またはコマンドを入力...',
    this.actions = const [],
    this.onSearch,
    this.onActionSelected,
    this.onSearchResultSelected,
  });
}

/// コマンドアクション
class CommandAction {
  /// アイコン
  final IconData icon;

  /// タイトル
  final String title;

  /// サブタイトル (ショートカットなど)
  final String? subtitle;

  /// キーボードショートカット
  final String? shortcut;

  /// カテゴリ
  final String? category;

  /// アクション実行
  final VoidCallback? onExecute;

  const CommandAction({
    required this.icon,
    required this.title,
    this.subtitle,
    this.shortcut,
    this.category,
    this.onExecute,
  });
}

/// 検索結果
class CommandSearchResult {
  /// アイコン
  final IconData icon;

  /// タイトル
  final String title;

  /// サブタイトル
  final String? subtitle;

  /// 結果のタイプ
  final String type;

  /// 関連データ
  final dynamic data;

  const CommandSearchResult({
    required this.icon,
    required this.title,
    required this.type,
    this.subtitle,
    this.data,
  });
}

/// Command Palette オーバーレイ
///
/// 世界基準 2025:
/// - ⌘K / Ctrl+K で起動
/// - Fuzzy search
/// - アクション + 検索結果の統合
/// - キーボードナビゲーション
class CommandPaletteOverlay extends StatefulWidget {
  final CommandPaletteConfig config;
  final VoidCallback onClose;

  const CommandPaletteOverlay({
    required this.config,
    required this.onClose,
    super.key,
  });

  @override
  State<CommandPaletteOverlay> createState() => _CommandPaletteOverlayState();
}

class _CommandPaletteOverlayState extends State<CommandPaletteOverlay>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  int _selectedIndex = 0;
  List<_CommandItem> _items = [];
  List<CommandSearchResult> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _animationController.forward();
    _updateItems('');

    // オートフォーカス
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _updateItems(String query) {
    final lowerQuery = query.toLowerCase();
    final filteredActions = widget.config.actions.where((action) {
      return action.title.toLowerCase().contains(lowerQuery) ||
          (action.category?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();

    setState(() {
      _items = filteredActions.map(_CommandItem.action).toList();

      // 検索が必要な場合
      if (query.isNotEmpty && widget.config.onSearch != null) {
        _performSearch(query);
      } else {
        _searchResults = [];
      }

      _selectedIndex = 0;
    });
  }

  Future<void> _performSearch(String query) async {
    if (widget.config.onSearch == null) return;

    setState(() => _isSearching = true);

    try {
      final results = await widget.config.onSearch!(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    final totalItems = _items.length + _searchResults.length;
    if (totalItems == 0) return;

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _selectedIndex = (_selectedIndex + 1) % totalItems;
      });
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _selectedIndex = (_selectedIndex - 1 + totalItems) % totalItems;
      });
    } else if (event.logicalKey == LogicalKeyboardKey.enter) {
      _selectItem(_selectedIndex);
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
    }
  }

  void _selectItem(int index) {
    if (index < _items.length) {
      final item = _items[index];
      if (item.action != null) {
        item.action!.onExecute?.call();
        widget.config.onActionSelected?.call(item.action!);
      }
    } else {
      final resultIndex = index - _items.length;
      if (resultIndex < _searchResults.length) {
        widget.config.onSearchResultSelected?.call(_searchResults[resultIndex]);
      }
    }
    _close();
  }

  Future<void> _close() async {
    await _animationController.reverse();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        onTap: _close,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ColoredBox(
            color: colorScheme.scrim.withValues(alpha: 0.5),
            child: Center(
              child: GestureDetector(
                onTap: () {}, // Prevent closing when tapping inside
                child: Material(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(SynapseRadius.lg),
                  elevation: 8,
                  child: Container(
                    width: 560,
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(SynapseRadius.lg),
                      boxShadow: SynapseShadows.xl,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(SynapseRadius.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Search Input
                          _SearchInput(
                            controller: _searchController,
                            focusNode: _focusNode,
                            placeholder: widget.config.placeholder,
                            onChanged: _updateItems,
                          ),

                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant,
                          ),

                          // Results
                          Flexible(
                            child: _buildResults(colorScheme, textTheme),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(ColorScheme colorScheme, TextTheme textTheme) {
    final totalItems = _items.length + _searchResults.length;

    if (_isSearching) {
      return const Padding(
        padding: EdgeInsets.all(SynapseSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (totalItems == 0) {
      return Padding(
        padding: const EdgeInsets.all(SynapseSpacing.xxl),
        child: Center(
          child: Text(
            '結果が見つかりません',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: SynapseSpacing.sm),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        final isSelected = index == _selectedIndex;

        if (index < _items.length) {
          final item = _items[index];
          return _ActionTile(
            action: item.action!,
            isSelected: isSelected,
            onTap: () => _selectItem(index),
          );
        } else {
          final resultIndex = index - _items.length;
          final result = _searchResults[resultIndex];
          return _SearchResultTile(
            result: result,
            isSelected: isSelected,
            onTap: () => _selectItem(index),
          );
        }
      },
    );
  }
}

/// 内部用アイテムラッパー
class _CommandItem {
  final CommandAction? action;

  _CommandItem.action(this.action);
}

/// 検索入力フィールド
class _SearchInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String placeholder;
  final ValueChanged<String> onChanged;

  const _SearchInput({
    required this.controller,
    required this.focusNode,
    required this.placeholder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SynapseSpacing.lg,
        vertical: SynapseSpacing.md,
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: SynapseSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              style: textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SynapseSpacing.sm,
              vertical: SynapseSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'ESC',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// アクションタイル
class _ActionTile extends StatefulWidget {
  final CommandAction action;
  final bool isSelected;
  final VoidCallback onTap;

  const _ActionTile({
    required this.action,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isHighlighted = widget.isSelected || _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SynapseSpacing.lg,
            vertical: SynapseSpacing.md,
          ),
          margin: const EdgeInsets.symmetric(horizontal: SynapseSpacing.sm),
          decoration: BoxDecoration(
            color: isHighlighted
                ? colorScheme.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                widget.action.icon,
                size: 18,
                color: isHighlighted
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: SynapseSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.action.title,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (widget.action.subtitle != null)
                      Text(
                        widget.action.subtitle!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (widget.action.shortcut != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SynapseSpacing.sm,
                    vertical: SynapseSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    widget.action.shortcut!,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 検索結果タイル
class _SearchResultTile extends StatefulWidget {
  final CommandSearchResult result;
  final bool isSelected;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.result,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SearchResultTile> createState() => _SearchResultTileState();
}

class _SearchResultTileState extends State<_SearchResultTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isHighlighted = widget.isSelected || _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SynapseSpacing.lg,
            vertical: SynapseSpacing.md,
          ),
          margin: const EdgeInsets.symmetric(horizontal: SynapseSpacing.sm),
          decoration: BoxDecoration(
            color: isHighlighted
                ? colorScheme.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                widget.result.icon,
                size: 18,
                color: isHighlighted
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: SynapseSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.result.title,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.result.subtitle != null)
                      Text(
                        widget.result.subtitle!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SynapseSpacing.sm,
                  vertical: SynapseSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.result.type,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
