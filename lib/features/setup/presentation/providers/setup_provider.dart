import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../data/models/app_model.dart';
import '../../data/repositories/installer_service.dart';
import '../../../../core/config/yaml_parser.dart';
import '../../../../core/config/logger_service.dart';
import '../../../settings/data/models/settings_model.dart';

class SetupProvider extends ChangeNotifier {
  List<AppModel> _apps = [];
  bool _isLoading = false;
  bool _isInstalling = false;
  String _currentStep = "";
  final List<String> _logs = [];

  SettingsModel _settings = SettingsModel();

  List<AppModel> get apps => _apps;
  bool get isLoading => _isLoading;
  bool get isInstalling => _isInstalling;
  String get currentStep => _currentStep;
  List<String> get logs => _logs;

  List<AppModel> get selectedApps =>
      _apps.where((app) => app.status == AppStatus.selected).toList();

  List<AppModel> get installingApps => _apps
      .where(
        (app) =>
            app.status == AppStatus.downloading ||
            app.status == AppStatus.installing,
      )
      .toList();

  void applySettings(SettingsModel settings) {
    _settings = settings;
  }

  void _addLog(String message, {String? type}) {
    _logs.add(message);
    LoggerService.log(message, type: type);
    notifyListeners();
  }

  Future<void> loadApps() async {
    _isLoading = true;
    notifyListeners();
    try {
      String yamlContent = "";
      final devFile = File('assets/apps_config.yaml');
      if (await devFile.exists()) {
        yamlContent = await devFile.readAsString();
      } else {
        yamlContent = await rootBundle.loadString('assets/apps_config.yaml');
      }
      final parsed = YamlParser.parseApps(yamlContent);
      _apps = parsed.map((e) => AppModel.fromMap(e)).toList();
    } catch (e) {
      _addLog("error loading apps: ${e.toString()}", type: 'error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleAppSelection(String appId) {
    final index = _apps.indexWhere((app) => app.id == appId);
    if (index != -1) {
      final app = _apps[index];
      if (app.status == AppStatus.idle) {
        app.status = AppStatus.selected;
      } else if (app.status == AppStatus.selected) {
        app.status = AppStatus.idle;
      }
      notifyListeners();
    }
  }

  Future<void> startInstallation() async {
    if (_isInstalling) return;
    final targets = selectedApps;
    if (targets.isEmpty) return;

    _isInstalling = true;
    _logs.clear();
    _addLog("starting workspace setup...");

    if (_settings.wingetAutoUpdateSources) {
      _addLog("updating winget sources...");
      try {
        await Process.run('winget', ['source', 'update']).timeout(
          const Duration(seconds: 30),
        );
        _addLog("winget sources updated");
      } catch (e) {
        _addLog("winget source update skipped: ${e.toString()}");
      }
    }

    if (_settings.parallelInstall && _settings.maxParallelDownloads > 1) {
      await _installParallel(targets);
    } else {
      await _installSequential(targets);
    }

    _isInstalling = false;
    _currentStep = "";
    _addLog("all scheduled installations completed!");
  }

  Future<void> _installSequential(List<AppModel> targets) async {
    for (final app in targets) {
      _currentStep = "installing ${app.name}";
      _addLog("processing: ${app.name}");

      if (app.installMethod == InstallMethod.winget) {
        await _installViaWinget(app);
      } else {
        await _installViaDirectLink(app);
      }
    }
  }

  Future<void> _installParallel(List<AppModel> targets) async {
    final maxConcurrent = _settings.maxParallelDownloads.clamp(1, 5);
    final queue = List<AppModel>.from(targets);
    final active = <Future<void>>[];

    while (queue.isNotEmpty || active.isNotEmpty) {
      while (active.length < maxConcurrent && queue.isNotEmpty) {
        final app = queue.removeAt(0);
        _currentStep = "installing ${app.name}";
        _addLog("processing: ${app.name}");

        final future = app.installMethod == InstallMethod.winget
            ? _installViaWinget(app)
            : _installViaDirectLink(app);

        active.add(future);
        future.then((_) => active.remove(future));
      }

      if (active.isNotEmpty) {
        await Future.any(active.map((f) => f.then((_) => null)));
      }
    }
  }

  Future<void> _installViaWinget(AppModel app) async {
    app.status = AppStatus.installing;
    app.progress = 0.1;
    app.statusMessage = "starting winget...";
    notifyListeners();

    final timeoutDuration = Duration(
      seconds: _settings.wingetTimeoutSeconds,
    );

    try {
      final stream = InstallerService.installWinget(app.installParameter);
      await for (final output in stream.timeout(timeoutDuration)) {
        _addLog("[winget: ${app.id}] $output");
        final lowerOutput = output.toLowerCase();

        if (lowerOutput.contains("downloading")) {
          app.status = AppStatus.downloading;
          app.statusMessage = "downloading winget package...";
          app.progress = 0.4;
        } else if (lowerOutput.contains("installing")) {
          app.status = AppStatus.installing;
          app.statusMessage = "installing winget package...";
          app.progress = 0.7;
        } else if (lowerOutput.contains("error")) {
          app.status = AppStatus.error;
          app.statusMessage = "failed to install: $output";
          app.progress = 0.0;
          break;
        } else if (lowerOutput.contains("completed") ||
            lowerOutput.contains("successfully installed")) {
          app.status = AppStatus.completed;
          app.statusMessage = "installed successfully";
          app.progress = 1.0;
        }
        notifyListeners();
      }
    } on TimeoutException {
      app.status = AppStatus.error;
      app.statusMessage = "timed out after ${_settings.wingetTimeoutSeconds}s";
      app.progress = 0.0;
      _addLog(
        "error: winget install timed out for ${app.name}",
        type: 'error',
      );
      notifyListeners();
    }
  }

  Future<void> _installViaDirectLink(AppModel app) async {
    final lowerUrl = app.installParameter.toLowerCase();
    final isDownloadable =
        lowerUrl.endsWith('.exe') ||
        lowerUrl.endsWith('.msi') ||
        lowerUrl.endsWith('.zip') ||
        lowerUrl.contains('.exe?') ||
        lowerUrl.contains('.msi?') ||
        lowerUrl.contains('.zip?');

    if (!isDownloadable) {
      app.status = AppStatus.installing;
      app.statusMessage = "opening in browser...";
      notifyListeners();
      try {
        await Process.run('powershell', [
          '-Command',
          'Start-Process "${app.installParameter}"',
        ]);
        app.status = AppStatus.completed;
        app.statusMessage = "opened in browser";
        app.progress = 1.0;
        _addLog("success: opened ${app.name} link in browser");
      } catch (e) {
        app.status = AppStatus.error;
        app.statusMessage = "failed to open link";
        _addLog(
          "error: failed to open browser link for ${app.name}",
          type: 'error',
        );
      }
      notifyListeners();
      return;
    }

    app.status = AppStatus.downloading;
    app.progress = 0.0;
    app.statusMessage = "downloading installer...";
    notifyListeners();

    final tempDir = _settings.resolvedTempDirectory;
    final fileExtension = app.installParameter.split('?').first.split('.').last;
    final fileName = "${app.id}.$fileExtension";
    final savePath = "$tempDir\\$fileName";

    try {
      final downloadStream = InstallerService.downloadFile(
        app.installParameter,
        savePath,
      );
      await for (final progress in downloadStream) {
        if (progress >= 0.0) {
          app.progress = progress;
          app.statusMessage =
              "downloading: ${(progress * 100).toStringAsFixed(0)}%";
        } else {
          app.statusMessage = "downloading...";
        }
        notifyListeners();
      }

      app.status = AppStatus.installing;
      app.progress = 0.9;

      if (_settings.verifySha256 && app.sha256.isNotEmpty) {
        app.statusMessage = "verifying checksum...";
        notifyListeners();

        final checksumValid = await InstallerService.verifyChecksum(
          savePath,
          app.sha256,
        );
        if (!checksumValid) {
          app.status = AppStatus.error;
          app.statusMessage = "checksum verification failed";
          app.progress = 0.0;
          _addLog(
            "error: checksum validation failed for ${app.name}",
            type: 'error',
          );
          return;
        }
      }

      app.statusMessage = "running installer silently...";
      notifyListeners();

      final success = await InstallerService.installLocalFile(savePath);
      if (success) {
        app.status = AppStatus.completed;
        app.statusMessage = "installed successfully";
        app.progress = 1.0;
        _addLog("success: ${app.name} installed successfully");
      } else {
        app.status = AppStatus.error;
        app.statusMessage = "installer failed";
        app.progress = 0.0;
        _addLog(
          "error: direct execution installer failed for ${app.name}",
          type: 'error',
        );
      }

      if (_settings.autoCleanup) {
        try {
          final file = File(savePath);
          if (await file.exists()) {
            await file.delete();
            _addLog("cleanup: deleted $savePath");
          }
        } catch (_) {}
      }
    } catch (e) {
      app.status = AppStatus.error;
      app.statusMessage = "failed: ${e.toString()}";
      app.progress = 0.0;
      _addLog(
        "error during direct link install for ${app.name}: ${e.toString()}",
        type: 'error',
      );
    } finally {
      notifyListeners();
    }
  }
}

