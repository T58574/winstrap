import 'dart:io';

class LoggerService {
  static final File _logFile = File('logs/app.log');

  static Future<void> initialize() async {
    try {
      final logsDir = Directory('logs');
      if (!await logsDir.exists()) {
        await logsDir.create(recursive: true);
      }
      await _logFile.writeAsString(
        '--- session started at ${DateTime.now().toIso8601String()} ---\n',
        mode: FileMode.append,
      );
    } catch (_) {}
  }

  static Future<void> log(String message, {String? type}) async {
    try {
      final logType = type ?? 'info';
      final timestamp = DateTime.now().toIso8601String();
      final line = '[$timestamp] [$logType] $message\n';
      await _logFile.writeAsString(line, mode: FileMode.append);
    } catch (_) {}
  }

  static Future<void> logError(Object error, StackTrace? stackTrace) async {
    try {
      final timestamp = DateTime.now().toIso8601String();
      final buffer = StringBuffer();
      buffer.writeln('[$timestamp] [error] exception: ${error.toString()}');
      if (stackTrace != null) {
        buffer.writeln('stack trace:\n$stackTrace');
      }
      await _logFile.writeAsString(buffer.toString(), mode: FileMode.append);
    } catch (_) {}
  }
}
