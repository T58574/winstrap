import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../data/models/settings_model.dart';
import '../../../../core/config/logger_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsModel _settings = SettingsModel();
  bool _isLoaded = false;

  SettingsModel get settings => _settings;
  bool get isLoaded => _isLoaded;

  static const String _settingsFileName = 'settings.yaml';

  String get _settingsFilePath {
    final exePath = Platform.resolvedExecutable;
    final exeDir = File(exePath).parent.path;
    return '$exeDir${Platform.pathSeparator}$_settingsFileName';
  }

  String get _devSettingsFilePath {
    return _settingsFileName;
  }

  Future<void> loadSettings() async {
    try {
      File settingsFile = File(_devSettingsFilePath);
      if (!await settingsFile.exists()) {
        settingsFile = File(_settingsFilePath);
      }

      if (await settingsFile.exists()) {
        final content = await settingsFile.readAsString();
        _settings = SettingsModel.fromYamlString(content);
        LoggerService.log('settings loaded from ${settingsFile.path}');
      } else {
        _settings = SettingsModel();
        LoggerService.log('no settings file found, using defaults');
      }
    } catch (e) {
      _settings = SettingsModel();
      LoggerService.log(
        'error loading settings: ${e.toString()}',
        type: 'error',
      );
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> saveSettings() async {
    try {
      File settingsFile = File(_devSettingsFilePath);
      final devFile = File(_devSettingsFilePath);
      if (await devFile.exists() || !await File(_settingsFilePath).exists()) {
        settingsFile = devFile;
      } else {
        settingsFile = File(_settingsFilePath);
      }
      await settingsFile.writeAsString(_settings.toYaml());
      LoggerService.log('settings saved to ${settingsFile.path}');
    } catch (e) {
      LoggerService.log(
        'error saving settings: ${e.toString()}',
        type: 'error',
      );
    }
    notifyListeners();
  }

  void updatePreferredMethod(PreferredInstallMethod method) {
    _settings.preferredMethod = method;
    notifyListeners();
  }

  void updateParallelInstall(bool value) {
    _settings.parallelInstall = value;
    notifyListeners();
  }

  void updateMaxParallelDownloads(int value) {
    _settings.maxParallelDownloads = value.clamp(1, 5);
    notifyListeners();
  }

  void updateTempDirectory(String path) {
    _settings.tempDirectory = path;
    notifyListeners();
  }

  void updateAutoCleanup(bool value) {
    _settings.autoCleanup = value;
    notifyListeners();
  }

  void updateVerifySha256(bool value) {
    _settings.verifySha256 = value;
    notifyListeners();
  }

  void updateWingetTimeout(int seconds) {
    _settings.wingetTimeoutSeconds = seconds.clamp(60, 600);
    notifyListeners();
  }

  void updateWingetAutoUpdateSources(bool value) {
    _settings.wingetAutoUpdateSources = value;
    notifyListeners();
  }

  void updateTheme(String theme) {
    _settings.theme = theme;
    notifyListeners();
  }

  void updateLanguage(String language) {
    _settings.language = language;
    notifyListeners();
  }

  void updateShowInstallLog(bool value) {
    _settings.showInstallLog = value;
    notifyListeners();
  }
}
