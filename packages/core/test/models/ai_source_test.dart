import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('AISource', () {
    group('fromJson/toJson', () {
      test('should serialize and deserialize with all fields', () {
        const source = AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
          sessionId: 'session-123',
          model: 'gpt-4',
          workspacePath: '/path/to/workspace',
        );

        final json = source.toJson();
        final restored = AISource.fromJson(json);

        expect(restored.platform, AIPlatform.copilot);
        expect(restored.client, AIClient.vscode);
        expect(restored.sessionId, 'session-123');
        expect(restored.model, 'gpt-4');
        expect(restored.workspacePath, '/path/to/workspace');
      });

      test('should serialize and deserialize with minimal fields', () {
        const source = AISource(
          platform: AIPlatform.claudeDesktop,
          client: AIClient.desktop,
        );

        final json = source.toJson();
        final restored = AISource.fromJson(json);

        expect(restored.platform, AIPlatform.claudeDesktop);
        expect(restored.client, AIClient.desktop);
        expect(restored.sessionId, isNull);
        expect(restored.model, isNull);
        expect(restored.workspacePath, isNull);
      });

      test('should handle all platform types', () {
        for (final platform in AIPlatform.values) {
          final source = AISource(platform: platform, client: AIClient.browser);

          final json = source.toJson();
          final restored = AISource.fromJson(json);

          expect(restored.platform, platform);
        }
      });

      test('should handle all client types', () {
        for (final client in AIClient.values) {
          final source = AISource(platform: AIPlatform.other, client: client);

          final json = source.toJson();
          final restored = AISource.fromJson(json);

          expect(restored.client, client);
        }
      });
    });

    group('copyWith', () {
      test('should create a copy with updated platform', () {
        const original = AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
          model: 'gpt-4',
        );

        final updated = original.copyWith(platform: AIPlatform.claudeDesktop);

        expect(original.platform, AIPlatform.copilot);
        expect(updated.platform, AIPlatform.claudeDesktop);
        expect(updated.client, AIClient.vscode);
        expect(updated.model, 'gpt-4');
      });
    });

    group('equality', () {
      test('should be equal when all fields match', () {
        const s1 = AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
          sessionId: 'abc',
          model: 'gpt-4',
        );
        const s2 = AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
          sessionId: 'abc',
          model: 'gpt-4',
        );

        expect(s1, equals(s2));
        expect(s1.hashCode, equals(s2.hashCode));
      });

      test('should not be equal when platform differs', () {
        const s1 = AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
        );
        const s2 = AISource(
          platform: AIPlatform.claudeDesktop,
          client: AIClient.vscode,
        );

        expect(s1, isNot(equals(s2)));
      });
    });
  });

  group('AIPlatform', () {
    test('should have expected values', () {
      expect(AIPlatform.values, contains(AIPlatform.copilot));
      expect(AIPlatform.values, contains(AIPlatform.claudeDesktop));
      expect(AIPlatform.values, contains(AIPlatform.chatgptWeb));
      expect(AIPlatform.values, contains(AIPlatform.claudeWeb));
      expect(AIPlatform.values, contains(AIPlatform.gemini));
      expect(AIPlatform.values, contains(AIPlatform.other));
    });
  });

  group('AIClient', () {
    test('should have expected values', () {
      expect(AIClient.values, contains(AIClient.vscode));
      expect(AIClient.values, contains(AIClient.desktop));
      expect(AIClient.values, contains(AIClient.browser));
      expect(AIClient.values, contains(AIClient.api));
      expect(AIClient.values, contains(AIClient.other));
    });
  });
}
