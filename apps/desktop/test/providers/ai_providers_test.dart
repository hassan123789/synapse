import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_desktop/providers/ai_providers.dart';

void main() {
  group('AIConfigState', () {
    test('デフォルト値が正しい', () {
      const state = AIConfigState();

      expect(state.provider, AIProvider.gemini);
      expect(state.apiKey, isNull);
      expect(state.model, isNull);
      expect(state.autoSummarize, isTrue);
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
    });

    test('hasApiKey が正しく動作', () {
      const stateWithoutKey = AIConfigState();
      expect(stateWithoutKey.hasApiKey, isFalse);

      const stateWithEmptyKey = AIConfigState(apiKey: '');
      expect(stateWithEmptyKey.hasApiKey, isFalse);

      const stateWithKey = AIConfigState(apiKey: 'test-api-key');
      expect(stateWithKey.hasApiKey, isTrue);
    });

    test('copyWith が正しく動作', () {
      const original = AIConfigState(
        provider: AIProvider.gemini,
        apiKey: 'original-key',
        autoSummarize: true,
      );

      final copied = original.copyWith(apiKey: 'new-key', autoSummarize: false);

      expect(copied.provider, AIProvider.gemini); // 変更なし
      expect(copied.apiKey, 'new-key'); // 変更
      expect(copied.autoSummarize, isFalse); // 変更
    });

    test('copyWith で error を null に設定可能', () {
      const stateWithError = AIConfigState(error: 'some error');
      expect(stateWithError.error, 'some error');

      // error を渡さなければ null にリセットされる (現在の実装の挙動)
      final copied1 = stateWithError.copyWith(isLoading: true);
      expect(copied1.error, isNull);

      // error を明示的に渡すと設定される
      final copied2 = stateWithError.copyWith(error: 'new error');
      expect(copied2.error, 'new error');
    });

    test('全フィールドを指定してインスタンス作成', () {
      const state = AIConfigState(
        provider: AIProvider.gemini,
        apiKey: 'test-key',
        model: 'gemini-3-flash-preview',
        autoSummarize: false,
        isLoading: true,
        error: 'test error',
      );

      expect(state.provider, AIProvider.gemini);
      expect(state.apiKey, 'test-key');
      expect(state.model, 'gemini-3-flash-preview');
      expect(state.autoSummarize, isFalse);
      expect(state.isLoading, isTrue);
      expect(state.error, 'test error');
    });
  });

  group('AI Config Provider', () {
    test('aiConfigProvider の初期状態は isLoading: true', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(aiConfigProvider);

      // 初期ビルド時に _loadConfig を呼ぶため isLoading: true
      expect(state.isLoading, isTrue);
    });
  });

  group('Summarization Service Provider', () {
    test('summarizationServiceProvider は API キーなしで null', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(summarizationServiceProvider);

      expect(service, isNull);
    });
  });

  group('BatchSummarizationProgress', () {
    test('デフォルト値が正しい', () {
      const progress = BatchSummarizationProgress();

      expect(progress.state, SummarizationState.idle);
      expect(progress.current, 0);
      expect(progress.total, 0);
      expect(progress.currentMemoTitle, isNull);
    });

    test('batchSummarizationProgressProvider の初期状態', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final progress = container.read(batchSummarizationProgressProvider);

      expect(progress.state, SummarizationState.idle);
      expect(progress.current, 0);
      expect(progress.total, 0);
    });

    test('BatchSummarizationProgressNotifier.update が値を更新', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(batchSummarizationProgressProvider.notifier)
          .update(
            const BatchSummarizationProgress(
              state: SummarizationState.summarizing,
              current: 5,
              total: 10,
              currentMemoTitle: 'テストメモ',
            ),
          );

      final progress = container.read(batchSummarizationProgressProvider);

      expect(progress.state, SummarizationState.summarizing);
      expect(progress.current, 5);
      expect(progress.total, 10);
      expect(progress.currentMemoTitle, 'テストメモ');
    });

    test('BatchSummarizationProgressNotifier.reset が初期状態に戻す', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // まず値を設定
      container
          .read(batchSummarizationProgressProvider.notifier)
          .update(
            const BatchSummarizationProgress(
              state: SummarizationState.completed,
              current: 10,
              total: 10,
            ),
          );

      // リセット
      container.read(batchSummarizationProgressProvider.notifier).reset();

      final progress = container.read(batchSummarizationProgressProvider);

      expect(progress.state, SummarizationState.idle);
      expect(progress.current, 0);
      expect(progress.total, 0);
    });
  });
}
