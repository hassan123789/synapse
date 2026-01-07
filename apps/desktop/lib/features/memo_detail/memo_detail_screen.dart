import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../providers/memo_providers.dart';

/// UI層のLogger
final _logger = Logger.ui('MemoDetail');

/// Desktop版メモ詳細画面
///
/// SharedMemoDetailScreen をラップし、Desktop固有機能を追加:
/// - AI要約
/// - Markdownエクスポート
/// - 圧縮プロンプト生成
/// - 関連ファクト表示（Memory Agent統合）
class MemoDetailScreen extends ConsumerWidget {
  final AIMemo memo;

  const MemoDetailScreen({super.key, required this.memo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // AI設定を監視
    final aiConfig = ref.watch(aiConfigProvider);
    final hasApiKey = aiConfig.apiKey?.isNotEmpty ?? false;

    // 関連ファクトを取得
    final relatedFactsAsync = ref.watch(relatedFactsProvider(memo.id));

    return SharedMemoDetailScreen(
      memo: memo,
      allowTagEdit: true,
      showDeleteButton: false,
      relatedFacts: relatedFactsAsync.value ?? [],
      onFactTap: (fact) {
        // Memory Settings画面へ遷移
        _logger.debug(
          'Fact tapped, navigating to Memory',
          data: {'factId': fact.id},
        );
        Navigator.of(context).pop();
        ref.read(homeDestinationProvider.notifier).set(HomeDestination.memory);
      },
      extraActions: [
        // AI要約ボタン（APIキー設定時のみ表示）
        if (hasApiKey)
          _SummarizeButton(memo: memo, enabled: !memo.isSummaryGenerated),
        // エクスポート
        IconButton(
          icon: const Icon(Icons.save_alt),
          tooltip: 'Markdownでエクスポート',
          onPressed: () => _exportToMarkdown(context, memo),
        ),
        // 圧縮プロンプト生成
        IconButton(
          icon: const Icon(Icons.compress),
          tooltip: '他AIへ引き継ぎ用プロンプト生成',
          onPressed: () => PromptCompressionDialog.show(context, memo),
        ),
      ],
      extraHeaderContent: (currentMemo) {
        // AI要約セクション（要約がある場合のみ表示）
        if (!currentMemo.isSummaryGenerated || currentMemo.summary == null) {
          return const SizedBox.shrink();
        }
        return _AISummarySection(memo: currentMemo);
      },
      onColorChanged: (m, color) async {
        final repo = ref.read(memoRepositoryProvider);
        await repo.updateColor(m.id, color);
        ref.invalidate(memosProvider);
      },
      onToggleArchive: (m) async {
        final repo = ref.read(memoRepositoryProvider);
        await repo.toggleArchive(m.id);
        ref.invalidate(memosProvider);
      },
      onTagsChanged: (m, tags) async {
        final repo = ref.read(memoRepositoryProvider);
        await repo.updateTags(m.id, tags);
        ref.invalidate(memosProvider);
        ref.invalidate(allTagsProvider);
      },
    );
  }

  /// Markdownファイルとしてエクスポート
  Future<void> _exportToMarkdown(BuildContext context, AIMemo memo) async {
    _logger.info('Exporting memo to Markdown', data: {'memoId': memo.id});
    final stopwatch = Stopwatch()..start();

    final content = _generateMarkdownExport(memo);
    final fileName =
        '${memo.title.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')}.md';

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

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// Markdownエクスポート用の文字列生成
  String _generateMarkdownExport(AIMemo memo) {
    final buffer = StringBuffer();

    // ヘッダー
    buffer.writeln('# ${memo.title}');
    buffer.writeln();

    // メタ情報
    buffer.writeln('## メタ情報');
    buffer.writeln();
    buffer.writeln('| 項目 | 値 |');
    buffer.writeln('|------|-----|');
    buffer.writeln('| 作成日時 | ${_formatDate(memo.createdAt)} |');
    buffer.writeln('| 更新日時 | ${_formatDate(memo.updatedAt)} |');
    buffer.writeln('| プラットフォーム | ${memo.source.platform.name} |');
    if (memo.source.model != null) {
      buffer.writeln('| モデル | ${memo.source.model} |');
    }
    if (memo.source.workspacePath != null) {
      buffer.writeln('| ワークスペース | ${memo.source.workspacePath} |');
    }
    buffer.writeln('| メッセージ数 | ${memo.messages.length} |');
    if (memo.tags.isNotEmpty) {
      buffer.writeln('| タグ | ${memo.tags.map((t) => '#$t').join(', ')} |');
    }
    buffer.writeln();

    // 会話内容
    buffer.writeln('## 会話');
    buffer.writeln();

    for (final message in memo.messages) {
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
}

/// AI要約セクション
class _AISummarySection extends StatelessWidget {
  final AIMemo memo;

  const _AISummarySection({required this.memo});

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 14, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                'AI Summary',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (memo.summaryGeneratedAt != null)
                Text(
                  _formatDate(memo.summaryGeneratedAt!),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(memo.summary!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// AI要約ボタン
class _SummarizeButton extends ConsumerStatefulWidget {
  final AIMemo memo;
  final bool enabled;

  const _SummarizeButton({required this.memo, required this.enabled});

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

      ref.invalidate(memosProvider);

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
