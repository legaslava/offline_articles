import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../models/article.dart';
import '../repositories/article_repository.dart';

class ArticleEditorScreen extends StatefulWidget {
  const ArticleEditorScreen({
    super.key,
    required this.repository,
    this.article,
  });

  final ArticleRepository repository;
  final Article? article;

  @override
  State<ArticleEditorScreen> createState() => _ArticleEditorScreenState();
}

class _ArticleEditorScreenState extends State<ArticleEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _contentController;

  bool get _isNew => widget.article == null;

  @override
  void initState() {
    super.initState();
    final article = widget.article;
    _titleController = TextEditingController(text: article?.title ?? '');
    _authorController = TextEditingController(text: article?.author ?? '');
    _contentController = TextEditingController(text: article?.content ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) =>
      (value == null || value.trim().isEmpty) ? AppStrings.errorRequired : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.article;
    if (existing == null) {
      await widget.repository.addLocal(
        Article(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          author: _authorController.text.trim(),
          publishedAt: DateTime.now(),
        ),
      );
    } else {
      await widget.repository.updateLocal(
        existing.copyWith(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          author: _authorController.text.trim(),
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final id = widget.article?.id;
    if (id == null) return;
    await widget.repository.deleteLocal(id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? AppStrings.newArticle : AppStrings.editArticle),
        actions: [
          if (!_isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: AppStrings.tooltipDelete,
              onPressed: _delete,
            ),
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: AppStrings.tooltipSave,
            onPressed: _save,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: AppStrings.titleLabel,
                  border: OutlineInputBorder(),
                ),
                validator: _validateRequired,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: AppStrings.authorLabel,
                  border: OutlineInputBorder(),
                ),
                validator: _validateRequired,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextFormField(
                  controller: _contentController,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    labelText: AppStrings.contentLabel,
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: _validateRequired,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
