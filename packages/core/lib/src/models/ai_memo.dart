import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:synapse_core/src/models/ai_source.dart';
import 'package:synapse_core/src/models/message.dart';

part 'ai_memo.freezed.dart';
part 'ai_memo.g.dart';

/// Color labels for memos
enum MemoColor {
  none,
  red,
  orange,
  yellow,
  green,
  blue,
  purple,
}

/// Sync status for cloud synchronization
enum SyncStatus {
  local,
  synced,
  pending,
}

/// An AI conversation memo
@freezed
abstract class AIMemo with _$AIMemo {
  const factory AIMemo({
    required String id,
    required String title,
    required AISource source,
    required List<Message> messages,
    // Metadata
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime capturedAt,
    String? summary,

    // AI Summary (auto-generated)
    /// AIによって要約が生成済みかどうか
    @Default(false) bool isSummaryGenerated,

    /// 要約が生成された日時
    DateTime? summaryGeneratedAt,

    // Organization
    @Default([]) List<String> tags,
    @Default(MemoColor.none) MemoColor color,
    @Default(false) bool isPinned,
    @Default(false) bool isArchived,

    // Sync
    @Default(SyncStatus.local) SyncStatus syncStatus,
    DateTime? lastSyncedAt,
  }) = _AIMemo;

  factory AIMemo.fromJson(Map<String, dynamic> json) => _$AIMemoFromJson(json);
}
