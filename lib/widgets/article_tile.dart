import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../models/article.dart';
import '../utils/format_utils.dart';

class ArticleTile extends StatelessWidget {
  const ArticleTile({super.key, required this.article, required this.onTap});

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(article.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${article.author} • ${FormatUtils.formatDate(article.publishedAt)}',
      ),
      trailing: Tooltip(
        message: article.isSynced
            ? AppStrings.tooltipSynced
            : AppStrings.tooltipUnsynced,
        child: Icon(
          article.isSynced ? Icons.cloud_done : Icons.cloud_upload_outlined,
          color: article.isSynced ? Colors.green : Colors.orange,
        ),
      ),
      onTap: onTap,
    );
  }
}
