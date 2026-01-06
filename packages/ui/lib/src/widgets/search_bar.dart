import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:synapse_core/synapse_core.dart';

/// Search bar widget with Raycast-style keyboard shortcuts hint
///
/// 世界基準対応:
/// - タッチターゲット: 48dp以上 (Material Design / Apple HIG準拠)
/// - アクセシビリティ: Semanticsラベル完備
/// - キーボードナビゲーション: Tab/Escapeサポート
/// - ハイコントラスト: システム設定対応
class SynapseSearchBar extends StatefulWidget {
  const SynapseSearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.onClear,
    this.focusNode,
    this.hintText = 'Search memos...',
    this.shortcutHint = 'Ctrl+K',
  });
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final FocusNode? focusNode;
  final String hintText;
  final String? shortcutHint;

  @override
  State<SynapseSearchBar> createState() => _SynapseSearchBarState();
}

class _SynapseSearchBarState extends State<SynapseSearchBar> {
  late final FocusNode _effectiveFocusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode = widget.focusNode ?? FocusNode();
    _effectiveFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _effectiveFocusNode.dispose();
    } else {
      _effectiveFocusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _isFocused = _effectiveFocusNode.hasFocus);
  }

  void _clearSearch() {
    widget.controller?.clear();
    widget.onClear?.call();
    // クリア後もフォーカスを維持
    _effectiveFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // ハイコントラストモード対応
    final isHighContrast = MediaQuery.of(context).highContrast;

    return Semantics(
      label: t.a11y.searchMemos,
      hint: t.a11y.searchHint,
      textField: true,
      child: KeyboardListener(
        focusNode: FocusNode(), // キーボードイベント用
        onKeyEvent: (event) {
          // Escapeでクリア
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            if (widget.controller?.text.isNotEmpty ?? false) {
              _clearSearch();
            }
          }
        },
        child: Container(
          // 48dp: Material Design最小タッチターゲット
          height: 48,
          decoration: BoxDecoration(
            color: theme.inputDecorationTheme.fillColor,
            borderRadius: BorderRadius.circular(12),
            border: _isFocused
                ? Border.all(
                    color: colorScheme.primary,
                    width: isHighContrast ? 2 : 1.5,
                  )
                : (isHighContrast
                      ? Border.all(color: colorScheme.outline)
                      : null),
            boxShadow: isHighContrast
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              ExcludeSemantics(
                child: Icon(
                  Icons.search,
                  color: theme.hintColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _effectiveFocusNode,
                  onChanged: widget.onChanged,
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    border: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: theme.textTheme.bodyLarge,
                  // アクセシビリティ: 入力フィールドのラベル
                  textInputAction: TextInputAction.search,
                ),
              ),
              if (widget.controller?.text.isNotEmpty ?? false)
                Semantics(
                  label: t.a11y.clearSearch,
                  button: true,
                  child: IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: _clearSearch,
                    tooltip: '${t.a11y.clearSearch} (Esc)',
                    // 48dp タッチターゲット確保
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                  ),
                ),
              if (widget.shortcutHint != null) ...[
                const SizedBox(width: 8),
                ExcludeSemantics(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 80),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.shortcutHint!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.hintColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
