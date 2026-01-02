import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:synapse_core/synapse_core.dart';

import '../../providers/memo_providers.dart';

/// UI層のLogger
final _logger = Logger.ui('MemoDetail');

/// 会話詳細画面 - 全メッセージを表示
class MemoDetailScreen extends ConsumerStatefulWidget {
  final AIMemo memo;

  const MemoDetailScreen({super.key, required this.memo});

  @override
  ConsumerState<MemoDetailScreen> createState() => _MemoDetailScreenState();
}

class _MemoDetailScreenState extends ConsumerState<MemoDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  late AIMemo _memo;

  @override
  void initState() {
    super.initState();
    _memo = widget.memo;
    _logger.info(
      'Opened memo detail',
      data: {
        'memoId': _memo.id,
        'title': _memo.title,
        'messageCount': _memo.messages.length,
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _updateMemo(AIMemo updated) {
    setState(() => _memo = updated);
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_memo.title),
        actions: [
          // 色ラベル
          _ColorLabelButton(
            currentColor: _memo.color,
            onColorChanged: _handleColorChange,
          ),
          // アーカイブ
          IconButton(
            icon: Icon(
              _memo.isArchived ? Icons.unarchive : Icons.archive_outlined,
            ),
            tooltip: _memo.isArchived ? 'アーカイブ解除' : 'アーカイブ',
            onPressed: _handleToggleArchive,
          ),
          // コピーボタン
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: '全文をコピー',
            onPressed: () => _copyAllToClipboard(context),
          ),
          // 削除ボタン
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: '削除',
            onPressed: () => _handleDelete(context),
          ),
          // ピン表示
          if (_memo.isPinned)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.push_pin, size: 20),
            ),
        ],
      ),
      body: Column(
        children: [
          // メタ情報ヘッダー
          _buildMetaHeader(context),
          const Divider(height: 1),
          // メッセージ一覧
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _memo.messages.length,
              itemBuilder: (context, index) {
                final message = _memo.messages[index];
                return RepaintBoundary(
                  child: _MessageBubble(
                    key: ValueKey('msg_${message.hashCode}'),
                    message: message,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 色ラベル変更
  Future<void> _handleColorChange(MemoColor color) async {
    _logger.debug(
      'Color changed',
      data: {'memoId': _memo.id, 'color': color.name},
    );
    final repo = ref.read(memoRepositoryProvider);
    await repo.updateColor(_memo.id, color);
    _updateMemo(_memo.copyWith(color: color));
    ref.invalidate(memosStreamProvider);
  }

  /// アーカイブ切り替え
  Future<void> _handleToggleArchive() async {
    _logger.info(
      'Toggle archive',
      data: {'memoId': _memo.id, 'wasArchived': _memo.isArchived},
    );
    final repo = ref.read(memoRepositoryProvider);
    await repo.toggleArchive(_memo.id);
    final newArchived = !_memo.isArchived;
    _updateMemo(_memo.copyWith(isArchived: newArchived));
    ref.invalidate(memosStreamProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newArchived ? 'アーカイブしました' : 'アーカイブを解除しました'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// 削除
  Future<void> _handleDelete(BuildContext context) async {
    // Navigator/ScaffoldMessengerをawait前にキャプチャ（async gap対策）
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('メモを削除'),
        content: Text('「${_memo.title}」を削除しますか？\nこの操作は取り消せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    _logger.info('Deleting memo', data: {'memoId': _memo.id});
    final repo = ref.read(memoRepositoryProvider);

    await repo.delete(_memo.id);
    ref.invalidate(memosStreamProvider);

    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('メモを削除しました')));
  }

  /// 全文をクリップボードにコピー
  Future<void> _copyAllToClipboard(BuildContext context) async {
    final buffer = StringBuffer();
    buffer.writeln('# ${_memo.title}');
    buffer.writeln();

    for (final message in _memo.messages) {
      final role = message.role == MessageRole.user
          ? '## User'
          : '## Assistant';
      buffer.writeln(role);
      buffer.writeln();
      buffer.writeln(message.content);
      buffer.writeln();
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('クリップボードにコピーしました'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildMetaHeader(BuildContext context) {
    final source = _memo.source;
    final colorScheme = Theme.of(context).colorScheme;
    final headerColor = _getColorForMemoColor(_memo.color, colorScheme);

    return Container(
      padding: const EdgeInsets.all(16),
      color: headerColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // プラットフォーム & モデル
          Row(
            children: [
              Icon(
                _getSourceIcon(source.platform),
                size: 16,
                color: Theme.of(context).hintColor,
              ),
              const SizedBox(width: 8),
              Text(
                source.platform.name,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (source.model != null) ...[
                const SizedBox(width: 16),
                Icon(
                  Icons.smart_toy_outlined,
                  size: 16,
                  color: Theme.of(context).hintColor,
                ),
                const SizedBox(width: 4),
                Text(
                  source.model!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          // ワークスペース
          if (source.workspacePath != null && source.workspacePath!.isNotEmpty)
            Row(
              children: [
                Icon(
                  Icons.folder_outlined,
                  size: 16,
                  color: Theme.of(context).hintColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    source.workspacePath!,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          // 日時 & メッセージ数
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: Theme.of(context).hintColor,
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(_memo.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.chat_bubble_outline,
                size: 16,
                color: Theme.of(context).hintColor,
              ),
              const SizedBox(width: 4),
              Text(
                '${_memo.messages.length}件のメッセージ',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          // タグ
          if (_memo.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _memo.tags.map((tag) {
                return Chip(
                  label: Text('#$tag'),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getSourceIcon(AIPlatform platform) {
    return switch (platform) {
      AIPlatform.copilot => Icons.rocket_launch,
      AIPlatform.claude => Icons.auto_awesome,
      AIPlatform.chatgpt => Icons.chat,
      AIPlatform.gemini => Icons.diamond,
      AIPlatform.other => Icons.smart_toy,
    };
  }

  Color? _getColorForMemoColor(MemoColor color, ColorScheme colorScheme) {
    return switch (color) {
      MemoColor.none => null,
      MemoColor.red => colorScheme.errorContainer.withValues(alpha: 0.3),
      MemoColor.orange => Colors.orange.withValues(alpha: 0.2),
      MemoColor.yellow => Colors.yellow.withValues(alpha: 0.2),
      MemoColor.green => Colors.green.withValues(alpha: 0.2),
      MemoColor.blue => Colors.blue.withValues(alpha: 0.2),
      MemoColor.purple => Colors.purple.withValues(alpha: 0.2),
    };
  }
}

/// 色ラベル選択ボタン
class _ColorLabelButton extends StatelessWidget {
  final MemoColor currentColor;
  final ValueChanged<MemoColor> onColorChanged;

  const _ColorLabelButton({
    required this.currentColor,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<MemoColor>(
      icon: Icon(Icons.palette_outlined, color: _getIconColor(currentColor)),
      tooltip: '色ラベル',
      onSelected: onColorChanged,
      itemBuilder: (context) => MemoColor.values.map((color) {
        return PopupMenuItem(
          value: color,
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _getDisplayColor(color),
                  shape: BoxShape.circle,
                  border: color == MemoColor.none
                      ? Border.all(color: Colors.grey)
                      : null,
                ),
                child: currentColor == color
                    ? const Icon(Icons.check, size: 16)
                    : null,
              ),
              const SizedBox(width: 12),
              Text(_getColorName(color)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color? _getIconColor(MemoColor color) {
    return switch (color) {
      MemoColor.none => null,
      MemoColor.red => Colors.red,
      MemoColor.orange => Colors.orange,
      MemoColor.yellow => Colors.amber,
      MemoColor.green => Colors.green,
      MemoColor.blue => Colors.blue,
      MemoColor.purple => Colors.purple,
    };
  }

  Color _getDisplayColor(MemoColor color) {
    return switch (color) {
      MemoColor.none => Colors.transparent,
      MemoColor.red => Colors.red.shade200,
      MemoColor.orange => Colors.orange.shade200,
      MemoColor.yellow => Colors.amber.shade200,
      MemoColor.green => Colors.green.shade200,
      MemoColor.blue => Colors.blue.shade200,
      MemoColor.purple => Colors.purple.shade200,
    };
  }

  String _getColorName(MemoColor color) {
    return switch (color) {
      MemoColor.none => 'なし',
      MemoColor.red => '赤',
      MemoColor.orange => 'オレンジ',
      MemoColor.yellow => '黄色',
      MemoColor.green => '緑',
      MemoColor.blue => '青',
      MemoColor.purple => '紫',
    };
  }
}

/// メッセージバブル
class _MessageBubble extends StatelessWidget {
  final Message message;

  const _MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // アイコン
          CircleAvatar(
            radius: 16,
            backgroundColor: isUser
                ? colorScheme.primaryContainer
                : colorScheme.secondaryContainer,
            child: Icon(
              isUser ? Icons.person : Icons.smart_toy,
              size: 18,
              color: isUser
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          // コンテンツ
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUser ? 'You' : 'Assistant',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: MarkdownWidget(
                    data: message.content,
                    shrinkWrap: true,
                    selectable: true,
                    config: MarkdownConfig(
                      configs: [
                        PreConfig(
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        CodeConfig(
                          style: TextStyle(
                            fontFamily: 'monospace',
                            backgroundColor:
                                colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
