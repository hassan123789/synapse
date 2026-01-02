import 'dart:math';
import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/services/flashback_service.dart';

/// Daily Flashback を生成するサービス
///
/// 複数のソースから再発見アイテムを収集し、
/// 優先度に基づいてソートして返す
class DailyFlashbackService {

  DailyFlashbackService({FlashbackService? flashbackService})
    : _flashbackService = flashbackService ?? FlashbackService();
  final FlashbackService _flashbackService;
  final Random _random = Random();

  /// Daily Flashback の目標枚数
  static const int targetCount = 10;

  /// 各カテゴリの枠数
  static const int serendipitySlots = 3;
  static const int timeCapsuleSlots = 3;
  static const int spacedRepetitionSlots = 4;

  /// Daily Flashback アイテムを生成
  ///
  /// [memos] - 全メモリスト
  /// [dueCards] - 今日復習予定のFSRSカード（memoIdのSet）
  /// [pinnedMemoIds] - ピン留めされたメモID
  List<FlashbackItem> generateDailyFlashback({
    required List<AIMemo> memos,
    Set<String> dueCards = const {},
    Set<String> pinnedMemoIds = const {},
  }) {
    final items = <FlashbackItem>[];
    final usedMemoIds = <String>{};
    final now = DateTime.now();

    // 1. Time Capsule（1年前/1ヶ月前/1週間前の今日）
    final timeCapsuleItems = _getTimeCapsuleItems(memos, now);
    for (final item in timeCapsuleItems.take(timeCapsuleSlots)) {
      if (!usedMemoIds.contains(item.memoId)) {
        items.add(item);
        usedMemoIds.add(item.memoId);
      }
    }

    // 2. Spaced Repetition（FSRSで今日復習予定）
    final srItems = memos
        .where((m) => dueCards.contains(m.id) && !usedMemoIds.contains(m.id))
        .take(spacedRepetitionSlots)
        .map(
          (m) => FlashbackItem(
            memoId: m.id,
            type: FlashbackType.spacedRepetition,
            priority: pinnedMemoIds.contains(m.id) ? 1.5 : 1.0,
          ),
        );

    for (final item in srItems) {
      items.add(item);
      usedMemoIds.add(item.memoId);
    }

    // 3. Serendipity（ランダム再発見）
    final availableForSerendipity = memos
        .where((m) => !usedMemoIds.contains(m.id) && !m.isArchived)
        .toList();

    if (availableForSerendipity.isNotEmpty) {
      availableForSerendipity.shuffle(_random);
      for (final memo in availableForSerendipity.take(serendipitySlots)) {
        items.add(
          FlashbackItem(
            memoId: memo.id,
            type: FlashbackType.serendipity,
            label: '偶然の再発見',
            priority: 0.8,
          ),
        );
        usedMemoIds.add(memo.id);
      }
    }

    // 優先度でソート（高い順）
    items.sort((a, b) => b.priority.compareTo(a.priority));

    return items.take(targetCount).toList();
  }

  /// Time Capsule アイテムを取得
  List<FlashbackItem> _getTimeCapsuleItems(List<AIMemo> memos, DateTime now) {
    final items = <FlashbackItem>[];

    // 1年前の今日
    final oneYearAgo = DateTime(now.year - 1, now.month, now.day);
    final oneYearAgoMemos = _getMemosOnDate(memos, oneYearAgo);
    for (final memo in oneYearAgoMemos) {
      items.add(
        FlashbackItem(
          memoId: memo.id,
          type: FlashbackType.timeCapsule,
          label: '1年前の今日',
          priority: 1.3,
        ),
      );
    }

    // 1ヶ月前の今日
    final oneMonthAgo = DateTime(now.year, now.month - 1, now.day);
    final oneMonthAgoMemos = _getMemosOnDate(memos, oneMonthAgo);
    for (final memo in oneMonthAgoMemos) {
      items.add(
        FlashbackItem(
          memoId: memo.id,
          type: FlashbackType.timeCapsule,
          label: '1ヶ月前の今日',
          priority: 1.2,
        ),
      );
    }

    // 1週間前の今日
    final oneWeekAgo = now.subtract(const Duration(days: 7));
    final oneWeekAgoMemos = _getMemosOnDate(memos, oneWeekAgo);
    for (final memo in oneWeekAgoMemos) {
      items.add(
        FlashbackItem(
          memoId: memo.id,
          type: FlashbackType.timeCapsule,
          label: '1週間前の今日',
          priority: 1.1,
        ),
      );
    }

    return items;
  }

  /// 指定日付のメモを取得（±1日の範囲）
  List<AIMemo> _getMemosOnDate(List<AIMemo> memos, DateTime targetDate) {
    return memos.where((memo) {
      final memoDate = memo.capturedAt;
      final daysDiff = memoDate.difference(targetDate).inDays.abs();
      return daysDiff <= 1 && !memo.isArchived;
    }).toList();
  }

  FlashbackService get flashbackService => _flashbackService;
}
