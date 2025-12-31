import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
          // メタ情報ヘッダー
          _buildMetaHeader(context),

          const Divider(height: 1),

          // メッセージ一覧 - パフォーマンス最適化
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              // 🚀 cacheExtent を増やしてスムーズスクロール
              cacheExtent: 1000,
              // 🚀 addAutomaticKeepAlives を false でメモリ節約
              addAutomaticKeepAlives: false,
              itemCount: memo.messages.length,
              itemBuilder: (context, index) {
                final message = memo.messages[index];
                // RepaintBoundary で個別に再描画を分離
                return RepaintBoundary(
                  child: _MessageBubble(
                    key: ValueKey('msg_$index'),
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
/// 短いテキストは SelectableText、長いテキストはタップで選択モードに
class _OptimizedText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const _OptimizedText({required this.text, this.style});

  @override
  State<_OptimizedText> createState() => _OptimizedTextState();
}

class _OptimizedTextState extends State<_OptimizedText> {
  bool _isSelectable = false;

  // 2000文字以上は初期状態で非選択可能（パフォーマンス向上）
  static const int _selectableThreshold = 2000;

  @override
  Widget build(BuildContext context) {
    // 短いテキストは常に SelectableText
    if (widget.text.length < _selectableThreshold) {
      return SelectableText(
        widget.text,
        style: widget.style,
      );
    }

    // 長いテキストはタップで切り替え
    if (_isSelectable) {
      return SelectableText(
        widget.text,
        style: widget.style,
        onTap: () => setState(() => _isSelectable = false),
      );
    }

    return GestureDetector(
      onLongPress: () => setState(() => _isSelectable = true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.text,
            style: widget.style,
          ),
          const SizedBox(height: 4),
          Text(
            '長押しで選択可能',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                  fontSize: 10,
                ),
          ),
        ],
      ),
    );
  }
}
