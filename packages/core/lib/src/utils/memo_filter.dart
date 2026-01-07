import 'package:synapse_core/l10n/strings.g.dart';
import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/models/ai_source.dart';

/// アーカイブ表示フィルター
enum MemoFilterOption {
  active,
  archived,
  all
  ;

  /// Get localized label for this filter option
  String get label {
    return switch (this) {
      MemoFilterOption.active => t.filter.active,
      MemoFilterOption.archived => t.filter.archived,
      MemoFilterOption.all => t.filter.all,
    };
  }
}

/// ソースフィルターオプション
enum SourceFilterOption {
  all(null),
  copilot(AIPlatform.copilot),
  claudeDesktop(AIPlatform.claude),
  chatgpt(AIPlatform.chatgpt)
  ;

  final AIPlatform? platform;
  const SourceFilterOption(this.platform);

  /// Get localized label for this filter option
  String get label {
    return switch (this) {
      SourceFilterOption.all => t.filter.allSources,
      SourceFilterOption.copilot => 'Copilot',
      SourceFilterOption.claudeDesktop => 'Claude',
      SourceFilterOption.chatgpt => 'ChatGPT',
    };
  }
}

/// 日付範囲フィルターオプション
enum DateRangeFilterOption {
  all,
  today,
  thisWeek,
  thisMonth,
  last3Months
  ;

  /// Get localized label for this filter option
  String get label {
    return switch (this) {
      DateRangeFilterOption.all => t.filter.allTime,
      DateRangeFilterOption.today => t.filter.today,
      DateRangeFilterOption.thisWeek => t.filter.thisWeek,
      DateRangeFilterOption.thisMonth => t.filter.thisMonth,
      DateRangeFilterOption.last3Months => t.filter.last3Months,
    };
  }

  /// フィルター対象の開始日時を取得
  DateTime? get startDate {
    final now = DateTime.now();
    return switch (this) {
      DateRangeFilterOption.all => null,
      DateRangeFilterOption.today => DateTime(now.year, now.month, now.day),
      DateRangeFilterOption.thisWeek => DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1)),
      DateRangeFilterOption.thisMonth => DateTime(now.year, now.month),
      DateRangeFilterOption.last3Months => DateTime(now.year, now.month - 2),
    };
  }
}

/// すべてのフィルターを適用
List<AIMemo> applyAllFilters(
  List<AIMemo> memos, {
  required SourceFilterOption sourceFilter,
  required DateRangeFilterOption dateFilter,
  required MemoFilterOption archiveFilter,
}) {
  var result = memos;

  // ソースフィルター
  if (sourceFilter.platform != null) {
    result = result
        .where((m) => m.source.platform == sourceFilter.platform)
        .toList();
  }

  // 日付範囲フィルター
  final startDate = dateFilter.startDate;
  if (startDate != null) {
    result = result.where((m) => m.updatedAt.isAfter(startDate)).toList();
  }

  // アーカイブフィルター
  return switch (archiveFilter) {
    MemoFilterOption.active => result.where((m) => !m.isArchived).toList(),
    MemoFilterOption.archived => result.where((m) => m.isArchived).toList(),
    MemoFilterOption.all => result,
  };
}
