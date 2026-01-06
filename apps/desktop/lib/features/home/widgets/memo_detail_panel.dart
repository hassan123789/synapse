import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:synapse_core/synapse_core.dart';

import '../../../providers/memo_providers.dart';
import '../../memo_detail/memo_detail_screen.dart';

/// 3カラムレイアウト用のインライン詳細パネルコンテンツ
///
/// MemoDetailScreen の簡易版。右パネルに表示される。
class MemoDetailPanel extends ConsumerStatefulWidget {
  final AIMemo memo;

  /// 全画面表示を開くコールバック
  final VoidCallback? onOpenFullScreen;

  const MemoDetailPanel({super.key, required this.memo, this.onOpenFullScreen});

  @override
  ConsumerState<MemoDetailPanel> createState() => _MemoDetailPanelState();
}

class _MemoDetailPanelState extends ConsumerState<MemoDetailPanel> {
  late AIMemo _memo;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _memo = widget.memo;
  }

  @override
  void didUpdateWidget(MemoDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.memo.id != widget.memo.id) {
      _memo = widget.memo;
      // 新しいメモが選択されたらスクロール位置をリセット
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _togglePin() async {
    final repo = ref.read(memoRepositoryProvider);
    await repo.togglePin(_memo.id);
    final updated = _memo.copyWith(isPinned: !_memo.isPinned);
    setState(() => _memo = updated);
    ref.read(selectedMemoProvider.notifier).update(updated);
    ref.invalidate(memosStreamProvider);
  }

  Future<void> _toggleArchive() async {
    final repo = ref.read(memoRepositoryProvider);
    await repo.toggleArchive(_memo.id);
    final updated = _memo.copyWith(isArchived: !_memo.isArchived);
    setState(() => _memo = updated);
    ref.read(selectedMemoProvider.notifier).update(updated);
    ref.invalidate(memosStreamProvider);
  }

  void _copyToClipboard() {
    final buffer = StringBuffer();
    buffer.writeln('# ${_memo.title}');
    buffer.writeln();
    for (final message in _memo.messages) {
      final role = message.role == MessageRole.user ? 'User' : 'Assistant';
      buffer.writeln('## $role');
      buffer.writeln(message.content);
      buffer.writeln();
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('会話をクリップボードにコピーしました'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openFullScreen() {
    if (widget.onOpenFullScreen != null) {
      widget.onOpenFullScreen!();
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: _memo)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        // ツールバー
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              // ピン留め
              IconButton(
                onPressed: _togglePin,
                icon: Icon(
                  _memo.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  size: 20,
                ),
                tooltip: _memo.isPinned ? 'ピン留め解除' : 'ピン留め',
                visualDensity: VisualDensity.compact,
              ),
              // アーカイブ
              IconButton(
                onPressed: _toggleArchive,
                icon: Icon(
                  _memo.isArchived ? Icons.unarchive : Icons.archive_outlined,
                  size: 20,
                ),
                tooltip: _memo.isArchived ? 'アーカイブ解除' : 'アーカイブ',
                visualDensity: VisualDensity.compact,
              ),
              // コピー
              IconButton(
                onPressed: _copyToClipboard,
                icon: const Icon(Icons.copy, size: 20),
                tooltip: '全文をコピー',
                visualDensity: VisualDensity.compact,
              ),
              const Spacer(),
              // 全画面で開く
              IconButton(
                onPressed: _openFullScreen,
                icon: const Icon(Icons.open_in_new, size: 20),
                tooltip: '全画面で開く',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),

        // メタ情報
        _buildMetaSection(context),

        // メッセージ一覧
        Expanded(
          child: SuperListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _memo.messages.length,
            itemBuilder: (context, index) {
              final message = _memo.messages[index];
              return _MessageBubbleCompact(
                key: ValueKey('msg_${message.hashCode}'),
                message: message,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMetaSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final source = _memo.source;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // タイトル
          Text(
            _memo.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // プラットフォーム & 日時
          Row(
            children: [
              Icon(
                _getSourceIcon(source.platform),
                size: 14,
                color: theme.hintColor,
              ),
              const SizedBox(width: 4),
              Text(
                source.platform.name,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.access_time, size: 14, color: theme.hintColor),
              const SizedBox(width: 4),
              Text(
                _formatDate(_memo.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.chat_bubble_outline, size: 14, color: theme.hintColor),
              const SizedBox(width: 4),
              Text(
                '${_memo.messages.length}件',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          ),

          // 要約（ある場合）
          if (_memo.summary != null && _memo.summary!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _memo.summary!,
              style: theme.textTheme.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  IconData _getSourceIcon(AIPlatform platform) {
    return switch (platform) {
      AIPlatform.copilot => Icons.code,
      AIPlatform.chatgpt => Icons.chat,
      AIPlatform.claude => Icons.psychology,
      AIPlatform.gemini => Icons.auto_awesome,
      AIPlatform.other => Icons.smart_toy,
    };
  }
}

/// コンパクトなメッセージバブル
class _MessageBubbleCompact extends StatelessWidget {
  final Message message;

  const _MessageBubbleCompact({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ロールラベル
          Row(
            children: [
              Icon(
                isUser ? Icons.person : Icons.smart_toy,
                size: 14,
                color: isUser ? colorScheme.primary : colorScheme.secondary,
              ),
              const SizedBox(width: 4),
              Text(
                isUser ? 'You' : 'AI',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isUser ? colorScheme.primary : colorScheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // コンテンツ
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isUser
                  ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: MarkdownWidget(
              data: message.content,
              shrinkWrap: true,
              selectable: true,
              config: MarkdownConfig(
                configs: [
                  PreConfig(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E1E1E)
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Consolas, Monaco, monospace',
                      fontSize: 12,
                    ),
                  ),
                  const PConfig(
                    textStyle: TextStyle(height: 1.4, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
