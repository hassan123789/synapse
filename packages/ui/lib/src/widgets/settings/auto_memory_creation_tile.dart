import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:synapse_ui/src/providers/ai_providers.dart';

/// 自動メモリ作成設定タイル
///
/// インポート時に自動でMemory（事実・エンティティ）を抽出するかどうかの設定
/// Desktop と Web で共通利用可能
class AutoMemoryCreationTile extends ConsumerWidget {
  const AutoMemoryCreationTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final aiConfig = ref.watch(aiConfigProvider);
    final isEnabled = aiConfig.autoMemoryCreation;
    final hasApiKey = aiConfig.hasApiKey;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 説明セクション
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.purple.withValues(alpha: 0.2),
                            Colors.blue.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.psychology,
                        size: 20,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '自動メモリー作成',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'ChatGPT Memory のように知識を蓄積',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '会話履歴から事実・好み・スキルなどを自動抽出し、'
                  'パーソナライズされた知識ベースを構築します。\n\n'
                  '• 好み・興味: 「Flutterが好き」「コーヒー派」\n'
                  '• 個人情報: 「東京在住」「エンジニア歴5年」\n'
                  '• スキル: 「TypeScript経験あり」「React詳しい」\n'
                  '• 目標: 「英語を習得したい」「起業したい」',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // 設定トグル
          SwitchListTile(
            secondary: Icon(
              Icons.auto_awesome,
              color: isEnabled ? Colors.purple : null,
            ),
            title: const Text('インポート時に自動抽出'),
            subtitle: Text(
              hasApiKey ? '新しいメモをインポートした時に自動でメモリーを作成' : 'APIキーを設定すると利用できます',
              style: TextStyle(
                color: hasApiKey ? null : theme.hintColor,
              ),
            ),
            value: isEnabled,
            onChanged: hasApiKey
                ? (value) {
                    ref
                        .read(aiConfigProvider.notifier)
                        .setAutoMemoryCreation(enabled: value);
                  }
                : null,
          ),

          // 注意事項
          if (isEnabled) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: theme.hintColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'メモリー抽出にはAI APIを使用します。大量のメモを処理する場合はAPIコストにご注意ください。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 自動メモリ作成設定セクション（ヘッダー付き）
///
/// 設定画面で使用するためのラッパーウィジェット
class AutoMemoryCreationSection extends StatelessWidget {
  const AutoMemoryCreationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // セクションヘッダー
        Row(
          children: [
            Icon(
              Icons.psychology,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'AI メモリー',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const AutoMemoryCreationTile(),
      ],
    );
  }
}
