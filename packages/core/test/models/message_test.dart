import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('Message', () {
    group('fromJson/toJson', () {
      test('should serialize and deserialize user message correctly', () {
        final message = Message(
          role: MessageRole.user,
          content: 'Hello, how are you?',
          timestamp: DateTime(2024, 1, 15, 10, 30),
          model: null,
        );

        final json = message.toJson();
        final restored = Message.fromJson(json);

        expect(restored.role, MessageRole.user);
        expect(restored.content, 'Hello, how are you?');
        expect(restored.timestamp, DateTime(2024, 1, 15, 10, 30));
        expect(restored.model, isNull);
      });

      test('should serialize and deserialize assistant message with model', () {
        final message = Message(
          role: MessageRole.assistant,
          content: 'I am doing well, thank you!',
          timestamp: DateTime(2024, 1, 15, 10, 31),
          model: 'gpt-4',
        );

        final json = message.toJson();
        final restored = Message.fromJson(json);

        expect(restored.role, MessageRole.assistant);
        expect(restored.content, 'I am doing well, thank you!');
        expect(restored.model, 'gpt-4');
      });

      test('should serialize and deserialize system message', () {
        const message = Message(
          role: MessageRole.system,
          content: 'You are a helpful assistant.',
        );

        final json = message.toJson();
        final restored = Message.fromJson(json);

        expect(restored.role, MessageRole.system);
        expect(restored.content, 'You are a helpful assistant.');
        expect(restored.timestamp, isNull);
      });
    });

    group('copyWith', () {
      test('should create a copy with updated content', () {
        const original = Message(
          role: MessageRole.user,
          content: 'Original content',
        );

        final updated = original.copyWith(content: 'Updated content');

        expect(original.content, 'Original content');
        expect(updated.content, 'Updated content');
        expect(updated.role, MessageRole.user);
      });
    });

    group('equality', () {
      test('should be equal when all fields match', () {
        final timestamp = DateTime(2024, 1, 15, 10, 30);
        final m1 = Message(
          role: MessageRole.user,
          content: 'Hello',
          timestamp: timestamp,
        );
        final m2 = Message(
          role: MessageRole.user,
          content: 'Hello',
          timestamp: timestamp,
        );

        expect(m1, equals(m2));
        expect(m1.hashCode, equals(m2.hashCode));
      });

      test('should not be equal when content differs', () {
        const m1 = Message(role: MessageRole.user, content: 'Hello');
        const m2 = Message(role: MessageRole.user, content: 'World');

        expect(m1, isNot(equals(m2)));
      });
    });
  });

  group('MessageRole', () {
    test('should have correct values', () {
      expect(MessageRole.values, hasLength(3));
      expect(MessageRole.values, contains(MessageRole.user));
      expect(MessageRole.values, contains(MessageRole.assistant));
      expect(MessageRole.values, contains(MessageRole.system));
    });
  });
}
