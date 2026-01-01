import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import '../../providers/memo_providers.dart';

/// UI層のLogger
final _logger = Logger.ui('FileImport');

/// ファイルインポート画面
class FileImportScreen extends ConsumerStatefulWidget {
  const FileImportScreen({super.key});

  @override
  ConsumerState<FileImportScreen> createState() => _FileImportScreenState();
}

class _FileImportScreenState extends ConsumerState<FileImportScreen> {
  bool _isImporting = false;
  String? _statusMessage;
  List<ImportResult>? _results;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ファイルをインポート'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 説明
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '対応フォーマット',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const _FormatItem(
                      icon: Icons.code,
                      title: 'JSON',
                      description: 'Synapseエクスポート形式、またはChatGPTエクスポート',
                    ),
                    const _FormatItem(
                      icon: Icons.description,
                      title: 'Markdown (.md)',
                      description: '会話形式のMarkdownファイル',
                    ),
                    const _FormatItem(
                      icon: Icons.text_snippet,
                      title: 'テキスト (.txt)',
                      description: 'プレーンテキストの会話ログ',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // インポートボタン
            if (!_isImporting) ...[
              ElevatedButton.icon(
                onPressed: _pickAndImportFiles,
                icon: const Icon(Icons.upload_file),
                label: const Text('ファイルを選択'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickAndImportFolder,
                icon: const Icon(Icons.folder_open),
                label: const Text('フォルダを選択'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ] else ...[
              const Center(
                child: CircularProgressIndicator(),
              ),
            ],

            // ステータス
            if (_statusMessage != null) ...[
              const SizedBox(height: 24),
              Card(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_statusMessage!),
                ),
              ),
            ],

            // 結果
            if (_results != null && _results!.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'インポート結果',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _results!.length,
                  itemBuilder: (context, index) {
                    final result = _results![index];
                    return _ImportResultTile(result: result);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndImportFiles() async {
    _logger.info('Picking files for import');

    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['json', 'md', 'txt'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        _logger.debug('File pick cancelled');
        return;
      }

      await _importFiles(result.files);
    } catch (e) {
      _logger.error('File pick failed', data: {'error': e.toString()});
      setState(() {
        _statusMessage = 'エラー: ${e.toString()}';
      });
    }
  }

  Future<void> _pickAndImportFolder() async {
    _logger.info('Picking folder for import');

    try {
      final path = await FilePicker.platform.getDirectoryPath();

      if (path == null) {
        _logger.debug('Folder pick cancelled');
        return;
      }

      // Note: Web doesn't support folder picking with files
      setState(() {
        _statusMessage = 'Web版ではフォルダ選択は制限されています。個別ファイルを選択してください。';
      });
    } catch (e) {
      _logger.error('Folder pick failed', data: {'error': e.toString()});
      setState(() {
        _statusMessage = 'エラー: ${e.toString()}';
      });
    }
  }

  Future<void> _importFiles(List<PlatformFile> files) async {
    setState(() {
      _isImporting = true;
      _statusMessage = '${files.length}個のファイルをインポート中...';
      _results = null;
    });

    final results = <ImportResult>[];
    final memos = <AIMemo>[];

    for (final file in files) {
      try {
        if (file.bytes == null) {
          results.add(ImportResult(
            fileName: file.name,
            success: false,
            message: 'ファイルデータを読み取れませんでした',
          ));
          continue;
        }

        final content = utf8.decode(file.bytes!);
        final extension = file.extension?.toLowerCase();

        AIMemo? memo;
        if (extension == 'json') {
          memo = _parseJsonFile(file.name, content);
        } else if (extension == 'md') {
          memo = _parseMarkdownFile(file.name, content);
        } else if (extension == 'txt') {
          memo = _parseTextFile(file.name, content);
        }

        if (memo != null) {
          memos.add(memo);
          results.add(ImportResult(
            fileName: file.name,
            success: true,
            message: 'インポート成功: ${memo.title}',
          ));
        } else {
          results.add(ImportResult(
            fileName: file.name,
            success: false,
            message: 'パースに失敗しました',
          ));
        }
      } catch (e) {
        _logger.warning('Failed to import file', data: {
          'fileName': file.name,
          'error': e.toString(),
        });
        results.add(ImportResult(
          fileName: file.name,
          success: false,
          message: 'エラー: ${e.toString()}',
        ));
      }
    }

    // Save imported memos
    if (memos.isNotEmpty) {
      final repo = ref.read(memoRepositoryProvider);
      await repo.saveAll(memos);
      ref.invalidate(memosStreamProvider);
      _logger.info('Imported memos', data: {'count': memos.length});
    }

    setState(() {
      _isImporting = false;
      _statusMessage = '${memos.length}件のメモをインポートしました';
      _results = results;
    });
  }

  AIMemo? _parseJsonFile(String fileName, String content) {
    final json = jsonDecode(content);

    // Synapse format
    if (json is Map<String, dynamic> && json.containsKey('messages')) {
      return AIMemo.fromJson(json);
    }

    // ChatGPT export format
    if (json is Map<String, dynamic> && json.containsKey('mapping')) {
      return _parseChatGPTExport(fileName, json);
    }

    // Array of messages
    if (json is List) {
      final messages = json
          .whereType<Map<String, dynamic>>()
          .map((m) => Message.fromJson(m))
          .toList();

      if (messages.isNotEmpty) {
        return AIMemo(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: fileName.replaceAll('.json', ''),
          source: const AISource(platform: AIPlatform.other, client: AIClient.other),
          messages: messages,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          capturedAt: DateTime.now(),
        );
      }
    }

    return null;
  }

  AIMemo? _parseChatGPTExport(String fileName, Map<String, dynamic> json) {
    try {
      final title = json['title'] as String? ?? fileName;
      final mapping = json['mapping'] as Map<String, dynamic>;

      final messages = <Message>[];
      for (final node in mapping.values) {
        if (node is! Map<String, dynamic>) continue;
        final message = node['message'] as Map<String, dynamic>?;
        if (message == null) continue;

        final author = message['author'] as Map<String, dynamic>?;
        final role = author?['role'] as String?;
        final content = message['content'] as Map<String, dynamic>?;
        final parts = content?['parts'] as List?;
        final text = parts?.whereType<String>().join('\n');

        if (role != null && text != null && text.isNotEmpty) {
          messages.add(Message(
            role: role == 'user' ? MessageRole.user : MessageRole.assistant,
            content: text,
            timestamp: DateTime.now(),
          ));
        }
      }

      if (messages.isEmpty) return null;

      return AIMemo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        source: const AISource(platform: AIPlatform.chatgptWeb, client: AIClient.browser),
        messages: messages,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        capturedAt: DateTime.now(),
      );
    } catch (e) {
      _logger.warning('Failed to parse ChatGPT export', data: {'error': e.toString()});
      return null;
    }
  }

  AIMemo? _parseMarkdownFile(String fileName, String content) {
    final messages = <Message>[];
    final lines = content.split('\n');

    MessageRole? currentRole;
    final buffer = StringBuffer();

    for (final line in lines) {
      if (line.startsWith('## User') || line.startsWith('### User') || line.startsWith('**User**')) {
        if (currentRole != null && buffer.isNotEmpty) {
          messages.add(Message(
            role: currentRole,
            content: buffer.toString().trim(),
            timestamp: DateTime.now(),
          ));
          buffer.clear();
        }
        currentRole = MessageRole.user;
      } else if (line.startsWith('## Assistant') ||
          line.startsWith('### Assistant') ||
          line.startsWith('**Assistant**') ||
          line.startsWith('## AI') ||
          line.startsWith('### AI')) {
        if (currentRole != null && buffer.isNotEmpty) {
          messages.add(Message(
            role: currentRole,
            content: buffer.toString().trim(),
            timestamp: DateTime.now(),
          ));
          buffer.clear();
        }
        currentRole = MessageRole.assistant;
      } else if (currentRole != null) {
        buffer.writeln(line);
      }
    }

    // Add last message
    if (currentRole != null && buffer.isNotEmpty) {
      messages.add(Message(
        role: currentRole,
        content: buffer.toString().trim(),
        timestamp: DateTime.now(),
      ));
    }

    if (messages.isEmpty) {
      // Treat whole file as single assistant message
      messages.add(Message(
        role: MessageRole.assistant,
        content: content,
        timestamp: DateTime.now(),
      ));
    }

    final title = fileName.replaceAll('.md', '');
    return AIMemo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      source: const AISource(platform: AIPlatform.other, client: AIClient.other),
      messages: messages,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      capturedAt: DateTime.now(),
    );
  }

  AIMemo? _parseTextFile(String fileName, String content) {
    // Simple parsing: treat as single message
    final title = fileName.replaceAll('.txt', '');
    return AIMemo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      source: const AISource(platform: AIPlatform.other, client: AIClient.other),
      messages: [
        Message(
          role: MessageRole.assistant,
          content: content,
          timestamp: DateTime.now(),
        ),
      ],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      capturedAt: DateTime.now(),
    );
  }
}

class ImportResult {
  final String fileName;
  final bool success;
  final String message;

  ImportResult({
    required this.fileName,
    required this.success,
    required this.message,
  });
}

class _FormatItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FormatItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).hintColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImportResultTile extends StatelessWidget {
  final ImportResult result;

  const _ImportResultTile({required this.result});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        result.success ? Icons.check_circle : Icons.error,
        color: result.success ? Colors.green : Colors.red,
      ),
      title: Text(result.fileName),
      subtitle: Text(result.message),
    );
  }
}
