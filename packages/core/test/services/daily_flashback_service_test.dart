import 'package:test/test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('DailyFlashbackService', () {
    late DailyFlashbackService service;

    setUp(() {
      service = DailyFlashbackService();
    });

    AIMemo _createMemo({
      required String id,
      required DateTime capturedAt,
      bool isArchived = false,
    }) {
      return AIMemo(
        id: id,
        title: 'Test Memo $id',
        source: const AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
        messages: const [
          Message(role: MessageRole.user, content: 'Test message'),
        ],
        createdAt: capturedAt,
        updatedAt: capturedAt,
        capturedAt: capturedAt,
        isArchived: isArchived,
      );
    }

    group('generateDailyFlashback', () {
      test('returns empty list when no memos available', () {
        final result = service.generateDailyFlashback(memos: []);

        expect(result, isEmpty);
      });

      test('includes spaced repetition items for due cards', () {
        final now = DateTime.now();
        final memos = [
          _createMemo(id: 'memo-1', capturedAt: now),
          _createMemo(id: 'memo-2', capturedAt: now),
        ];
        final dueCards = {'memo-1'};

        final result = service.generateDailyFlashback(
          memos: memos,
          dueCards: dueCards,
        );

        final srItems = result
            .where((item) => item.type == FlashbackType.spacedRepetition)
            .toList();
        expect(srItems, isNotEmpty);
        expect(srItems.any((item) => item.memoId == 'memo-1'), isTrue);
      });

      test('gives higher priority to pinned memos in SR', () {
        final now = DateTime.now();
        final memos = [
          _createMemo(id: 'memo-1', capturedAt: now),
          _createMemo(id: 'memo-2', capturedAt: now),
        ];
        final dueCards = {'memo-1', 'memo-2'};
        final pinnedMemoIds = {'memo-1'};

        final result = service.generateDailyFlashback(
          memos: memos,
          dueCards: dueCards,
          pinnedMemoIds: pinnedMemoIds,
        );

        final pinnedItem = result.firstWhere((item) => item.memoId == 'memo-1');
        final unpinnedItem = result.firstWhere(
          (item) => item.memoId == 'memo-2',
        );

        expect(pinnedItem.priority, greaterThan(unpinnedItem.priority));
      });

      test('includes serendipity items from available memos', () {
        final now = DateTime.now();
        final memos = List.generate(
          10,
          (i) => _createMemo(
            id: 'memo-$i',
            capturedAt: now.subtract(Duration(days: i + 30)),
          ),
        );

        final result = service.generateDailyFlashback(memos: memos);

        final serendipityItems = result
            .where((item) => item.type == FlashbackType.serendipity)
            .toList();
        expect(serendipityItems.length, lessThanOrEqualTo(3));
        expect(
          serendipityItems.every((item) => item.label == '偶然の再発見'),
          isTrue,
        );
      });

      test('excludes archived memos from serendipity', () {
        final now = DateTime.now();
        final memos = [
          _createMemo(
            id: 'archived-1',
            capturedAt: now.subtract(const Duration(days: 30)),
            isArchived: true,
          ),
          _createMemo(
            id: 'active-1',
            capturedAt: now.subtract(const Duration(days: 30)),
          ),
        ];

        final result = service.generateDailyFlashback(memos: memos);

        expect(result.every((item) => item.memoId != 'archived-1'), isTrue);
      });

      test('includes time capsule items for one year ago', () {
        final now = DateTime.now();
        final oneYearAgo = DateTime(now.year - 1, now.month, now.day);
        final memos = [_createMemo(id: 'year-old', capturedAt: oneYearAgo)];

        final result = service.generateDailyFlashback(memos: memos);

        final timeCapsuleItems = result
            .where((item) => item.type == FlashbackType.timeCapsule)
            .toList();
        expect(
          timeCapsuleItems.any((item) => item.memoId == 'year-old'),
          isTrue,
        );
        expect(timeCapsuleItems.any((item) => item.label == '1年前の今日'), isTrue);
      });

      test('includes time capsule items for one month ago', () {
        final now = DateTime.now();
        final oneMonthAgo = DateTime(now.year, now.month - 1, now.day);
        final memos = [_createMemo(id: 'month-old', capturedAt: oneMonthAgo)];

        final result = service.generateDailyFlashback(memos: memos);

        final timeCapsuleItems = result
            .where((item) => item.type == FlashbackType.timeCapsule)
            .toList();
        expect(
          timeCapsuleItems.any((item) => item.memoId == 'month-old'),
          isTrue,
        );
        expect(timeCapsuleItems.any((item) => item.label == '1ヶ月前の今日'), isTrue);
      });

      test('includes time capsule items for one week ago', () {
        final now = DateTime.now();
        final oneWeekAgo = now.subtract(const Duration(days: 7));
        final memos = [_createMemo(id: 'week-old', capturedAt: oneWeekAgo)];

        final result = service.generateDailyFlashback(memos: memos);

        final timeCapsuleItems = result
            .where((item) => item.type == FlashbackType.timeCapsule)
            .toList();
        expect(
          timeCapsuleItems.any((item) => item.memoId == 'week-old'),
          isTrue,
        );
        expect(timeCapsuleItems.any((item) => item.label == '1週間前の今日'), isTrue);
      });

      test('does not duplicate memos across categories', () {
        final now = DateTime.now();
        final oneYearAgo = DateTime(now.year - 1, now.month, now.day);
        final memos = [_createMemo(id: 'multi-match', capturedAt: oneYearAgo)];
        final dueCards = {'multi-match'};

        final result = service.generateDailyFlashback(
          memos: memos,
          dueCards: dueCards,
        );

        final memoIds = result.map((item) => item.memoId).toList();
        expect(memoIds.where((id) => id == 'multi-match').length, equals(1));
      });

      test('limits total items to targetCount', () {
        final now = DateTime.now();
        final memos = List.generate(
          50,
          (i) => _createMemo(
            id: 'memo-$i',
            capturedAt: now.subtract(Duration(days: i)),
          ),
        );
        final dueCards = Set<String>.from(List.generate(20, (i) => 'memo-$i'));

        final result = service.generateDailyFlashback(
          memos: memos,
          dueCards: dueCards,
        );

        expect(
          result.length,
          lessThanOrEqualTo(DailyFlashbackService.targetCount),
        );
      });

      test('sorts items by priority (highest first)', () {
        final now = DateTime.now();
        final oneYearAgo = DateTime(now.year - 1, now.month, now.day);
        final memos = [
          _createMemo(id: 'sr-memo', capturedAt: now),
          _createMemo(id: 'year-old', capturedAt: oneYearAgo),
          _createMemo(
            id: 'random',
            capturedAt: now.subtract(const Duration(days: 100)),
          ),
        ];
        final dueCards = {'sr-memo'};

        final result = service.generateDailyFlashback(
          memos: memos,
          dueCards: dueCards,
        );

        // Verify items are sorted by priority
        for (var i = 0; i < result.length - 1; i++) {
          expect(
            result[i].priority,
            greaterThanOrEqualTo(result[i + 1].priority),
          );
        }
      });
    });

    group('constants', () {
      test('targetCount is 10', () {
        expect(DailyFlashbackService.targetCount, 10);
      });

      test('serendipitySlots is 3', () {
        expect(DailyFlashbackService.serendipitySlots, 3);
      });

      test('timeCapsuleSlots is 3', () {
        expect(DailyFlashbackService.timeCapsuleSlots, 3);
      });

      test('spacedRepetitionSlots is 4', () {
        expect(DailyFlashbackService.spacedRepetitionSlots, 4);
      });
    });

    group('flashbackService property', () {
      test('returns injected FlashbackService', () {
        final customService = FlashbackService(desiredRetention: 0.85);
        final dailyService = DailyFlashbackService(
          flashbackService: customService,
        );

        expect(dailyService.flashbackService, same(customService));
      });

      test('creates default FlashbackService if not provided', () {
        expect(service.flashbackService, isNotNull);
        expect(service.flashbackService, isA<FlashbackService>());
      });
    });
  });

  group('FlashbackItem', () {
    test('creates with required fields', () {
      final item = FlashbackItem(
        memoId: 'test-memo',
        type: FlashbackType.spacedRepetition,
      );

      expect(item.memoId, 'test-memo');
      expect(item.type, FlashbackType.spacedRepetition);
      expect(item.priority, 1.0);
      expect(item.label, isNull);
    });

    test('creates with all optional fields', () {
      final item = FlashbackItem(
        memoId: 'test-memo',
        type: FlashbackType.timeCapsule,
        label: '1年前の今日',
        priority: 1.3,
      );

      expect(item.label, '1年前の今日');
      expect(item.priority, 1.3);
    });
  });

  group('FlashbackType', () {
    test('has all expected values', () {
      expect(FlashbackType.values, contains(FlashbackType.spacedRepetition));
      expect(FlashbackType.values, contains(FlashbackType.timeCapsule));
      expect(FlashbackType.values, contains(FlashbackType.serendipity));
    });
  });
}
