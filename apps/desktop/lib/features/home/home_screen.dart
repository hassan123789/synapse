import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';
import 'widgets/title_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WindowListener {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  // Demo data - will be replaced with real data from repository
  final List<AIMemo> _demoMemos = [
    AIMemo(
      id: '1',
      title: 'React Hooksの使い方',
      source: const AISource(
        platform: AIPlatform.copilot,
        client: AIClient.vscode,
      ),
      messages: [
        const Message(
          role: MessageRole.user,
          content: 'useEffectの正しい使い方を教えて',
        ),
        const Message(
          role: MessageRole.assistant,
          content: 'useEffectは副作用を扱うためのHookです...',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      capturedAt: DateTime.now().subtract(const Duration(hours: 2)),
      tags: ['react', 'hooks'],
      color: MemoColor.blue,
      isPinned: true,
    ),
    AIMemo(
      id: '2',
      title: 'Flutter状態管理比較',
      source: const AISource(
        platform: AIPlatform.copilot,
        client: AIClient.vscode,
      ),
      messages: [
        const Message(
          role: MessageRole.user,
          content: 'FlutterでRiverpodとBlocを比較して',
        ),
        const Message(
          role: MessageRole.assistant,
          content: 'RiverpodとBlocはどちらもFlutterの人気状態管理ソリューションです...',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      capturedAt: DateTime.now().subtract(const Duration(days: 1)),
      tags: ['flutter', 'riverpod'],
      color: MemoColor.green,
      isPinned: true,
    ),
    AIMemo(
      id: '3',
      title: 'Docker Compose設定',
      source: const AISource(
        platform: AIPlatform.copilot,
        client: AIClient.vscode,
      ),
      messages: [
        const Message(
          role: MessageRole.user,
          content: 'docker-compose.ymlでPostgreSQLを設定するには？',
        ),
        const Message(
          role: MessageRole.assistant,
          content: 'PostgreSQLのDocker Compose設定例を示します...',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      capturedAt: DateTime.now().subtract(const Duration(days: 3)),
      tags: ['docker', 'devops'],
    ),
    AIMemo(
      id: '4',
      title: 'TypeScript型定義',
      source: const AISource(
        platform: AIPlatform.copilot,
        client: AIClient.vscode,
      ),
      messages: [
        const Message(
          role: MessageRole.user,
          content: 'ジェネリクスの実践的な使い方',
        ),
        const Message(
          role: MessageRole.assistant,
          content: 'TypeScriptのジェネリクスは型の再利用性を高めます...',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      capturedAt: DateTime.now().subtract(const Duration(days: 5)),
      tags: ['typescript'],
      color: MemoColor.yellow,
    ),
  ];

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusSearch() {
    _searchFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final pinnedMemos = _demoMemos.where((m) => m.isPinned).toList();
    final recentMemos = _demoMemos.where((m) => !m.isPinned).toList();

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _focusSearch,
        const SingleActivator(LogicalKeyboardKey.slash): _focusSearch,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Column(
            children: [
              // Custom title bar
              const TitleBar(),

              // Main content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // Search bar
                      SynapseSearchBar(
                        controller: _searchController,
                        onChanged: (query) {
                          // TODO: Implement search
                        },
                      ),

                      const SizedBox(height: 24),

                      // Content
                      Expanded(
                        child: _demoMemos.isEmpty
                            ? const EmptyMemoState()
                            : CustomScrollView(
                                slivers: [
                                  // Pinned section
                                  if (pinnedMemos.isNotEmpty) ...[
                                    SliverToBoxAdapter(
                                      child: _SectionHeader(
                                        icon: Icons.push_pin,
                                        title: 'Pinned',
                                        count: pinnedMemos.length,
                                      ),
                                    ),
                                    _MemoGrid(memos: pinnedMemos),
                                    const SliverToBoxAdapter(
                                      child: SizedBox(height: 24),
                                    ),
                                  ],

                                  // Recent section
                                  if (recentMemos.isNotEmpty) ...[
                                    SliverToBoxAdapter(
                                      child: _SectionHeader(
                                        icon: Icons.access_time,
                                        title: 'Recent',
                                        count: recentMemos.length,
                                      ),
                                    ),
                                    _MemoGrid(memos: recentMemos),
                                  ],
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).hintColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).hintColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoGrid extends StatelessWidget {
  final List<AIMemo> memos;

  const _MemoGrid({required this.memos});

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 300,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final memo = memos[index];
          return MemoCard(
            memo: memo,
            onTap: () {
              // TODO: Open memo detail
            },
            onPinToggle: () {
              // TODO: Toggle pin
            },
          );
        },
        childCount: memos.length,
      ),
    );
  }
}
