import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/src/widgets/flashback_card.dart';

/// Flashback カードスワイパー
///
/// Tinder風のスワイプUIでFlashbackカードを表示
class FlashbackCardSwiper extends StatefulWidget {

  const FlashbackCardSwiper({
    required this.memos, required this.items, super.key,
    this.onRating,
    this.onMemoTap,
    this.onComplete,
  });
  /// 表示するメモリスト
  final List<AIMemo> memos;

  /// Flashback アイテムリスト
  final List<FlashbackItem> items;

  /// 復習評価コールバック
  final void Function(String memoId, ReviewRating rating)? onRating;

  /// カードタップ時コールバック
  final void Function(AIMemo memo)? onMemoTap;

  /// すべて完了時コールバック
  final VoidCallback? onComplete;

  @override
  State<FlashbackCardSwiper> createState() => _FlashbackCardSwiperState();
}

class _FlashbackCardSwiperState extends State<FlashbackCardSwiper> {
  int _currentIndex = 0;

  AIMemo? _getMemoForItem(FlashbackItem item) {
    try {
      return widget.memos.firstWhere((m) => m.id == item.memoId);
    } catch (_) {
      return null;
    }
  }

  void _next() {
    if (_currentIndex < widget.items.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      widget.onComplete?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return _buildEmptyState(context);
    }

    final currentItem = widget.items[_currentIndex];
    final memo = _getMemoForItem(currentItem);

    if (memo == null) {
      // メモが見つからない場合は次へ
      WidgetsBinding.instance.addPostFrameCallback((_) => _next());
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // プログレス
        _buildProgress(context),

        const SizedBox(height: 16),

        // カード
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FlashbackCardWidget(
              memo: memo,
              type: currentItem.type,
              label: currentItem.label,
              onTap: () => widget.onMemoTap?.call(memo),
              onRating: (rating) {
                widget.onRating?.call(memo.id, rating);
                _next();
              },
            ),
          ),
        ),

        const SizedBox(height: 16),

        // 簡易ナビゲーション（FSRS以外のカード用）
        if (currentItem.type != FlashbackType.spacedRepetition)
          _buildSimpleActions(context),
      ],
    );
  }

  Widget _buildProgress(BuildContext context) {
    final theme = Theme.of(context);
    final progress = ((_currentIndex + 1) / widget.items.length).clamp(
      0.0,
      1.0,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            '${_currentIndex + 1}/${widget.items.length}',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: progress, minHeight: 6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // スキップ
          OutlinedButton.icon(
            onPressed: _next,
            icon: const Icon(Icons.skip_next),
            label: const Text('スキップ'),
          ),
          const SizedBox(width: 16),
          // 見た（Good評価として記録）
          FilledButton.icon(
            onPressed: () {
              final currentItem = widget.items[_currentIndex];
              widget.onRating?.call(currentItem.memoId, ReviewRating.good);
              _next();
            },
            icon: const Icon(Icons.check),
            label: const Text('見た'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.celebration, size: 64, color: colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            '🎉 今日のフラッシュバックは完了！',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'また明日お会いしましょう',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }
}
