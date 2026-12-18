import '../core/app_constants.dart';

class FormatUtils {
  FormatUtils._();

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String formatDate(DateTime date) =>
      '${_two(date.day)}.${_two(date.month)}.${date.year} '
      '${_two(date.hour)}:${_two(date.minute)}';

  static String formatSize(int bytes) {
    if (bytes < AppConstants.bytesInKb) return '$bytes Б';
    if (bytes < AppConstants.bytesInMb) {
      return '${(bytes / AppConstants.bytesInKb).toStringAsFixed(1)} КБ';
    }
    return '${(bytes / AppConstants.bytesInMb).toStringAsFixed(1)} МБ';
  }
}
