import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';
part 'message.g.dart';

/// Role of a message in a conversation
enum MessageRole {
  user,
  assistant,
  system,
}

/// A single message in an AI conversation
@freezed
abstract class Message with _$Message {
  const factory Message({
    required MessageRole role,
    required String content,
    DateTime? timestamp,
    String? model,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
}
