class AppStrings {
  AppStrings._();

  static const String appTitle = 'Offline-First статті';
  static const String authorPrefix = 'Автор';

  static const String emptyList = 'Статей немає. Натисни синхронізацію або «+»';
  static const String newArticle = 'Нова стаття';
  static const String editArticle = 'Редагування';

  static const String titleLabel = 'Заголовок';
  static const String authorLabel = 'Автор';
  static const String contentLabel = 'Текст';
  static const String errorRequired = 'Обов\'язкове поле';

  static const String statusSyncing = 'Синхронізація...';
  static const String statusOffline = 'Офлайн режим: показано локальні дані';
  static const String statusNeverSynced = 'Ще не синхронізовано';
  static const String statusSyncedAt = 'Синхронізовано';
  static const String statusUnsynced = 'Очікують відправки';

  static const String tooltipForceSync = 'Примусова синхронізація';
  static const String tooltipSave = 'Зберегти';
  static const String tooltipDelete = 'Видалити';
  static const String tooltipSynced = 'Синхронізовано';
  static const String tooltipUnsynced = 'Не синхронізовано';

  static const String menuCache = 'Кеш';
  static const String cacheDialogTitle = 'Кеш';
  static const String clearExpired = 'Очистити застарілий';
  static const String clearAll = 'Очистити весь';
  static const String close = 'Закрити';

  static const String syncFailed = 'Помилка синхронізації';
  static const String offlineSnack = 'Немає зв\'язку з сервером';

  static String syncSummary(int downloaded, int uploaded, int conflicts) =>
      'Завантажено: $downloaded, відправлено: $uploaded, '
      'конфліктів (виграли локальні): $conflicts';

  static String cacheSize(String size) => 'Розмір кешу: $size';
  static String unsyncedCount(int count) => '$statusUnsynced: $count';
  static String authorName(int userId) => '$authorPrefix $userId';
}
