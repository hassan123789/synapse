import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import '../../providers/memo_providers.dart';

/// UI層のLogger
final _logger = Logger.ui('FileImport');

/// Import format detection result
enum ImportFormat {
  synapseExport,
  claudeExport,
  chatgptExport,
  markdown,
  plainText,
  unknown;

  String get displayName {
    return switch (this) {
      ImportFormat.synapseExport => t.import.formatSynapse,
      ImportFormat.claudeExport => t.import.formatClaude,
      ImportFormat.chatgptExport => t.import.formatChatGPT,
      ImportFormat.markdown => t.import.formatMarkdown,
      ImportFormat.plainText => t.import.formatText,
      ImportFormat.unknown => t.import.formatUnknown,
    };
  }
}

/// File import result for UI display
class FileImportResult {
  final String fileName;
  final bool success;
  final String message;
  final ImportFormat format;
  final int memoCount;

  FileImportResult({
    required this.fileName,
    required this.success,
    required this.message,
    this.format = ImportFormat.unknown,
    this.memoCount = 0,
  });
}

/// ファイルインポート画面 - Desktop版と同等の機能を提供
class FileImportScreen extends ConsumerStatefulWidget {
  const FileImportScreen({super.key});

  @override
  ConsumerState<FileImportScreen> createState() => _FileImportScreenState();
}

class _FileImportScreenState extends ConsumerState<FileImportScreen> {
  bool _isImporting = false;
  String? _statusMessage;
  List<FileImportResult>? _results;
  ImportProgress _progress = ImportProgress.initial;

  // Core parsers
  final ClaudeParser _claudeParser = ClaudeParser();
  final ChatGPTParser _chatgptParser = ChatGPTParser();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.import.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 説明カード
            _buildInfoCard(theme),

            const SizedBox(height: 24),

            // Claude Desktop セクション
            _buildClaudeSection(theme),

            const SizedBox(height: 16),

            // ChatGPT セクション
            _buildChatGPTSection(theme),

            const SizedBox(height: 16),

            // 汎用インポートセクション
            _buildGenericSection(theme),

            // インポート中の進捗表示
            if (_isImporting) ...[
              const SizedBox(height: 24),
              _buildProgressCard(theme),
            ],

            // ステータスメッセージ
            if (_statusMessage != null && !_isImporting) ...[
              const SizedBox(height: 24),
              _buildStatusCard(theme),
            ],

