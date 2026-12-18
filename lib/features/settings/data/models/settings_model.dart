import 'dart:io';
import 'package:yaml/yaml.dart';

enum PreferredInstallMethod { winget, directLink, auto }

class SettingsModel {
  PreferredInstallMethod preferredMethod;
  bool parallelInstall;
  int maxParallelDownloads;
  String tempDirectory;
  bool autoCleanup;
  bool verifySha256;

  int wingetTimeoutSeconds;
  bool wingetAutoUpdateSources;

  String theme;
  String language;
  bool showInstallLog;

  SettingsModel({
    this.preferredMethod = PreferredInstallMethod.auto,
    this.parallelInstall = false,
    this.maxParallelDownloads = 2,
    this.tempDirectory = '',
    this.autoCleanup = true,
    this.verifySha256 = true,
    this.wingetTimeoutSeconds = 300,
    this.wingetAutoUpdateSources = false,
    this.theme = 'obsidian_flux',
    this.language = 'ru',
    this.showInstallLog = true,
  });

  String get resolvedTempDirectory {
    if (tempDirectory.isNotEmpty) return tempDirectory;
    return Directory.systemTemp.path;
  }

  Map<String, dynamic> toMap() {
    return {
      'preferred_method': preferredMethod.name,
      'parallel_install': parallelInstall,
      'max_parallel_downloads': maxParallelDownloads,
      'temp_directory': tempDirectory,
      'auto_cleanup': autoCleanup,
      'verify_sha256': verifySha256,
      'winget_timeout_seconds': wingetTimeoutSeconds,
      'winget_auto_update_sources': wingetAutoUpdateSources,
      'theme': theme,
      'language': language,
      'show_install_log': showInstallLog,
    };
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      preferredMethod: _parseMethod(map['preferred_method']?.toString()),
      parallelInstall: map['parallel_install'] as bool? ?? false,
      maxParallelDownloads: map['max_parallel_downloads'] as int? ?? 2,
      tempDirectory: map['temp_directory']?.toString() ?? '',
      autoCleanup: map['auto_cleanup'] as bool? ?? true,
      verifySha256: map['verify_sha256'] as bool? ?? true,
      wingetTimeoutSeconds: map['winget_timeout_seconds'] as int? ?? 300,
      wingetAutoUpdateSources:
          map['winget_auto_update_sources'] as bool? ?? false,
      theme: map['theme']?.toString() ?? 'obsidian_flux',
      language: map['language']?.toString() ?? 'ru',
      showInstallLog: map['show_install_log'] as bool? ?? true,
    );
  }

  static PreferredInstallMethod _parseMethod(String? value) {
    switch (value) {
      case 'winget':
        return PreferredInstallMethod.winget;
      case 'directLink':
        return PreferredInstallMethod.directLink;
      default:
        return PreferredInstallMethod.auto;
    }
  }

  String toYaml() {
    final buffer = StringBuffer();
    buffer.writeln('settings:');
    buffer.writeln('  preferred_method: ${preferredMethod.name}');
    buffer.writeln('  parallel_install: $parallelInstall');
    buffer.writeln('  max_parallel_downloads: $maxParallelDownloads');
    buffer.writeln('  temp_directory: "$tempDirectory"');
    buffer.writeln('  auto_cleanup: $autoCleanup');
    buffer.writeln('  verify_sha256: $verifySha256');
    buffer.writeln('  winget_timeout_seconds: $wingetTimeoutSeconds');
    buffer.writeln('  winget_auto_update_sources: $wingetAutoUpdateSources');
    buffer.writeln('  theme: $theme');
    buffer.writeln('  language: $language');
    buffer.writeln('  show_install_log: $showInstallLog');
    return buffer.toString();
  }

  static SettingsModel fromYamlString(String content) {
    final doc = loadYaml(content);
    if (doc == null || doc['settings'] == null) {
      return SettingsModel();
    }
    final YamlMap settingsMap = doc['settings'];
    final Map<String, dynamic> map = {};
    settingsMap.forEach((key, value) {
      map[key.toString()] = value;
    });
    return SettingsModel.fromMap(map);
  }
}
