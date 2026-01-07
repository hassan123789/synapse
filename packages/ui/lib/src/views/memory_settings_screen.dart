import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/widgets/memory/memory_widgets.dart';

/// メモリ設定画面
///
/// ChatGPT Memory Settings スタイルのUI:
/// - 蓄積された知識（MemoryFact）の一覧
/// - カテゴリフィルタリング
/// - 検索
/// - 検証/削除/アーカイブ操作
/// - 統計サマリー
///
/// ## 世界最高水準のデザイン原則
/// - **Progressive Disclosure**: 初期表示は簡潔、詳細は展開可能
/// - **User Control**: 各ファクトの検証・削除を個別に操作可能
/// - **Traceability**: 各ファクトのソース（抽出元メモ）を明示
/// - **Feedback Loop**: 操作結果を即座にフィードバック
class MemorySettingsScreen extends StatefulWidget {
  /// 全ファクト一覧
  final List<MemoryFact> facts;

  /// ローディング中か
  final bool isLoading;

  /// 統計情報
  final MemoryStatistics? statistics;

  /// ファクト検証時のコールバック
  final Future<void> Function(MemoryFact fact, {required bool isVerified})?
  onVerifyFact;

  /// ファクト削除時のコールバック
  final Future<void> Function(MemoryFact fact)? onDeleteFact;

  /// ファクトアーカイブ時のコールバック
  final Future<void> Function(MemoryFact fact, {required bool isArchived})?
  onArchiveFact;

  /// ファクトタップ時のコールバック（ソースメモへ遷移など）
  final ValueChanged<MemoryFact>? onFactTap;

  /// 戻るボタンのコールバック
  final VoidCallback? onBack;

  /// メモ分析開始時のコールバック
  final Future<void> Function()? onStartAnalysis;

  /// 分析中かどうか
  final bool isAnalyzing;

  /// 分析の進捗（0.0〜1.0）
  final double analysisProgress;

  /// 分析対象のメモ数
  final int? totalMemosToAnalyze;

  const MemorySettingsScreen({
    required this.facts,
    this.isLoading = false,
    this.statistics,
    this.onVerifyFact,
    this.onDeleteFact,
    this.onArchiveFact,
    this.onFactTap,
    this.onBack,
    this.onStartAnalysis,
    this.isAnalyzing = false,
    this.analysisProgress = 0.0,
    this.totalMemosToAnalyze,
    super.key,
  });

  @override
  State<MemorySettingsScreen> createState() => _MemorySettingsScreenState();
}

class _MemorySettingsScreenState extends State<MemorySettingsScreen> {
  /// 選択中のカテゴリ（null = 全て）
  FactCategory? _selectedCategory;

  /// 検索クエリ
  String _searchQuery = '';

  /// フィルタ後のファクト一覧
  List<MemoryFact> get _filteredFacts {
    var filtered = widget.facts;

    // カテゴリフィルタ
    if (_selectedCategory != null) {
      filtered = filtered
          .where((f) => f.category == _selectedCategory)
          .toList();
    }

    // 検索フィルタ
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((f) {
        return f.content.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onBack,
              )
            : null,
        title: Row(
          children: [
            Icon(Icons.psychology, color: colorScheme.primary),
            const SizedBox(width: 8),
            const Text('Memory'),
          ],
        ),
        actions: [
          if (widget.statistics != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${widget.statistics!.totalFacts} 件の知識',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // 統計サマリー
          if (widget.statistics != null && !widget.isLoading)
            _StatisticsSummary(statistics: widget.statistics!),

          // カテゴリフィルター + 全チャットメモリー作成ボタン
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _CategoryFilterChips(
                    selectedCategory: _selectedCategory,
                    onCategoryChanged: (category) {
                      setState(() => _selectedCategory = category);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                // 手動全チャットメモリー作成ボタン
                _CreateMemoryButton(
                  onPressed: widget.onStartAnalysis,
                  isAnalyzing: widget.isAnalyzing,
                  analysisProgress: widget.analysisProgress,
                ),
              ],
            ),
          ),

          // 検索バー
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: '知識を検索...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),

          const SizedBox(height: 16),

          // ファクト一覧
          Expanded(
            child: widget.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredFacts.isEmpty
                ? _EmptyState(
                    hasFilters:
                        _selectedCategory != null || _searchQuery.isNotEmpty,
                    onStartAnalysis: widget.onStartAnalysis,
                    isAnalyzing: widget.isAnalyzing,
                    analysisProgress: widget.analysisProgress,
                    totalMemosToAnalyze: widget.totalMemosToAnalyze,
                  )
                : _FactList(
                    facts: _filteredFacts,
                    onVerifyFact: widget.onVerifyFact,
                    onDeleteFact: widget.onDeleteFact,
                    onArchiveFact: widget.onArchiveFact,
                    onFactTap: widget.onFactTap,
                  ),
          ),
        ],
      ),
    );
  }
}

