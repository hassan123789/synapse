import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:synapse_core/synapse_core.dart';

import '../../providers/ai_providers.dart';
import '../../providers/memo_providers.dart';
import 'prompt_compression_dialog.dart';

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
  // スクロールコントローラーでパフォーマンス向上
  final ScrollController _scrollController = ScrollController();

  // ローカル状態（リアルタイム更新用）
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

  /// メモを更新してUIを反映
  void _updateMemo(AIMemo updated) {
    setState(() => _memo = updated);
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // AI設定を監視
    final aiConfig = ref.watch(aiConfigProvider);
    final hasApiKey = aiConfig.apiKey?.isNotEmpty ?? false;
    final canSummarize = hasApiKey && !_memo.isSummaryGenerated;

    return Scaffold(
      appBar: AppBar(
        title: Text(_memo.title),
        actions: [
          // AI要約ボタン（APIキー設定時のみ表示、未要約のみ有効）
          if (hasApiKey)
            _SummarizeButton(
              memo: _memo,
              enabled: canSummarize,
              onSummarized: (updatedMemo) {
                _updateMemo(updatedMemo);
                ref.invalidate(memosProvider);
              },
            ),
          // 色ラベル
          _ColorLabelButton(
            currentColor: _memo.color,
            onColorChanged: (color) => _handleColorChange(color),
          ),
          // アーカイブ
          IconButton(
            icon: Icon(
              _memo.isArchived ? Icons.unarchive : Icons.archive_outlined,
            ),
            tooltip: _memo.isArchived ? 'アーカイブ解除' : 'アーカイブ',
            onPressed: _handleToggleArchive,
          ),
          // エクスポート
          IconButton(
            icon: const Icon(Icons.save_alt),
            tooltip: 'Markdownでエクスポート',
            onPressed: () => _exportToMarkdown(context),
          ),
          // 圧縮プロンプト生成
          IconButton(
            icon: const Icon(Icons.compress),
            tooltip: '他AIへ引き継ぎ用プロンプト生成',
            onPressed: () => PromptCompressionDialog.show(context, _memo),
          ),
          // コピーボタン
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: '全文をコピー',
            onPressed: () => _copyAllToClipboard(context),
          ),
          // ピン留め
          if (_memo.isPinned)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.push_pin, size: 20),
            ),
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
    ref.invalidate(memosProvider);
  }

  /// アーカイブ切り替え - Undo機能付き
  ///
  /// 世界基準: Flutter Accessibility Checklist
  /// "Important actions should be able to be undone"
  Future<void> _handleToggleArchive() async {
    _logger.info(
      'Toggle archive',
      data: {'memoId': _memo.id, 'wasArchived': _memo.isArchived},
    );
    final repo = ref.read(memoRepositoryProvider);
    final wasArchived = _memo.isArchived;

    await repo.toggleArchive(_memo.id);
    final newArchived = !wasArchived;
    _updateMemo(_memo.copyWith(isArchived: newArchived));
    ref.invalidate(memosProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newArchived ? 'アーカイブしました' : 'アーカイブを解除しました'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: '取り消し',
            onPressed: () async {
              // Undo: 元の状態に戻す
              await repo.toggleArchive(_memo.id);
              _updateMemo(_memo.copyWith(isArchived: wasArchived));
              ref.invalidate(memosProvider);
              _logger.info('Archive action undone', data: {'memoId': _memo.id});
            },
          ),
        ),
      );
    }
  }

  /// Markdownファイルとしてエクスポート
  Future<void> _exportToMarkdown(BuildContext context) async {
    _logger.info('Exporting memo to Markdown', data: {'memoId': _memo.id});
    final stopwatch = Stopwatch()..start();

    final content = _generateMarkdownExport();
    final fileName =
        '${_memo.title.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')}.md';

    final location = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: [
        const XTypeGroup(
          label: 'Markdown',
          extensions: ['md'],
          mimeTypes: ['text/markdown'],
        ),
      ],
    );

    if (location == null) {
      _logger.debug('Export cancelled by user');
      return;
    }

    final file = File(location.path);
    await file.writeAsString(content);
    stopwatch.stop();

    _logger.info(
      'Memo exported successfully',
      data: {
        'path': location.path,
        'sizeBytes': content.length,
        'durationMs': stopwatch.elapsedMilliseconds,
      },
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${location.path} に保存しました'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Markdownエクスポート用の文字列生成
  String _generateMarkdownExport() {
    final buffer = StringBuffer();

    // ヘッダー
    buffer.writeln('# ${_memo.title}');
    buffer.writeln();

    // メタ情報
    buffer.writeln('## メタ情報');
    buffer.writeln();
    buffer.writeln('| 項目 | 値 |');
    buffer.writeln('|------|-----|');
    buffer.writeln('| 作成日時 | ${_formatDate(_memo.createdAt)} |');
    buffer.writeln('| 更新日時 | ${_formatDate(_memo.updatedAt)} |');
    buffer.writeln('| プラットフォーム | ${_memo.source.platform.name} |');
    if (_memo.source.model != null) {
      buffer.writeln('| モデル | ${_memo.source.model} |');
    }
    if (_memo.source.workspacePath != null) {
      buffer.writeln('| ワークスペース | ${_memo.source.workspacePath} |');
    }
    buffer.writeln('| メッセージ数 | ${_memo.messages.length} |');
    if (_memo.tags.isNotEmpty) {
      buffer.writeln('| タグ | ${_memo.tags.map((t) => '#$t').join(', ')} |');
    }
    buffer.writeln();

    // 会話内容
    buffer.writeln('## 会話');
    buffer.writeln();

    for (final message in _memo.messages) {
      final role = message.role == MessageRole.user
          ? '👤 User'
          : '🤖 Assistant';
      buffer.writeln('### $role');
      buffer.writeln();
      buffer.writeln(message.content);
      buffer.writeln();
    }

    return buffer.toString();
  }

  Widget _buildMetaHeader(BuildContext context) {
    final source = _memo.source;
    final colorScheme = Theme.of(context).colorScheme;

    // 色ラベルの背景色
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

          // AI要約セクション（要約がある場合のみ表示）
          if (_memo.isSummaryGenerated && _memo.summary != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 14,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'AI Summary',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const Spacer(),
                      if (_memo.summaryGeneratedAt != null)
                        Text(
                          _formatDate(_memo.summaryGeneratedAt!),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: Theme.of(context).hintColor),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _memo.summary!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],

          // タグ（編集可能）
          const SizedBox(height: 8),
          _TagsSection(
            tags: _memo.tags,
            onTagsChanged: (newTags) => _handleTagsChange(newTags),
          ),
        ],
      ),
    );
  }

  /// タグ変更
  Future<void> _handleTagsChange(List<String> newTags) async {
    final repo = ref.read(memoRepositoryProvider);
    await repo.updateTags(_memo.id, newTags);
    _updateMemo(_memo.copyWith(tags: newTags));
    ref.invalidate(memosProvider);
    ref.invalidate(allTagsProvider);
  }

  /// MemoColorに対応する背景色を取得
  Color _getColorForMemoColor(MemoColor color, ColorScheme scheme) {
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

  IconData _getSourceIcon(AIPlatform platform) {
    return switch (platform) {
      AIPlatform.copilot => Icons.code,
      AIPlatform.chatgpt => Icons.chat,
      AIPlatform.claude => Icons.psychology,
      AIPlatform.gemini => Icons.auto_awesome,
      AIPlatform.other => Icons.smart_toy,
    };
  }

  void _copyAllToClipboard(BuildContext context) {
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

/// タグセクション（編集可能）
class _TagsSection extends StatelessWidget {
  final List<String> tags;
  final ValueChanged<List<String>> onTagsChanged;

  const _TagsSection({required this.tags, required this.onTagsChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // 既存のタグ
        ...tags.map((tag) {
          return Chip(
            label: Text('#$tag'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.symmetric(horizontal: 8),
            deleteIcon: const Icon(Icons.close, size: 14),
            onDeleted: () {
              final newTags = tags.where((t) => t != tag).toList();
              onTagsChanged(newTags);
            },
          );
        }),
        // タグ追加ボタン
        ActionChip(
          avatar: const Icon(Icons.add, size: 16),
          label: const Text('タグ追加'),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          labelPadding: const EdgeInsets.only(right: 8),
          onPressed: () => _showAddTagDialog(context),
        ),
      ],
    );
  }

  void _showAddTagDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('タグを追加'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'タグ名を入力',
            prefixText: '#',
          ),
          onSubmitted: (value) {
            _addTag(context, controller.text);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => _addTag(context, controller.text),
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }

  void _addTag(BuildContext context, String tagText) {
    final tag = tagText.trim();
    if (tag.isEmpty) return;
    if (tags.contains(tag)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('このタグは既に追加されています')));
      return;
    }
    final newTags = [...tags, tag];
    onTagsChanged(newTags);
    Navigator.pop(context);
  }
}

