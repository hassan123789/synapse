import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('AIProvider enum', () {
    test('should have all expected values', () {
      expect(AIProvider.values, hasLength(4));
      expect(AIProvider.values, contains(AIProvider.gemini));
      expect(AIProvider.values, contains(AIProvider.openai));
      expect(AIProvider.values, contains(AIProvider.claude));
      expect(AIProvider.values, contains(AIProvider.ollama));
    });
  });

  group('AIProviderConfig', () {
    test('should return default model for gemini', () {
      const config = AIProviderConfig(
        provider: AIProvider.gemini,
        apiKey: 'test-key',
      );

      expect(config.effectiveModel, 'gemini-3-flash-preview');
    });

    test('should return default model for openai', () {
      const config = AIProviderConfig(
        provider: AIProvider.openai,
        apiKey: 'test-key',
      );

      expect(config.effectiveModel, 'gpt-4o-mini');
    });

    test('should return default model for claude', () {
      const config = AIProviderConfig(
        provider: AIProvider.claude,
        apiKey: 'test-key',
      );

      expect(config.effectiveModel, 'claude-3-5-haiku-latest');
    });

    test('should return default model for ollama', () {
      const config = AIProviderConfig(
        provider: AIProvider.ollama,
        apiKey: '',
      );

      expect(config.effectiveModel, 'llama3.2');
    });

    test('should return custom model when provided', () {
      const config = AIProviderConfig(
        provider: AIProvider.gemini,
        apiKey: 'test-key',
        model: 'gemini-2.0-flash-exp',
      );

      expect(config.effectiveModel, 'gemini-2.0-flash-exp');
    });

    test('should return default base URL for gemini', () {
      const config = AIProviderConfig(
        provider: AIProvider.gemini,
        apiKey: 'test-key',
      );

      expect(
        config.effectiveBaseUrl,
        'https://generativelanguage.googleapis.com/v1beta/models',
      );
    });

    test('should return default base URL for openai', () {
      const config = AIProviderConfig(
        provider: AIProvider.openai,
        apiKey: 'test-key',
      );

      expect(config.effectiveBaseUrl, 'https://api.openai.com/v1');
    });

    test('should return custom base URL when provided', () {
      const config = AIProviderConfig(
        provider: AIProvider.openai,
        apiKey: 'test-key',
        baseUrl: 'https://custom.openai.azure.com/v1',
      );

      expect(config.effectiveBaseUrl, 'https://custom.openai.azure.com/v1');
    });
  });
}
