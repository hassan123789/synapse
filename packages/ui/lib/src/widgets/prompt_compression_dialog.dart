import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/providers.dart';

/// 圧縮プロンプト生成ダイアログ
///
/// AI-to-AI Handoff 用の圧縮プロンプトを生成し、
/// クリップボードにコピーできるダイアログ。
///
/// Desktop と Web で共通で使用可能。
class PromptCompressionDialog extends ConsumerStatefulWidget {
  const PromptCompressionDialog({required this.memo, super.key});

  final AIMemo memo;

  /// ダイアログを表示
  static Future<void> show(BuildContext context, AIMemo memo) {
    return showDialog(
      context: context,
      builder: (context) => PromptCompressionDialog(memo: memo),
    );
  }

  @override
  ConsumerState<PromptCompressionDialog> createState() =>
      _PromptCompressionDialogState();
}

class _PromptCompressionDialogState
    extends ConsumerState<PromptCompressionDialog> {
  CompressedPrompt? _result;
  String _exportFormat = 'markdown'; // 'markdown' or 'json'
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _generatePrompt();
  }

  void _generatePrompt() {
    final service = ref.read(promptCompressionServiceProvider);
    final level = ref.read(compressionLevelProvider);

    setState(() {
      _result = service.compress(memo: widget.memo, level: level);
      _copied = false;
    });
  }

  String get _exportedContent {
    if (_result == null) return '';
    final service = ref.read(promptCompressionServiceProvider);

    if (_exportFormat == 'json') {
      return service.exportAsJson(_result!);
    } else {
      return service.exportAsMarkdown(_result!);
    }
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _exportedContent));
    setState(() => _copied = true);

    // 3秒後にリセット
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ヘッダー
              Row(
                children: [
                  Icon(Icons.compress, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Text(
                    t.compression.dialogTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                t.compression.dialogDescription,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // 設定セクション
              _buildSettingsSection(theme, colorScheme),
              const SizedBox(height: 16),

              // 統計情報
              if (_result != null) _buildStatsSection(theme, colorScheme),
              const SizedBox(height: 16),

              // プレビュー
              Expanded(child: _buildPreviewSection(theme, colorScheme)),
              const SizedBox(height: 16),

              // アクションボタン
              _buildActions(theme, colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsSection(ThemeData theme, ColorScheme colorScheme) {
    final level = ref.watch(compressionLevelProvider);

    return Row(
      children: [
        // 圧縮レベル選択
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.compression.level, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<CompressionLevel>(
                segments: [
                  ButtonSegment(
                    value: CompressionLevel.minimal,
                    label: Text(t.compression.levelMinimal),
                    icon: const Icon(Icons.expand),
                  ),
                  ButtonSegment(
                    value: CompressionLevel.balanced,
                    label: Text(t.compression.levelBalanced),
                    icon: const Icon(Icons.balance),
                  ),
                  ButtonSegment(
                    value: CompressionLevel.aggressive,
                    label: Text(t.compression.levelAggressive),
                    icon: const Icon(Icons.compress),
                  ),
                ],
                selected: {level},
                onSelectionChanged: (selected) {
                  ref
                      .read(compressionLevelProvider.notifier)
                      .set(selected.first);
                  _generatePrompt();
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),

        // エクスポート形式
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.compression.format, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'markdown', label: Text('Markdown')),
                ButtonSegment(value: 'json', label: Text('JSON')),
              ],
              selected: {_exportFormat},
              onSelectionChanged: (selected) {
                setState(() => _exportFormat = selected.first);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsSection(ThemeData theme, ColorScheme colorScheme) {
    final result = _result!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            theme,
            t.compression.originalTokens,
            '${result.originalTokenCount}',
            Icons.article,
          ),
          _buildStatItem(
            theme,
            t.compression.compressedTokens,
            '${result.compressedTokenCount}',
            Icons.compress,
          ),
          _buildStatItem(
            theme,
            t.compression.compressionRatio,
            '${result.compressionRatio.toStringAsFixed(1)}x',
            Icons.trending_down,
            highlight: true,
          ),
          _buildStatItem(
            theme,
            t.compression.reductionRate,
            '${((1 - 1 / result.compressionRatio) * 100).toStringAsFixed(0)}%',
            Icons.savings,
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    ThemeData theme,
    String label,
    String value,
    IconData icon, {
    bool highlight = false,
  }) {
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Icon(
          icon,
          color: highlight ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlight ? colorScheme.primary : null,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewSection(ThemeData theme, ColorScheme colorScheme) {
    if (_result == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // プレビューヘッダー
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(11),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _exportFormat == 'json'
                      ? Icons.data_object
                      : Icons.description,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  t.compression.preview,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  t.compression.characterCount(count: _exportedContent.length),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // プレビュー本文
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _exportedContent,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.actions.close),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: _copyToClipboard,
          icon: Icon(_copied ? Icons.check : Icons.copy),
          label: Text(
            _copied ? t.actions.copied : t.actions.copyToClipboard,
          ),
        ),
      ],
    );
  }
}
