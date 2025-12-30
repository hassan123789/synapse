import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_source.freezed.dart';
part 'ai_source.g.dart';

/// Supported AI platforms
enum AIPlatform {
  copilot,
  claudeDesktop,
  chatgptWeb,
  claudeWeb,
  gemini,
  other,
}

/// Supported AI clients
enum AIClient {
  vscode,
  desktop,
  browser,
  api,
  other,
}

/// Source information for an AI memo
@freezed
abstract class AISource with _$AISource {
  const factory AISource({
    required AIPlatform platform,
    required AIClient client,
    String? sessionId,
    String? model,
    String? workspacePath,
  }) = _AISource;

  factory AISource.fromJson(Map<String, dynamic> json) =>
      _$AISourceFromJson(json);
}