/// 個別メッセージの吹き出し - Markdownレンダリング対応
class _MessageBubble extends StatelessWidget {
  final Message message;

  const _MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                    color: isUser ? colorScheme.primary : colorScheme.secondary,
                  ),
                ),

                const SizedBox(height: 4),

                // コンテンツ - Markdownレンダリング
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _MarkdownContent(
                    content: message.content,
                    isDark: isDark,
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

/// Markdownコンテンツのレンダリング
class _MarkdownContent extends StatelessWidget {
  final String content;
  final bool isDark;

  const _MarkdownContent({required this.content, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // コードブロックのシンタックスハイライト設定
    final codeConfig = PreConfig(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E1E1E) // VS Code風ダーク背景
            : const Color(0xFFF5F5F5), // ライトグレー背景
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      textStyle: TextStyle(
        fontFamily: 'Consolas, Monaco, monospace',
        fontSize: 13,
        color: isDark ? Colors.white70 : Colors.black87,
      ),
      theme: isDark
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
        color: isDark ? const Color(0xFFCE9178) : const Color(0xFFA31515),
        backgroundColor: isDark
            ? const Color(0xFF2D2D2D)
            : const Color(0xFFE8E8E8),
      ),
    );

    return MarkdownWidget(
      data: content,
      shrinkWrap: true,
      selectable: true,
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

/// AI要約ボタン
class _SummarizeButton extends ConsumerStatefulWidget {
  final AIMemo memo;
  final bool enabled;
  final ValueChanged<AIMemo> onSummarized;

  const _SummarizeButton({
    required this.memo,
    required this.enabled,
    required this.onSummarized,
  });

  @override
  ConsumerState<_SummarizeButton> createState() => _SummarizeButtonState();
}

class _SummarizeButtonState extends ConsumerState<_SummarizeButton> {
  bool _isLoading = false;

  Future<void> _summarize() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final service = ref.read(summarizationServiceProvider);
      if (service == null) {
        throw Exception('要約サービスが利用できません');
      }

      final result = await service.summarize(widget.memo);

      // メモを更新
      final updatedMemo = widget.memo.copyWith(
        title: result.title,
        summary: result.summary,
        isSummaryGenerated: true,
        summaryGeneratedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // DBに保存
      final db = ref.read(databaseProvider);
      await db.upsertMemo(updatedMemo);

      widget.onSummarized(updatedMemo);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('要約を生成しました'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      _logger.warning('Summarization failed', data: {'error': e.toString()});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('要約の生成に失敗しました: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // 既に要約済みの場合はバッジを表示
    if (widget.memo.isSummaryGenerated) {
      return Tooltip(
        message: '要約済み',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.auto_awesome,
            color: theme.colorScheme.primary,
            size: 20,
          ),
        ),
      );
    }

    // ローディング中
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    // 要約ボタン
    return IconButton(
      icon: const Icon(Icons.auto_awesome_outlined),
      tooltip: 'AIで要約を生成',
      onPressed: widget.enabled ? _summarize : null,
    );
  }
}
