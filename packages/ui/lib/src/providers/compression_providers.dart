import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

/// 圧縮プロンプト生成サービスのプロバイダー
final promptCompressionServiceProvider = Provider<PromptCompressionService>((
  ref,
) {
  return PromptCompressionService();
});

/// 現在選択中の圧縮レベル Notifier
class CompressionLevelNotifier extends Notifier<CompressionLevel> {
  @override
  CompressionLevel build() => CompressionLevel.balanced;

  void set(CompressionLevel level) => state = level;
}

/// 現在選択中の圧縮レベル
final compressionLevelProvider =
    NotifierProvider<CompressionLevelNotifier, CompressionLevel>(
      CompressionLevelNotifier.new,
    );
