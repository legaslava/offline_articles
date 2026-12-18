import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../utils/format_utils.dart';

class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({
    super.key,
    required this.isSyncing,
    required this.isOffline,
    required this.unsyncedCount,
    required this.lastSyncAt,
  });

  final bool isSyncing;
  final bool isOffline;
  final int unsyncedCount;
  final DateTime? lastSyncAt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background =
        isOffline ? scheme.errorContainer : scheme.secondaryContainer;

    return Container(
      width: double.infinity,
      color: background,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildLeading(),
          const SizedBox(width: 8),
          Expanded(child: Text(_statusText)),
          if (unsyncedCount > 0)
            Text(
              AppStrings.unsyncedCount(unsyncedCount),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  Widget _buildLeading() {
    if (isSyncing) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Icon(isOffline ? Icons.cloud_off : Icons.cloud_done, size: 18);
  }

  String get _statusText {
    if (isSyncing) return AppStrings.statusSyncing;
    if (isOffline) return AppStrings.statusOffline;
    final syncedAt = lastSyncAt;
    if (syncedAt == null) return AppStrings.statusNeverSynced;
    return '${AppStrings.statusSyncedAt}: ${FormatUtils.formatDate(syncedAt)}';
  }
}
