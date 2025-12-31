import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:synapse_core/synapse_core.dart';

/// 会話詳細画面 - 全メッセージを表示
class MemoDetailScreen extends StatelessWidget {
  final AIMemo memo;

  const MemoDetailScreen({super.key, required this.memo});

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

          // メッセージ一覧
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: memo.messages.length,
              itemBuilder: (context, index) {
                final message = memo.messages[index];
                return _MessageBubble(message: message);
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

/// 個別メッセージの吹き出し
class _MessageBubble extends StatelessWidget {
  final Message message;

  const _MessageBubble({required this.message});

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

                // コンテンツ
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    message.content,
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
