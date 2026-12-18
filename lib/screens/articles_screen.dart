import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../models/article.dart';
import '../repositories/article_repository.dart';
import '../utils/format_utils.dart';
import '../widgets/article_tile.dart';
import '../widgets/sync_status_bar.dart';
import 'article_editor_screen.dart';

class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({super.key});

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  final _repository = ArticleRepository();

  List<Article> _articles = [];
  bool _isLoading = true;
  bool _isSyncing = false;
  bool _isOffline = false;

  int get _unsyncedCount =>
      _articles.where((article) => !article.isSynced).length;

  DateTime? get _lastSyncAt {
    final dates = _articles.map((a) => a.lastSyncAt).whereType<DateTime>();
    if (dates.isEmpty) return null;
    return dates.reduce((a, b) => a.isAfter(b) ? a : b);
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await _repository.clearExpiredCache();
    await _loadArticles();
    await _sync();
  }

  Future<void> _loadArticles() async {
    final articles = await _repository.loadArticles();
    if (!mounted) return;
    setState(() {
      _articles = articles;
      _isLoading = false;
    });
  }

  Future<void> _sync() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);

    try {
      final result = await _repository.sync();
      if (!mounted) return;
      _isOffline = result.isOffline;
      await _loadArticles();
      _showMessage(
        result.isOffline
            ? AppStrings.offlineSnack
            : AppStrings.syncSummary(
                result.downloaded,
                result.uploaded,
                result.conflicts,
              ),
      );
    } catch (_) {
      _showMessage(AppStrings.syncFailed);
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _openEditor([Article? article]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ArticleEditorScreen(
          repository: _repository,
          article: article,
        ),
      ),
    );
    if (changed == true) await _loadArticles();
  }

  Future<void> _showCacheDialog() async {
    final size = await _repository.getCacheSize();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.cacheDialogTitle),
        content: Text(AppStrings.cacheSize(FormatUtils.formatSize(size))),
        actions: [
          TextButton(
            onPressed: () async {
              await _repository.clearExpiredCache();
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text(AppStrings.clearExpired),
          ),
          TextButton(
            onPressed: () async {
              await _repository.clearCache();
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text(AppStrings.clearAll),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.sd_storage_outlined),
            tooltip: AppStrings.menuCache,
            onPressed: _showCacheDialog,
          ),
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: AppStrings.tooltipForceSync,
            onPressed: _isSyncing ? null : _sync,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openEditor,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SyncStatusBar(
            isSyncing: _isSyncing,
            isOffline: _isOffline,
            unsyncedCount: _unsyncedCount,
            lastSyncAt: _lastSyncAt,
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_articles.isEmpty) {
      return const Center(child: Text(AppStrings.emptyList));
    }
    return RefreshIndicator(
      onRefresh: _sync,
      child: ListView.builder(
        itemCount: _articles.length,
        itemBuilder: (_, index) {
          final article = _articles[index];
          return ArticleTile(
            article: article,
            onTap: () => _openEditor(article),
          );
        },
      ),
    );
  }
}
