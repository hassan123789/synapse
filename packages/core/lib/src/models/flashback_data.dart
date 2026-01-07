import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/services/flashback_service.dart';

/// フラッシュバックデータを保持する不変クラス
class DailyFlashbackData {
  final List<FlashbackItem> items;
  final List<AIMemo> memos;
  final DateTime generatedAt;

  const DailyFlashbackData({
    required this.items,
    required this.memos,
    required this.generatedAt,
  });

  int get itemCount => items.length;

  AIMemo? getMemo(String memoId) {
    try {
      return memos.firstWhere((m) => m.id == memoId);
    } catch (_) {
      return null;
    }
  }
}

/// Flashback セッション状態（不変）
class FlashbackSessionState {
  final int currentIndex;
  final Set<String> completedMemoIds;
  final bool isCompleted;

  const FlashbackSessionState({
    this.currentIndex = 0,
    this.completedMemoIds = const {},
    this.isCompleted = false,
  });

  FlashbackSessionState copyWith({
    int? currentIndex,
    Set<String>? completedMemoIds,
    bool? isCompleted,
  }) {
    return FlashbackSessionState(
      currentIndex: currentIndex ?? this.currentIndex,
      completedMemoIds: completedMemoIds ?? this.completedMemoIds,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