/// 統計サマリー
class _StatisticsSummary extends StatelessWidget {
  final MemoryStatistics statistics;

  const _StatisticsSummary({required this.statistics});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer.withValues(alpha: 0.3),
            colorScheme.secondaryContainer.withValues(alpha: 0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            icon: Icons.lightbulb_outline,
            value: '${statistics.totalFacts}',
            label: '総知識',
            color: Colors.amber,
          ),
          _StatItem(
            icon: Icons.verified_outlined,
            value: '${statistics.verifiedFacts}',
            label: '検証済み',
            color: Colors.green,
          ),
          _StatItem(
            icon: Icons.hub_outlined,
            value: '${statistics.totalEntities}',
            label: 'エンティティ',
            color: Colors.blue,
          ),
          _StatItem(
            icon: Icons.link,
            value: '${statistics.totalLinks}',
            label: 'リンク',
            color: Colors.purple,
          ),
        ],
      ),
    );
  }
}

/// 統計アイテム
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
        ),
      ],
    );
  }
}

/// カテゴリフィルターチップ
class _CategoryFilterChips extends StatelessWidget {
  final FactCategory? selectedCategory;
  final ValueChanged<FactCategory?> onCategoryChanged;

  const _CategoryFilterChips({
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // 全て
          _FilterChip(
            label: '全て',
            icon: Icons.all_inclusive,
            isSelected: selectedCategory == null,
            onTap: () => onCategoryChanged(null),
          ),
          const SizedBox(width: 8),
          // 各カテゴリ
          ...FactCategory.values.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterChip(
                label: _getCategoryLabel(category),
                icon: _getCategoryIcon(category),
                color: _getCategoryColor(category),
                isSelected: selectedCategory == category,
                onTap: () => onCategoryChanged(category),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _getCategoryLabel(FactCategory category) {
    return switch (category) {
      FactCategory.preference => '好み',
      FactCategory.personal => '個人情報',
      FactCategory.work => '仕事',
      FactCategory.interest => '興味',
      FactCategory.skill => 'スキル',
      FactCategory.goal => '目標',
      FactCategory.other => 'その他',
    };
  }

  IconData _getCategoryIcon(FactCategory category) {
    return switch (category) {
      FactCategory.preference => Icons.favorite_outline,
      FactCategory.personal => Icons.person_outline,
      FactCategory.work => Icons.work_outline,
      FactCategory.interest => Icons.star_outline,
      FactCategory.skill => Icons.code,
      FactCategory.goal => Icons.flag_outlined,
      FactCategory.other => Icons.more_horiz,
    };
  }

  Color _getCategoryColor(FactCategory category) {
    return switch (category) {
      FactCategory.preference => Colors.pink,
      FactCategory.personal => Colors.blue,
      FactCategory.work => Colors.orange,
      FactCategory.interest => Colors.purple,
      FactCategory.skill => Colors.teal,
      FactCategory.goal => Colors.green,
      FactCategory.other => Colors.grey,
    };
  }
}

/// フィルターチップ
class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveColor = color ?? colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? effectiveColor.withValues(alpha: 0.15)
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? effectiveColor
                : colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? effectiveColor : theme.hintColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected ? effectiveColor : theme.hintColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 空状態
class _EmptyState extends StatelessWidget {
  final bool hasFilters;
  final Future<void> Function()? onStartAnalysis;
  final bool isAnalyzing;
  final double analysisProgress;
  final int? totalMemosToAnalyze;

  const _EmptyState({
    required this.hasFilters,
    this.onStartAnalysis,
    this.isAnalyzing = false,
    this.analysisProgress = 0.0,
    this.totalMemosToAnalyze,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.search_off : Icons.psychology_outlined,
            size: 64,
            color: theme.hintColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? '該当する知識が見つかりません' : 'まだ知識がありません',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters ? 'フィルターを変更してみてください' : 'メモを分析すると、知識が自動抽出されます',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
          // 分析ボタンまたは進捗
          if (!hasFilters && onStartAnalysis != null) ...[
            const SizedBox(height: 24),
            if (isAnalyzing) ...[
              SizedBox(
                width: 200,
                child: Column(
                  children: [
                    LinearProgressIndicator(value: analysisProgress),
                    const SizedBox(height: 8),
                    Text(
                      '分析中... ${(analysisProgress * 100).toInt()}%',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (totalMemosToAnalyze != null)
                      Text(
                        '$totalMemosToAnalyze 件のメモを処理中',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                  ],
                ),
              ),
            ] else
              FilledButton.icon(
                onPressed: onStartAnalysis,
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  totalMemosToAnalyze != null
                      ? '$totalMemosToAnalyze件のメモを分析'
                      : 'メモを分析',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// ファクト一覧
class _FactList extends StatelessWidget {
  final List<MemoryFact> facts;
  final Future<void> Function(MemoryFact, {required bool isVerified})?
  onVerifyFact;
  final Future<void> Function(MemoryFact)? onDeleteFact;
  final Future<void> Function(MemoryFact, {required bool isArchived})?
  onArchiveFact;
  final ValueChanged<MemoryFact>? onFactTap;

  const _FactList({
    required this.facts,
    this.onVerifyFact,
    this.onDeleteFact,
    this.onArchiveFact,
    this.onFactTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: facts.length,
      itemBuilder: (context, index) {
        final fact = facts[index];
        return _FactCard(
          fact: fact,
          onVerify: onVerifyFact,
          onDelete: onDeleteFact,
          onArchive: onArchiveFact,
          onTap: onFactTap,
        );
      },
    );
  }
}

/// ファクトカード
///
/// ChatGPT Memory List スタイル:
/// - 主題とコンテンツ
/// - カテゴリバッジ
/// - 検証状態
/// - 操作ボタン（ホバー/タップで表示）
class _FactCard extends StatefulWidget {
  final MemoryFact fact;
  final Future<void> Function(MemoryFact, {required bool isVerified})? onVerify;
  final Future<void> Function(MemoryFact)? onDelete;
  final Future<void> Function(MemoryFact, {required bool isArchived})?
  onArchive;
  final ValueChanged<MemoryFact>? onTap;

  const _FactCard({
    required this.fact,
    this.onVerify,
    this.onDelete,
    this.onArchive,
    this.onTap,
  });

  @override
  State<_FactCard> createState() => _FactCardState();
}

class _FactCardState extends State<_FactCard> {
  bool _isHovered = false;
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fact = widget.fact;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap != null ? () => widget.onTap!(fact) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isHovered
                ? colorScheme.surfaceContainerHighest
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? colorScheme.outlineVariant
                  : colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ヘッダー: カテゴリ + 検証状態
              Row(
                children: [
                  MemoryCategoryBadge(category: fact.category),
                  const SizedBox(width: 8),
                  if (fact.isVerified)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 12,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '検証済み',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  // 操作ボタン（ホバー時のみ表示）
                  if (_isHovered || _isDeleting) _buildActions(context),
                ],
              ),

              const SizedBox(height: 12),

              // コンテンツ
              Text(fact.content, style: theme.textTheme.bodyMedium),

              // 抽出日時
              const SizedBox(height: 8),
              Text(
                '抽出: ${_formatDate(fact.createdAt)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final fact = widget.fact;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 検証トグル
        if (widget.onVerify != null)
          IconButton(
            icon: Icon(
              fact.isVerified ? Icons.verified : Icons.verified_outlined,
              size: 20,
            ),
            tooltip: fact.isVerified ? '検証を取り消し' : '検証する',
            color: fact.isVerified ? Colors.green : null,
            onPressed: () =>
                widget.onVerify!(fact, isVerified: !fact.isVerified),
          ),
        // 削除
        if (widget.onDelete != null)
          IconButton(
            icon: _isDeleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline, size: 20),
            tooltip: '削除',
            onPressed: _isDeleting ? null : () => _confirmDelete(context),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('知識を削除'),
        content: Text(
          '「${widget.fact.content.length > 50 ? '${widget.fact.content.substring(0, 50)}...' : widget.fact.content}」を削除しますか？\n\nこの操作は取り消せません。',
        ),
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

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    await widget.onDelete?.call(widget.fact);
    if (mounted) {
      setState(() => _isDeleting = false);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }
}

/// 手動メモリー作成ボタン
class _CreateMemoryButton extends StatelessWidget {
  final Future<void> Function()? onPressed;
  final bool isAnalyzing;
  final double analysisProgress;

  const _CreateMemoryButton({
    required this.onPressed,
    required this.isAnalyzing,
    required this.analysisProgress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (isAnalyzing) {
      // 分析中: プログレス表示
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colorScheme.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                value: analysisProgress > 0 ? analysisProgress : null,
                strokeWidth: 2,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              analysisProgress > 0
                  ? '${(analysisProgress * 100).toInt()}%'
                  : '分析中...',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Tooltip(
      message: '全てのチャットからメモリーを抽出',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withValues(alpha: 0.1),
                  colorScheme.secondary.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  '全抽出',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