            // 結果表示
            if (_results != null && _results!.isNotEmpty && !_isImporting) ...[
              const SizedBox(height: 24),
              _buildResultsSection(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  t.import.supportedFormats,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _FormatItem(
              icon: Icons.chat_bubble_outline,
              title: 'Claude ${t.settings.import.title}',
              description: 'claude.ai → Settings → Privacy → Export data',
            ),
            _FormatItem(
              icon: Icons.smart_toy,
              title: 'ChatGPT ${t.settings.import.title}',
              description:
                  'chatgpt.com → Settings → Data controls → Export data',
            ),
            _FormatItem(
              icon: Icons.sync,
              title: t.import.synapseFormat,
              description: t.import.synapseFormatDesc,
            ),
            _FormatItem(
              icon: Icons.description,
              title: t.import.markdownText,
              description: t.import.markdownTextDesc,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClaudeSection(ThemeData theme) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t.import.importFromClaude,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${t.import.claudeBrowserInstructions}\n${t.import.claudeDesktopInstructions}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.file_upload),
            title: Text(t.import.selectConversationsJson),
            subtitle: Text(t.import.claudeExportFile),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickAndImportClaude(),
          ),
        ],
      ),
    );
  }

  Widget _buildChatGPTSection(ThemeData theme) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.smart_toy,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t.import.importFromChatGPT,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${t.import.chatgptInstructions1}\n${t.import.chatgptInstructions2}\n${t.import.chatgptInstructions3}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.file_upload),
            title: Text(t.import.selectConversationsJson),
            subtitle: Text(t.import.chatgptExportFile),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickAndImportChatGPT(),
          ),
        ],
      ),
    );
  }

  Widget _buildGenericSection(ThemeData theme) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: Text(t.import.otherFiles),
            subtitle: Text(t.import.jsonMarkdownText),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickAndImportGeneric(),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(ThemeData theme) {
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              _progress.statusMessage ?? t.import.importing,
              style: theme.textTheme.bodyMedium,
            ),
            if (_progress.totalConversations > 0) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: _progress.progressPercent),
              const SizedBox(height: 4),
              Text(
                '${_progress.processedConversations} / ${_progress.totalConversations}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(ThemeData theme) {
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(_statusMessage!),
      ),
    );
  }

  Widget _buildResultsSection(ThemeData theme) {
    final successCount = _results!.where((r) => r.success).length;
    final totalMemos = _results!.fold(0, (sum, r) => sum + r.memoCount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(t.import.importResults, style: theme.textTheme.titleMedium),
            const Spacer(),
            Chip(
              label: Text(t.import.memosCount(count: totalMemos)),
              backgroundColor: Colors.green.withValues(alpha: 0.1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...(_results!.map((result) => _ImportResultTile(result: result))),
        if (successCount < _results!.length)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              t.import.filesWithErrors(count: _results!.length - successCount),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }

  // ===== Import Methods =====

  Future<void> _pickAndImportClaude() async {
    _logger.info('Picking Claude export file');

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
        dialogTitle: 'Claude のエクスポートファイルを選択',
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.bytes == null) {
        _showError(t.import.couldNotReadFile);
        return;
      }

      await _importClaudeContent(file.name, utf8.decode(file.bytes!));
    } catch (e) {
      _logger.error('Claude import failed', data: {'error': e.toString()});
      _showError('${t.import.importFailed}: $e');
    }
  }

  Future<void> _pickAndImportChatGPT() async {
    _logger.info('Picking ChatGPT export file');

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
        dialogTitle: 'ChatGPT のエクスポートファイルを選択',
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.bytes == null) {
        _showError(t.import.couldNotReadFile);
        return;
      }

      await _importChatGPTContent(file.name, utf8.decode(file.bytes!));
    } catch (e) {
      _logger.error('ChatGPT import failed', data: {'error': e.toString()});
      _showError('${t.import.importFailed}: $e');
    }
  }

  Future<void> _pickAndImportGeneric() async {
    _logger.info('Picking generic files');

    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['json', 'md', 'txt'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      await _importGenericFiles(result.files);
    } catch (e) {
      _logger.error('Generic import failed', data: {'error': e.toString()});
      _showError('${t.import.importFailed}: $e');
    }
  }

  Future<void> _importClaudeContent(String fileName, String content) async {
    setState(() {
      _isImporting = true;
      _progress = ImportProgress(
        state: ImportState.parsing,
        statusMessage: t.import.parsingClaude,
      );
      _results = null;
    });

    try {
      final parseResult = _claudeParser.parse(content);

      if (!parseResult.success) {
        setState(() {
          _isImporting = false;
          _results = [
            FileImportResult(
              fileName: fileName,
              success: false,
              message: parseResult.error ?? t.import.parseFailed,
              format: ImportFormat.claudeExport,
            ),
          ];
        });
        return;
      }

      // Save to database
      setState(() {
        _progress = ImportProgress(
          state: ImportState.importing,
          statusMessage: t.import.savingMemos(count: parseResult.memos.length),
          totalConversations: parseResult.memos.length,
        );
      });

      final repo = ref.read(memoRepositoryProvider);
      await repo.saveAll(parseResult.memos);
      ref.invalidate(memosStreamProvider);

      _logger.info(
        'Claude import completed',
        data: {
          'total': parseResult.memos.length,
          'new': parseResult.newMemos.length,
        },
      );

      setState(() {
        _isImporting = false;
        _statusMessage = t.import.memosImported(
          count: parseResult.memos.length,
        );
        _results = [
          FileImportResult(
            fileName: fileName,
            success: true,
            message: t.import.memosImported(count: parseResult.memos.length),
            format: ImportFormat.claudeExport,
            memoCount: parseResult.memos.length,
          ),
        ];
      });
    } catch (e) {
      _logger.error('Claude import error', error: e);
      setState(() {
        _isImporting = false;
        _results = [
          FileImportResult(
            fileName: fileName,
            success: false,
            message: '${t.import.error}: $e',
            format: ImportFormat.claudeExport,
          ),
        ];
      });
    }
  }

  Future<void> _importChatGPTContent(String fileName, String content) async {
    setState(() {
      _isImporting = true;
      _progress = ImportProgress(
        state: ImportState.parsing,
        statusMessage: t.import.parsingChatGPT,
      );
      _results = null;
    });

    try {
      final parseResult = _chatgptParser.parse(content);

      if (!parseResult.success) {
        setState(() {
          _isImporting = false;
          _results = [
            FileImportResult(
              fileName: fileName,
              success: false,
              message: parseResult.error ?? t.import.parseFailed,
              format: ImportFormat.chatgptExport,
            ),
          ];
        });
        return;
      }

      // Save to database
      setState(() {
        _progress = ImportProgress(
          state: ImportState.importing,
          statusMessage: t.import.savingMemos(count: parseResult.memos.length),
          totalConversations: parseResult.memos.length,
        );
      });

      final repo = ref.read(memoRepositoryProvider);
      await repo.saveAll(parseResult.memos);
      ref.invalidate(memosStreamProvider);

      _logger.info(
        'ChatGPT import completed',
        data: {
          'total': parseResult.memos.length,
          'new': parseResult.newMemos.length,
        },
      );

      setState(() {
        _isImporting = false;
        _statusMessage = t.import.memosImported(
          count: parseResult.memos.length,
        );
        _results = [
          FileImportResult(
            fileName: fileName,
            success: true,
            message: t.import.memosImported(count: parseResult.memos.length),
            format: ImportFormat.chatgptExport,
            memoCount: parseResult.memos.length,
          ),
        ];
      });
    } catch (e) {
      _logger.error('ChatGPT import error', error: e);
      setState(() {
        _isImporting = false;
        _results = [
          FileImportResult(
            fileName: fileName,
            success: false,
            message: '${t.import.error}: $e',
            format: ImportFormat.chatgptExport,
          ),
        ];
      });
    }
  }

  Future<void> _importGenericFiles(List<PlatformFile> files) async {
    setState(() {
      _isImporting = true;
      _progress = ImportProgress(
        state: ImportState.parsing,
        statusMessage: t.import.processingFiles(count: files.length),
        totalConversations: files.length,
      );
      _results = null;
    });

    final results = <FileImportResult>[];
    final memos = <AIMemo>[];

    for (var i = 0; i < files.length; i++) {
      final file = files[i];

      setState(() {
        _progress = _progress.copyWith(
          processedConversations: i,
          currentFile: file.name,
        );
      });

      try {
        if (file.bytes == null) {
          results.add(
            FileImportResult(
              fileName: file.name,
              success: false,
              message: t.import.couldNotReadFile,
            ),
          );
          continue;
        }

        final content = utf8.decode(file.bytes!);
        final extension = file.extension?.toLowerCase();
        final (parsedMemos, format) = _parseGenericFile(
          file.name,
          content,
          extension,
        );

        if (parsedMemos.isNotEmpty) {
          memos.addAll(parsedMemos);
          results.add(
            FileImportResult(
              fileName: file.name,
              success: true,
              message: t.import.memosImported(count: parsedMemos.length),
              format: format,
              memoCount: parsedMemos.length,
            ),
          );
        } else {
          results.add(
            FileImportResult(
              fileName: file.name,
              success: false,
              message: t.import.parseFailed,
              format: format,
            ),
          );
        }
      } catch (e) {
        _logger.warning(
          'Failed to import file',
          data: {'fileName': file.name, 'error': e.toString()},
        );
        results.add(
          FileImportResult(
            fileName: file.name,
            success: false,
            message: '${t.import.error}: $e',
          ),
        );
      }
    }

    // Save all memos
    if (memos.isNotEmpty) {
      setState(() {
        _progress = ImportProgress(
          state: ImportState.importing,
          statusMessage: t.import.savingMemos(count: memos.length),
        );
      });

      final repo = ref.read(memoRepositoryProvider);
      await repo.saveAll(memos);
      ref.invalidate(memosStreamProvider);
    }

    setState(() {
      _isImporting = false;
      _statusMessage = t.import.memosImported(count: memos.length);
      _results = results;
    });
  }

  (List<AIMemo>, ImportFormat) _parseGenericFile(
    String fileName,
    String content,
    String? extension,
  ) {
    if (extension == 'json') {
      return _parseJsonContent(fileName, content);
    } else if (extension == 'md') {
      final memo = _parseMarkdownFile(fileName, content);
      return (memo != null ? [memo] : [], ImportFormat.markdown);
    } else if (extension == 'txt') {
      final memo = _parseTextFile(fileName, content);
      return (memo != null ? [memo] : [], ImportFormat.plainText);
    }
    return ([], ImportFormat.unknown);
  }

  (List<AIMemo>, ImportFormat) _parseJsonContent(
    String fileName,
    String content,
  ) {
    try {
      final json = jsonDecode(content);

      // Array format - could be Claude or ChatGPT export
      if (json is List) {
        // Try Claude format first (has 'uuid' field)
        if (json.isNotEmpty &&
            json.first is Map<String, dynamic> &&
            (json.first as Map<String, dynamic>).containsKey('uuid')) {
          final result = _claudeParser.parse(content);
          if (result.success) {
            return (result.memos, ImportFormat.claudeExport);
          }
        }

        // Try ChatGPT format (has 'mapping' field)
        if (json.isNotEmpty &&
            json.first is Map<String, dynamic> &&
            (json.first as Map<String, dynamic>).containsKey('mapping')) {
          final result = _chatgptParser.parse(content);
          if (result.success) {
            return (result.memos, ImportFormat.chatgptExport);
          }
        }

        // Try as array of messages
        final messages = json
            .whereType<Map<String, dynamic>>()
            .map((m) {
              try {
                return Message.fromJson(m);
              } catch (_) {
                return null;
              }
            })
            .whereType<Message>()
            .toList();

        if (messages.isNotEmpty) {
          final memo = AIMemo(
            id: ImportUtils.generateId(),
            title: fileName.replaceAll('.json', ''),
            source: const AISource(
              platform: AIPlatform.other,
              client: AIClient.other,
            ),
            messages: messages,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            capturedAt: DateTime.now(),
          );
          return ([memo], ImportFormat.synapseExport);
        }
      }

      // Single object - Synapse format
      if (json is Map<String, dynamic> && json.containsKey('messages')) {
        final memo = AIMemo.fromJson(json);
        return ([memo], ImportFormat.synapseExport);
      }

      // Single ChatGPT conversation
      if (json is Map<String, dynamic> && json.containsKey('mapping')) {
        final result = _chatgptParser.parse('[$content]');
        if (result.success) {
          return (result.memos, ImportFormat.chatgptExport);
        }
      }
    } catch (e) {
      _logger.warning('JSON parse failed', data: {'error': e.toString()});
    }

    return ([], ImportFormat.unknown);
  }

  AIMemo? _parseMarkdownFile(String fileName, String content) {
    final messages = <Message>[];
    final lines = content.split('\n');

    MessageRole? currentRole;
    final buffer = StringBuffer();

    for (final line in lines) {
      if (line.startsWith('## User') ||
          line.startsWith('### User') ||
          line.startsWith('**User**') ||
          line.startsWith('## Human') ||
          line.startsWith('### Human')) {
        if (currentRole != null && buffer.isNotEmpty) {
          messages.add(
            Message(
              role: currentRole,
              content: buffer.toString().trim(),
              timestamp: DateTime.now(),
            ),
          );
          buffer.clear();
        }
        currentRole = MessageRole.user;
      } else if (line.startsWith('## Assistant') ||
          line.startsWith('### Assistant') ||
          line.startsWith('**Assistant**') ||
          line.startsWith('## AI') ||
          line.startsWith('### AI') ||
          line.startsWith('## Claude') ||
          line.startsWith('### Claude')) {
        if (currentRole != null && buffer.isNotEmpty) {
          messages.add(
            Message(
              role: currentRole,
              content: buffer.toString().trim(),
              timestamp: DateTime.now(),
            ),
          );
          buffer.clear();
        }
        currentRole = MessageRole.assistant;
      } else if (currentRole != null) {
        buffer.writeln(line);
      }
    }

    // Add last message
    if (currentRole != null && buffer.isNotEmpty) {
      messages.add(
        Message(
          role: currentRole,
          content: buffer.toString().trim(),
          timestamp: DateTime.now(),
        ),
      );
    }

    if (messages.isEmpty) {
      // Treat whole file as single assistant message
      messages.add(
        Message(
          role: MessageRole.assistant,
          content: content,
          timestamp: DateTime.now(),
        ),
      );
    }

    final title = fileName.replaceAll('.md', '');
    return AIMemo(
      id: ImportUtils.generateId(),
      title: title,
      source: const AISource(
        platform: AIPlatform.other,
        client: AIClient.other,
      ),
      messages: messages,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      capturedAt: DateTime.now(),
    );
  }

  AIMemo? _parseTextFile(String fileName, String content) {
    final title = fileName.replaceAll('.txt', '');
    return AIMemo(
      id: ImportUtils.generateId(),
      title: title,
      source: const AISource(
        platform: AIPlatform.other,
        client: AIClient.other,
      ),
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

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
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
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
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
  final FileImportResult result;

  const _ImportResultTile({required this.result});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          result.success ? Icons.check_circle : Icons.error,
          color: result.success ? Colors.green : Colors.red,
        ),
        title: Text(result.fileName),
        subtitle: Text(result.message),
        trailing: result.format != ImportFormat.unknown
            ? Chip(
                label: Text(
                  result.format.displayName,
                  style: const TextStyle(fontSize: 10),
                ),
                visualDensity: VisualDensity.compact,
              )
            : null,
      ),
    );
  }
}
