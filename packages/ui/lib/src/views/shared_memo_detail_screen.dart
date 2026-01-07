import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/widgets/memo_detail/color_label_button.dart';
import 'package:synapse_ui/src/widgets/memo_detail/message_bubble.dart';
import 'package:synapse_ui/src/widgets/memo_detail/tags_section.dart';
import 'package:synapse_ui/src/widgets/memory/memory_widgets.dart';

/// UI層のLogger
final _logger = Logger.ui('SharedMemoDetail');

/// 共通のメモ詳細画面
///
/// Desktop と Web で共有される基本的なメモ詳細表示機能を提供。
/// プラットフォーム固有の機能（エクスポート、AI要約など）は
/// [extraActions] と [extraHeaderContent] で注入可能。
class SharedMemoDetailScreen extends StatefulWidget {
  /// 表示するメモ
  final AIMemo memo;

  /// AppBar に追加するアクション（AI要約、エクスポートなど）
  final List<Widget>? extraActions;

  /// ヘッダー部分に追加するコンテンツ（AI要約表示など）
  final Widget Function(AIMemo memo)? extraHeaderContent;

  /// 色ラベル変更時のコールバック
  final Future<void> Function(AIMemo memo, MemoColor color)? onColorChanged;

  /// アーカイブ切り替え時のコールバック
  final Future<void> Function(AIMemo memo)? onToggleArchive;

  /// タグ変更時のコールバック
  final Future<void> Function(AIMemo memo, List<String> tags)? onTagsChanged;

  /// 削除時のコールバック
  final Future<void> Function(AIMemo memo)? onDelete;

  /// このメモに関連するファクト一覧
  final List<MemoryFact>? relatedFacts;

  /// ファクトタップ時のコールバック
  final ValueChanged<MemoryFact>? onFactTap;

  /// タグ編集を許可するか（Web版ではreadonly にする場合）
  final bool allowTagEdit;

  /// 削除ボタンを表示するか
  final bool showDeleteButton;

  /// 高パフォーマンスリストを使用するか（Desktop用）
  final bool useHighPerformanceList;

  const SharedMemoDetailScreen({
    required this.memo,
    super.key,
    this.extraActions,
    this.extraHeaderContent,
    this.onColorChanged,
    this.onToggleArchive,
    this.onTagsChanged,
    this.onDelete,
    this.relatedFacts,
    this.onFactTap,
    this.allowTagEdit = true,
    this.showDeleteButton = false,
    this.useHighPerformanceList = false,
  });

  @override
  State<SharedMemoDetailScreen> createState() => _SharedMemoDetailScreenState();
}

class _SharedMemoDetailScreenState extends State<SharedMemoDetailScreen> {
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
          // プラットフォーム固有のアクション（先に表示）
          ...?widget.extraActions,
          // 色ラベル
          ColorLabelButton(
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
          // 削除ボタン（オプション）
          if (widget.showDeleteButton)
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
                  child: MessageBubble(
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
    await widget.onColorChanged?.call(_memo, color);
    _updateMemo(_memo.copyWith(color: color));
  }

  /// アーカイブ切り替え
  Future<void> _handleToggleArchive() async {
    _logger.info(
      'Toggle archive',
      data: {'memoId': _memo.id, 'wasArchived': _memo.isArchived},
    );
    await widget.onToggleArchive?.call(_memo);
    final newArchived = !_memo.isArchived;
    _updateMemo(_memo.copyWith(isArchived: newArchived));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newArchived ? 'アーカイブしました' : 'アーカイブを解除しました'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// タグ変更
  Future<void> _handleTagsChange(List<String> newTags) async {
    await widget.onTagsChanged?.call(_memo, newTags);
    _updateMemo(_memo.copyWith(tags: newTags));
  }

  /// 削除
  Future<void> _handleDelete(BuildContext context) async {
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
    await widget.onDelete?.call(_memo);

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
    final headerColor = getColorForMemoColor(_memo.color, colorScheme);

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
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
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

          // プラットフォーム固有のヘッダーコンテンツ（AI要約など）
          if (widget.extraHeaderContent != null) ...[
            const SizedBox(height: 12),
            widget.extraHeaderContent!(_memo),
          ],

          // 関連ファクト（Memory Context）
          if (widget.relatedFacts != null &&
              widget.relatedFacts!.isNotEmpty) ...[
            const SizedBox(height: 12),
            MemoryContextPanel(
              facts: widget.relatedFacts!,
              title: 'このメモから抽出された知識',
              onFactTap: widget.onFactTap,
            ),
          ],

          // タグ
          const SizedBox(height: 8),
          TagsSection(
            tags: _memo.tags,
            editable: widget.allowTagEdit,
            onTagsChanged: widget.allowTagEdit ? _handleTagsChange : null,
          ),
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
}
