import 'package:flutter/material.dart';

/// タグセクション（編集可能）
///
/// メモに付けられたタグを表示・編集するUI
class TagsSection extends StatelessWidget {
  final List<String> tags;
  final ValueChanged<List<String>>? onTagsChanged;
  final bool editable;

  const TagsSection({
    required this.tags,
    super.key,
    this.onTagsChanged,
    this.editable = true,
  });

  @override
  Widget build(BuildContext context) {
    final canEdit = editable && onTagsChanged != null;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // 既存のタグ
        ...tags.map((tag) {
          return Chip(
            label: Text('#$tag'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.symmetric(horizontal: 8),
            deleteIcon: canEdit ? const Icon(Icons.close, size: 14) : null,
            onDeleted: canEdit
                ? () {
                    final newTags = tags.where((t) => t != tag).toList();
                    onTagsChanged!(newTags);
                  }
                : null,
          );
        }),
        // タグ追加ボタン（編集可能な場合のみ）
        if (canEdit)
          ActionChip(
            avatar: const Icon(Icons.add, size: 16),
            label: const Text('タグ追加'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.only(right: 8),
            onPressed: () => _showAddTagDialog(context),
          ),
      ],
    );
  }

  void _showAddTagDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('タグを追加'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'タグ名を入力',
            prefixText: '#',
          ),
          onSubmitted: (value) {
            _addTag(context, controller.text);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => _addTag(context, controller.text),
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }

  void _addTag(BuildContext context, String tagText) {
    final tag = tagText.trim();
    if (tag.isEmpty) return;
    if (tags.contains(tag)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('このタグは既に追加されています')),
      );
      return;
    }
    final newTags = [...tags, tag];
    onTagsChanged!(newTags);
    Navigator.pop(context);
  }
}
