import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('SummarizationResult', () {
    group('fromJson/toJson', () {
      test('should serialize and deserialize with all fields', () {
        const result = SummarizationResult(
          title: 'Test Title',
          summary: 'Test summary content',
          inputTokens: 100,
          outputTokens: 50,
          durationMs: 1500,
        );

        final jsonString = jsonEncode(result.toJson());
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        final restored = SummarizationResult.fromJson(json);

        expect(restored.title, 'Test Title');
        expect(restored.summary, 'Test summary content');
        expect(restored.inputTokens, 100);
        expect(restored.outputTokens, 50);
        expect(restored.durationMs, 1500);
      });

      test('should serialize and deserialize with defaults', () {
        const result = SummarizationResult(
          title: 'Minimal',
          summary: 'Minimal summary',
        );

        final jsonString = jsonEncode(result.toJson());
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        final restored = SummarizationResult.fromJson(json);

        expect(restored.title, 'Minimal');
        expect(restored.summary, 'Minimal summary');
        expect(restored.inputTokens, 0);
        expect(restored.outputTokens, 0);
        expect(restored.durationMs, 0);
      });
    });

    group('copyWith', () {
      test('should create a copy with updated title', () {
        const original = SummarizationResult(
          title: 'Original',
          summary: 'Original summary',
          inputTokens: 100,
        );

        final updated = original.copyWith(title: 'Updated');

        expect(original.title, 'Original');
        expect(updated.title, 'Updated');
        expect(updated.summary, original.summary);
        expect(updated.inputTokens, original.inputTokens);
      });

      test('should create a copy with updated durationMs', () {
        const original = SummarizationResult(
          title: 'Test',
          summary: 'Summary',
        );

        final updated = original.copyWith(durationMs: 2500);

        expect(original.durationMs, 0);
        expect(updated.durationMs, 2500);
      });
    });

    group('equality', () {});

    group('equality', () {
      test('should be equal with same values', () {
        const result1 = SummarizationResult(
          title: 'Test',
          summary: 'Summary',
          inputTokens: 100,
          outputTokens: 50,
          durationMs: 1000,
        );

        const result2 = SummarizationResult(
          title: 'Test',
          summary: 'Summary',
          inputTokens: 100,
          outputTokens: 50,
          durationMs: 1000,
        );

        expect(result1, equals(result2));
        expect(result1.hashCode, equals(result2.hashCode));
      });

      test('should not be equal with different values', () {
        const result1 = SummarizationResult(
          title: 'Test1',
          summary: 'Summary',
        );

        const result2 = SummarizationResult(
          title: 'Test2',
          summary: 'Summary',
        );

        expect(result1, isNot(equals(result2)));
      });
    });
  });

  group('SummarizationState', () {
    test('should have all expected values', () {
      expect(SummarizationState.values, hasLength(4));
      expect(SummarizationState.values, contains(SummarizationState.idle));
      expect(
        SummarizationState.values,
        contains(SummarizationState.summarizing),
      );
      expect(SummarizationState.values, contains(SummarizationState.completed));
      expect(SummarizationState.values, contains(SummarizationState.error));
    });
  });

  group('BatchSummarizationProgress', () {
    test('should have correct defaults', () {
      const progress = BatchSummarizationProgress();

      expect(progress.state, SummarizationState.idle);
      expect(progress.current, 0);
      expect(progress.total, 0);
      expect(progress.currentMemoTitle, isNull);
      expect(progress.error, isNull);
    });

    test('should calculate progressPercent correctly', () {
      const progress = BatchSummarizationProgress(
        state: SummarizationState.summarizing,
        current: 5,
        total: 10,
      );

      expect(progress.progressPercent, 0.5);
    });

    test('should handle zero total in progressPercent', () {
      const progress = BatchSummarizationProgress();

      expect(progress.progressPercent, 0.0);
    });

    test('isActive should return true for summarizing state', () {
      const progress = BatchSummarizationProgress(
        state: SummarizationState.summarizing,
        current: 3,
        total: 10,
      );

      expect(progress.isActive, isTrue);
    });

    test('isActive should return true for completed state', () {
      const progress = BatchSummarizationProgress(
        state: SummarizationState.completed,
        current: 10,
        total: 10,
      );

      expect(progress.isActive, isTrue);
    });

    test('isActive should return false for idle state', () {
      const progress = BatchSummarizationProgress();

      expect(progress.isActive, isFalse);
    });

    test('isActive should return false for error state', () {
      const progress = BatchSummarizationProgress(
        state: SummarizationState.error,
        error: 'Something went wrong',
      );

      expect(progress.isActive, isFalse);
    });

    test('copyWith should update specified fields', () {
      const original = BatchSummarizationProgress(
        state: SummarizationState.summarizing,
        current: 5,
        total: 10,
        currentMemoTitle: 'Memo 1',
      );

      final updated = original.copyWith(
        current: 6,
        currentMemoTitle: 'Memo 2',
      );

      expect(updated.state, SummarizationState.summarizing);
      expect(updated.current, 6);
      expect(updated.total, 10);
      expect(updated.currentMemoTitle, 'Memo 2');
    });
  });
}
