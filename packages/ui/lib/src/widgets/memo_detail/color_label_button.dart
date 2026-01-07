import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

/// 色ラベル選択ボタン
///
/// メモに色ラベルを設定するためのポップアップメニューボタン
class ColorLabelButton extends StatelessWidget {
  final MemoColor currentColor;
  final ValueChanged<MemoColor> onColorChanged;

  const ColorLabelButton({
    required this.currentColor,
    required this.onColorChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<MemoColor>(
      tooltip: '色ラベル',
      icon: Icon(Icons.circle, color: _getDisplayColor(currentColor), size: 20),
      onSelected: onColorChanged,
      itemBuilder: (context) => MemoColor.values.map((color) {
        return PopupMenuItem(
          value: color,
          child: Row(
            children: [
              Icon(Icons.circle, color: _getDisplayColor(color), size: 16),
              const SizedBox(width: 8),
              Text(_getColorLabel(color)),
              if (color == currentColor) ...[
                const Spacer(),
                const Icon(Icons.check, size: 16),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getDisplayColor(MemoColor color) {
    return switch (color) {
      MemoColor.none => Colors.grey,
      MemoColor.red => Colors.red,
      MemoColor.orange => Colors.orange,
      MemoColor.yellow => Colors.yellow.shade700,
      MemoColor.green => Colors.green,
      MemoColor.blue => Colors.blue,
      MemoColor.purple => Colors.purple,
    };
  }

  String _getColorLabel(MemoColor color) {
    return switch (color) {
      MemoColor.none => 'なし',
      MemoColor.red => '赤',
      MemoColor.orange => 'オレンジ',
      MemoColor.yellow => '黄',
      MemoColor.green => '緑',
      MemoColor.blue => '青',
      MemoColor.purple => '紫',
    };
  }
}

/// MemoColor に対応する背景色を取得
///
/// メモヘッダーなどで使用
Color getColorForMemoColor(MemoColor color, ColorScheme scheme) {
  return switch (color) {
    MemoColor.none => scheme.surfaceContainerLow,
    MemoColor.red => Colors.red.withValues(alpha: 0.15),
    MemoColor.orange => Colors.orange.withValues(alpha: 0.15),
    MemoColor.yellow => Colors.yellow.withValues(alpha: 0.15),
    MemoColor.green => Colors.green.withValues(alpha: 0.15),
    MemoColor.blue => Colors.blue.withValues(alpha: 0.15),
    MemoColor.purple => Colors.purple.withValues(alpha: 0.15),
  };
}
