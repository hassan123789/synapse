import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';

/// Markdown コンテンツのレンダリング
///
/// コードブロックのシンタックスハイライト対応
class MarkdownContent extends StatelessWidget {
  final String content;
  final bool? isDark;

  const MarkdownContent({
    required this.content,
    super.key,
    this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final darkMode = isDark ?? (theme.brightness == Brightness.dark);

    // コードブロックのシンタックスハイライト設定
    final codeConfig = PreConfig(
      decoration: BoxDecoration(
        color: darkMode
            ? const Color(0xFF1E1E1E) // VS Code風ダーク背景
            : const Color(0xFFF5F5F5), // ライトグレー背景
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: darkMode ? Colors.white12 : Colors.black12),
      ),
      textStyle: TextStyle(
        fontFamily: 'Consolas, Monaco, monospace',
        fontSize: 13,
        color: darkMode ? Colors.white70 : Colors.black87,
      ),
      theme: darkMode
          ? const {
              'root': TextStyle(
                color: Colors.white70,
                backgroundColor: Color(0xFF1E1E1E),
              ),
              'keyword': TextStyle(color: Color(0xFF569CD6)),
              'string': TextStyle(color: Color(0xFFCE9178)),
              'number': TextStyle(color: Color(0xFFB5CEA8)),
              'comment': TextStyle(color: Color(0xFF6A9955)),
              'function': TextStyle(color: Color(0xFFDCDCAA)),
              'class': TextStyle(color: Color(0xFF4EC9B0)),
              'variable': TextStyle(color: Color(0xFF9CDCFE)),
            }
          : const {
              'root': TextStyle(
                color: Colors.black87,
                backgroundColor: Color(0xFFF5F5F5),
              ),
              'keyword': TextStyle(color: Color(0xFF0000FF)),
              'string': TextStyle(color: Color(0xFFA31515)),
              'number': TextStyle(color: Color(0xFF098658)),
              'comment': TextStyle(color: Color(0xFF008000)),
              'function': TextStyle(color: Color(0xFF795E26)),
              'class': TextStyle(color: Color(0xFF267F99)),
              'variable': TextStyle(color: Color(0xFF001080)),
            },
      language: 'text',
    );

    // インラインコード設定
    final codeSpanConfig = CodeConfig(
      style: TextStyle(
        fontFamily: 'Consolas, Monaco, monospace',
        fontSize: 13,
        color: darkMode ? const Color(0xFFCE9178) : const Color(0xFFA31515),
        backgroundColor: darkMode
            ? const Color(0xFF2D2D2D)
            : const Color(0xFFE8E8E8),
      ),
    );

    return MarkdownWidget(
      data: content,
      shrinkWrap: true,
      config: MarkdownConfig(
        configs: [
          // コードブロック設定
          codeConfig,
          // インラインコード設定
          codeSpanConfig,
          // リンク設定
          LinkConfig(
            style: TextStyle(
              color: colorScheme.primary,
              decoration: TextDecoration.underline,
            ),
          ),
          // 段落の余白調整
          const PConfig(textStyle: TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}
