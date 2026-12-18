import 'dart:io';
import 'package:yaml/yaml.dart';

class YamlParser {
  static List<Map<String, dynamic>> parseApps(String content) {
    final doc = loadYaml(content);
    if (doc == null || doc['apps'] == null) {
      return [];
    }
    final YamlList appsList = doc['apps'];
    final List<Map<String, dynamic>> apps = [];
    for (final item in appsList) {
      if (item is YamlMap) {
        final Map<String, dynamic> appMap = {};
        item.forEach((key, value) {
          if (value is YamlList) {
            appMap[key.toString()] = value.map((e) => e.toString()).toList();
          } else {
            appMap[key.toString()] = value;
          }
        });
        apps.add(appMap);
      }
    }
    return apps;
  }

  static Future<void> appendAppToYamlFile(
    String filePath,
    Map<String, dynamic> appData,
  ) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return;
    }
    final buffer = StringBuffer();
    buffer.writeln();
    buffer.writeln('  - id: ${appData['id']}');
    buffer.writeln('    name: ${appData['name']}');
    buffer.writeln('    description: ${appData['description']}');
    buffer.writeln('    category: ${appData['category']}');
    buffer.writeln('    group: ${appData['group'] ?? 'Прочее'}');
    buffer.writeln('    version: ${appData['version'] ?? 'v1.0.0'}');
    buffer.writeln('    install_method: ${appData['install_method']}');
    buffer.writeln('    install_parameter: ${appData['install_parameter']}');
    buffer.writeln('    sha256: "${appData['sha256'] ?? ''}"');
    if (appData['tags'] != null && appData['tags'] is List) {
      buffer.writeln('    tags:');
      for (final tag in appData['tags']) {
        buffer.writeln('      - $tag');
      }
    }
    await file.writeAsString(buffer.toString(), mode: FileMode.append);
  }
}
