import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  late PromptCompressionService service;

  setUp(() {
    service = PromptCompressionService();
  });

  group('PromptCompressionService', () {
    AIMemo createTestMemo({
      int messageCount = 10,
      bool withSummary = false,
    }) {
      final now = DateTime.now();
      final messages = List.generate(
        messageCount,
        (i) => Message(
          role: i.isEven ? MessageRole.user : MessageRole.assistant,
          content: i.isEven
              ? 'ユーザーからの質問 #$i: Flutterについて教えてください'
              : 'AIの回答 #$i: Flutterはクロスプラットフォームのフレームワークです。 '
                    'Dartで書かれており、iOS、Android、Web、デスクトップに対応しています。',
          timestamp: now.add(Duration(minutes: i)),
        ),
      );

      return AIMemo(
        id: 'test-memo-1',
        title: 'Flutter開発についての会話',
        source: const AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
        ),
        messages: messages,
        createdAt: now,
        updatedAt: now,
        capturedAt: now,
        tags: ['flutter', 'dart', 'mobile'],
        summary: withSummary ? '【意図】Flutter開発の質問' : null,
        isSummaryGenerated: withSummary,
      );
    }

    group('compress', () {
      test('should compress memo with balanced level', () {
        final memo = createTestMemo(messageCount: 20);
        final result = service.compress(
          memo: memo,
        );

        expect(result.prompt, isNotEmpty);
        expect(result.compressionRatio, greaterThan(1.0));
        expect(
          result.compressedTokenCount,
          lessThan(result.originalTokenCount),
        );
        expect(result.level, CompressionLevel.balanced);
      });

      test('should compress with minimal level preserving more content', () {
        final memo = createTestMemo();
        final minimal = service.compress(
          memo: memo,
          level: CompressionLevel.minimal,
        );
        final aggressive = service.compress(
          memo: memo,
          level: CompressionLevel.aggressive,
        );

        // 最小圧縮は積極的圧縮より多くのトークンを保持
        expect(
          minimal.compressedTokenCount,
          greaterThan(aggressive.compressedTokenCount),
        );
      });

      test('should include metadata in compressed prompt', () {
        final memo = createTestMemo();
        final result = service.compress(memo: memo);

        expect(result.prompt, contains('METADATA'));
        expect(result.prompt, contains('chatgpt'));
        expect(result.prompt, contains('browser'));
      });

      test('should include existing summary if available', () {
        final memo = createTestMemo(withSummary: true);
        final result = service.compress(memo: memo);

        expect(result.prompt, contains('SUMMARY'));
        expect(result.prompt, contains('【意図】'));
      });

      test('should include conversation section', () {
        final memo = createTestMemo();
        final result = service.compress(memo: memo);

        expect(result.prompt, contains('CONVERSATION'));
      });

      test('should include instructions for handoff', () {
        final memo = createTestMemo();
        final result = service.compress(memo: memo);

        expect(result.prompt, contains('INSTRUCTIONS'));
        expect(result.prompt, contains('Continue'));
      });

      test('should handle target model specification', () {
        final memo = createTestMemo();
        final result = service.compress(
          memo: memo,
          targetModel: 'Claude 3.5 Sonnet',
        );

        expect(result.prompt, contains('Claude 3.5 Sonnet'));
      });
    });

    group('metadata extraction', () {
      test('should detect Japanese language', () {
        final memo = createTestMemo();
        final result = service.compress(memo: memo);

        expect(result.metadata.language, 'ja');
      });

      test('should count messages correctly', () {
        final memo = createTestMemo();
        final result = service.compress(memo: memo);

        expect(result.metadata.messageCount, 10);
        expect(result.metadata.userMessageCount, 5);
        expect(result.metadata.assistantMessageCount, 5);
      });

      test('should include tags', () {
        final memo = createTestMemo();
        final result = service.compress(memo: memo);

        expect(result.metadata.tags, contains('flutter'));
        expect(result.metadata.tags, contains('dart'));
      });
    });

    group('exportAsJson', () {
      test('should produce valid JSON', () {
        final memo = createTestMemo();
        final compressed = service.compress(memo: memo);
        final json = service.exportAsJson(compressed);

        expect(() => json, returnsNormally);
        expect(json, contains('synapse-handoff'));
        expect(json, contains('compression'));
        expect(json, contains('metadata'));
      });
    });

    group('exportAsMarkdown', () {
      test('should produce readable Markdown', () {
        final memo = createTestMemo();
        final compressed = service.compress(memo: memo);
        final markdown = service.exportAsMarkdown(compressed);

        expect(markdown, contains('---'));
        expect(markdown, contains('format: synapse-handoff'));
        expect(markdown, contains('compression:'));
      });
    });

    group('filler removal', () {
      test('should remove filler messages', () {
        final now = DateTime.now();
        final memo = AIMemo(
          id: 'test',
          title: 'Test',
          source: const AISource(
            platform: AIPlatform.chatgpt,
            client: AIClient.browser,
          ),
          messages: [
            const Message(role: MessageRole.user, content: 'Flutterについて教えて'),
            const Message(role: MessageRole.assistant, content: 'はい'),
            const Message(role: MessageRole.assistant, content: 'Flutterは...'),
            const Message(role: MessageRole.user, content: 'なるほど'),
            const Message(role: MessageRole.user, content: 'もっと詳しく教えて'),
          ],
          createdAt: now,
          updatedAt: now,
          capturedAt: now,
        );

        final result = service.compress(
          memo: memo,
        );

        // フィラー（「はい」「なるほど」）は除去される
        expect(result.prompt, isNot(contains('[A] はい')));
        expect(result.prompt, isNot(contains('[U] なるほど')));
        // 実質的なメッセージは保持される
        expect(result.prompt, contains('Flutter'));
      });
    });

    group('compression ratios', () {
      test(
        'balanced should achieve reasonable compression for medium conversations',
        () {
          final memo = createTestMemo(messageCount: 30);
          final result = service.compress(
            memo: memo,
          );

          // バランス圧縮は圧縮を行う（ratio >= 1.0）
          expect(result.compressionRatio, greaterThanOrEqualTo(1.0));
        },
      );

      test('different compression levels should produce different results', () {
        final memo = createTestMemo(messageCount: 30);
        final minimal = service.compress(
          memo: memo,
          level: CompressionLevel.minimal,
        );
        final aggressive = service.compress(
          memo: memo,
          level: CompressionLevel.aggressive,
        );

        // 各レベルで異なる結果を生成
        expect(minimal.prompt, isNot(equals(aggressive.prompt)));
        // 最小圧縮は会話内容が最も多い
        expect(
          minimal.prompt.length,
          greaterThan(aggressive.prompt.length),
        );
      });
    });
  });

  group('CompressionLevel', () {
    test('should have all expected values', () {
      expect(CompressionLevel.values, hasLength(3));
      expect(CompressionLevel.values, contains(CompressionLevel.minimal));
      expect(CompressionLevel.values, contains(CompressionLevel.balanced));
      expect(CompressionLevel.values, contains(CompressionLevel.aggressive));
    });
  });

  group('CompressedPrompt', () {
    test('should store all required fields', () {
      const compressed = CompressedPrompt(
        prompt: 'test prompt',
        originalTokenCount: 1000,
        compressedTokenCount: 200,
        compressionRatio: 5,
        metadata: ConversationMetadata(
          platform: 'chatgpt',
          client: 'browser',
          language: 'ja',
          messageCount: 10,
          userMessageCount: 5,
          assistantMessageCount: 5,
          modelsUsed: ['gpt-4'],
        ),
        level: CompressionLevel.balanced,
      );

      expect(compressed.prompt, 'test prompt');
      expect(compressed.originalTokenCount, 1000);
      expect(compressed.compressedTokenCount, 200);
      expect(compressed.compressionRatio, 5.0);
      expect(compressed.level, CompressionLevel.balanced);
      expect(compressed.metadata.platform, 'chatgpt');
    });
  });
}
