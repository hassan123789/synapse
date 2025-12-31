import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:synapse_core/synapse_core.dart';

/// 会話詳細画面 - 全メッセージを表示
class MemoDetailScreen extends StatefulWidget {
  final AIMemo memo;

  const MemoDetailScreen({super.key, required this.memo});

  @override
  State<MemoDetailScreen> createState() => _MemoDetailScreenState();
}

class _MemoDetailScreenState extends State<MemoDetailScreen> {
  // スクロールコントローラーでパフォーマンス向上
  final ScrollController _scrollController = ScrollController();

  AIMemo get memo => widget.memo;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(memo.title),
        actions: [
          // コピーボタン
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: '全文をコピー',
            onPressed: () => _copyAllToClipboard(context),
          ),
          // ピン留め
          if (memo.isPinned)
            const Icon(Icons.push_pin, size: 20),
        ],
      ),
      body: Column(
        children: [
          // メタ情報ヘッダー（const化でリビルド防止）
          _buildMetaHeader(context),

          const Divider(height: 1),

          // メッセージ一覧 - パフォーマンス最適化
          // 🚀 SuperListView: Flutter公式イシュー#52207で推奨されているパッケージ
          // 可変高さリストのスクロールパフォーマンス問題を根本的に解決
          // https://github.com/flutter/flutter/issues/52207
          Expanded(
            child: SuperListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: memo.messages.length,
              itemBuilder: (context, index) {
                final message = memo.messages[index];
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

  Widget _buildMetaHeader(BuildContext context) {
    final source = memo.source;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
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
                _formatDate(memo.createdAt),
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
                '${memo.messages.length}件のメッセージ',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),

          // タグ
          if (memo.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: memo.tags.map((tag) {
                return Chip(
                  label: Text('#$tag'),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 8),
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
      AIPlatform.copilot => Icons.code,
      AIPlatform.chatgptWeb => Icons.chat,
      AIPlatform.claudeDesktop || AIPlatform.claudeWeb => Icons.psychology,
      AIPlatform.gemini => Icons.auto_awesome,
      _ => Icons.smart_toy,
    };
  }

  void _copyAllToClipboard(BuildContext context) {
    final buffer = StringBuffer();
    buffer.writeln('# ${memo.title}');
    buffer.writeln();

    for (final message in memo.messages) {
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
}

/// 個別メッセージの吹き出し - パフォーマンス最適化版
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
          // アバター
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

          // メッセージ本文
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ロールラベル
                Text(
                  isUser ? 'You' : 'AI',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isUser
                            ? colorScheme.primary
                            : colorScheme.secondary,
                      ),
                ),

                const SizedBox(height: 4),

                // コンテンツ - 🚀 長いテキストは Text で表示（軽量）、短いのは SelectableText
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _OptimizedText(
                    text: message.content,
                    style: Theme.of(context).textTheme.bodyMedium,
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

/// 最適化されたテキスト表示
/// 調査結果: SelectableText は内部で重いレイアウト計算を行うため、
/// 長いテキストでは Raster スレッドが遅くなる（Flutter issue #107380）
/// 対策: 短いテキストのみ SelectableText を使用し、長いテキストは
/// 軽量な Text + コピーボタンで対応
class _OptimizedText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const _OptimizedText({required this.text, this.style});

  @override
  State<_OptimizedText> createState() => _OptimizedTextState();
}

class _OptimizedTextState extends State<_OptimizedText> {
  bool _isSelectable = false;

  // 🚀 200文字以上は初期状態で非選択可能（パフォーマンス最優先）
  // Flutter issue #107380: SelectableText causes raster jank
  // https://github.com/flutter/flutter/issues/107380
  static const int _selectableThreshold = 200;

  @override
  Widget build(BuildContext context) {
    final isLongText = widget.text.length >= _selectableThreshold;

    // 短いテキストは常に SelectableText（ユーザビリティ優先）
    if (!isLongText) {
      return SelectableText(
        widget.text,
        style: widget.style,
      );
    }

    // 長いテキストは選択モード切り替え式
    if (_isSelectable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            widget.text,
            style: widget.style,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(() => _isSelectable = false),
            icon: const Icon(Icons.visibility_off, size: 14),
            label: const Text('選択モードを終了'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      );
    }

    // 🚀 通常モード：軽量な Text ウィジェット + コピーボタン
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          style: widget.style,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton.icon(
              onPressed: () => setState(() => _isSelectable = true),
              icon: const Icon(Icons.select_all, size: 14),
              label: const Text('テキストを選択'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.text));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('コピーしました'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              icon: const Icon(Icons.copy, size: 14),
              label: const Text('コピー'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
