class SyncResult {
  const SyncResult({
    this.isOffline = false,
    this.downloaded = 0,
    this.uploaded = 0,
    this.conflicts = 0,
  });

  const SyncResult.offline() : this(isOffline: true);

  final bool isOffline;
  final int downloaded;
  final int uploaded;

  /// Кількість конфліктів (стаття змінена і локально, і на сервері).
  final int conflicts;
}
