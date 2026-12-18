import 'dart:io';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../../../settings/data/models/settings_model.dart';
import '../../../../core/theme/theme.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  int _selectedSection = 0;
  late TextEditingController _tempDirController;

  final List<String> _sectionTitles = [
    "Загрузка и установка",
    "Winget",
    "Интерфейс",
    "О программе",
  ];

  final List<IconData> _sectionIcons = [
    FluentIcons.download,
    FluentIcons.command_prompt,
    FluentIcons.color,
    FluentIcons.info,
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<SettingsProvider>();
    _tempDirController = TextEditingController(
      text: provider.settings.tempDirectory,
    );
  }

  @override
  void dispose() {
    _tempDirController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SettingsProvider>();

    return ContentDialog(
      constraints: const BoxConstraints(maxWidth: 680, maxHeight: 520),
      title: Row(
        children: [
          const Icon(
            FluentIcons.settings,
            color: ObsidianFluxTheme.primary,
            size: 18,
          ),
          const SizedBox(width: 10),
          const Text(
            "Настройки",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: ObsidianFluxTheme.onSurface,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              FluentIcons.chrome_close,
              size: 10,
              color: ObsidianFluxTheme.onSurfaceMuted,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      content: SizedBox(
        width: 660,
        height: 400,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSidebar(),
            Container(width: 1, color: ObsidianFluxTheme.outline),
            Expanded(child: _buildContent(provider)),
          ],
        ),
      ),
      actions: [
        Button(
          child: const Text("Отмена"),
          onPressed: () => Navigator.pop(context),
        ),
        FilledButton(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all(
              ObsidianFluxTheme.primary,
            ),
          ),
          child: const Text("Сохранить"),
          onPressed: () {
            provider.saveSettings();
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  Widget _buildSidebar() {
    return SizedBox(
      width: 180,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: _sectionTitles.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedSection == index;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => setState(() => _selectedSection = index),
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? ObsidianFluxTheme.primary.withOpacity(0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? ObsidianFluxTheme.primary.withOpacity(0.3)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _sectionIcons[index],
                      size: 13,
                      color: isSelected
                          ? ObsidianFluxTheme.primary
                          : ObsidianFluxTheme.onSurfaceMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _sectionTitles[index],
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected
                              ? ObsidianFluxTheme.onSurface
                              : ObsidianFluxTheme.onSurfaceMuted,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(SettingsProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: switch (_selectedSection) {
        0 => _buildDownloadSection(provider),
        1 => _buildWingetSection(provider),
        2 => _buildInterfaceSection(provider),
        3 => _buildAboutSection(),
        _ => const SizedBox.shrink(),
      },
    );
  }

  Widget _buildDownloadSection(SettingsProvider provider) {
    final s = provider.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Загрузка и установка"),
        const SizedBox(height: 16),
        _buildSettingRow(
          "Предпочтительный метод",
          "Какой менеджер пакетов использовать по умолчанию",
          ComboBox<PreferredInstallMethod>(
            value: s.preferredMethod,
            items: const [
              ComboBoxItem(
                value: PreferredInstallMethod.auto,
                child: Text("Авто"),
              ),
              ComboBoxItem(
                value: PreferredInstallMethod.winget,
                child: Text("Winget"),
              ),
              ComboBoxItem(
                value: PreferredInstallMethod.directLink,
                child: Text("Прямая ссылка"),
              ),
            ],
            onChanged: (val) {
              if (val != null) provider.updatePreferredMethod(val);
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildToggleRow(
          "Параллельная установка",
          "Устанавливать несколько приложений одновременно",
          s.parallelInstall,
          (val) => provider.updateParallelInstall(val),
        ),
        if (s.parallelInstall) ...[
          const SizedBox(height: 12),
          _buildSettingRow(
            "Макс. параллельных загрузок",
            "От 1 до 5 одновременных процессов",
            SizedBox(
              width: 160,
              child: Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: s.maxParallelDownloads.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      onChanged: (val) =>
                          provider.updateMaxParallelDownloads(val.toInt()),
                      style: SliderThemeData(
                        activeColor: WidgetStateProperty.all(ObsidianFluxTheme.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "${s.maxParallelDownloads}",
                    style: const TextStyle(
                      color: ObsidianFluxTheme.onSurface,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _buildSettingRow(
          "Временная директория",
          "Куда скачивать инсталляторы перед запуском",
          SizedBox(
            width: 220,
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: TextBox(
                      controller: _tempDirController,
                      placeholder: Directory.systemTemp.path,
                      style: const TextStyle(fontSize: 11),
                      onChanged: (val) => provider.updateTempDirectory(val),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  height: 30,
                  child: Button(
                    child: const Icon(FluentIcons.folder_open, size: 12),
                    onPressed: () => _pickDirectory(provider),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildToggleRow(
          "Автоочистка",
          "Удалять скачанные инсталляторы после установки",
          s.autoCleanup,
          (val) => provider.updateAutoCleanup(val),
        ),
        const SizedBox(height: 16),
        _buildToggleRow(
          "Проверка SHA256",
          "Верификация контрольных сумм перед запуском",
          s.verifySha256,
          (val) => provider.updateVerifySha256(val),
        ),
      ],
    );
  }

  Widget _buildWingetSection(SettingsProvider provider) {
    final s = provider.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Конфигурация Winget"),
        const SizedBox(height: 16),
        _buildSettingRow(
          "Таймаут установки",
          "Максимальное время ожидания одного пакета (сек)",
          SizedBox(
            width: 200,
            child: Row(
              children: [
                Expanded(
                  child: Slider(
                    value: s.wingetTimeoutSeconds.toDouble(),
                    min: 60,
                    max: 600,
                    divisions: 18,
                    onChanged: (val) =>
                        provider.updateWingetTimeout(val.toInt()),
                    style: SliderThemeData(
                      activeColor: WidgetStateProperty.all(ObsidianFluxTheme.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "${s.wingetTimeoutSeconds}с",
                  style: const TextStyle(
                    color: ObsidianFluxTheme.onSurface,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildToggleRow(
          "Обновление источников",
          "Запускать winget source update перед установкой",
          s.wingetAutoUpdateSources,
          (val) => provider.updateWingetAutoUpdateSources(val),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ObsidianFluxTheme.surfaceContainer,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: ObsidianFluxTheme.outline.withOpacity(0.5),
            ),
          ),
          child: Row(
            children: [
              Icon(
                FluentIcons.info,
                size: 14,
                color: ObsidianFluxTheme.primary.withOpacity(0.8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Winget использует флаги --silent, --accept-package-agreements и --accept-source-agreements для тихой установки без подтверждений.",
                  style: TextStyle(
                    color: ObsidianFluxTheme.onSurfaceMuted.withOpacity(0.9),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInterfaceSection(SettingsProvider provider) {
    final s = provider.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Интерфейс"),
        const SizedBox(height: 16),
        _buildSettingRow(
          "Тема оформления",
          "Визуальный стиль приложения",
          ComboBox<String>(
            value: s.theme,
            items: const [
              ComboBoxItem(
                value: "obsidian_flux",
                child: Text("Obsidian Flux"),
              ),
            ],
            onChanged: (val) {
              if (val != null) provider.updateTheme(val);
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingRow(
          "Язык",
          "Язык интерфейса приложения",
          ComboBox<String>(
            value: s.language,
            items: const [
              ComboBoxItem(value: "ru", child: Text("Русский")),
              ComboBoxItem(value: "en", child: Text("English")),
            ],
            onChanged: (val) {
              if (val != null) provider.updateLanguage(val);
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildToggleRow(
          "Лог установки",
          "Показывать детальный лог в реальном времени",
          s.showInstallLog,
          (val) => provider.updateShowInstallLog(val),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("О программе"),
        const SizedBox(height: 20),
        Center(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/icon.png',
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Lumin Tweaker",
                style: TextStyle(
                  color: ObsidianFluxTheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "v0.1.0",
                style: TextStyle(
                  color: ObsidianFluxTheme.onSurfaceMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Мастер автоматической настройки рабочей станции.\nТихая установка софта через Winget и прямые ссылки\nс верификацией SHA256.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ObsidianFluxTheme.onSurfaceMuted.withOpacity(0.9),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: ObsidianFluxTheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: ObsidianFluxTheme.outline.withOpacity(0.5),
                  ),
                ),
                child: Column(
                  children: [
                    _buildInfoLine("Версия", "0.1.0+1"),
                    const SizedBox(height: 6),
                    _buildInfoLine("Платформа", "Windows"),
                    const SizedBox(height: 6),
                    _buildInfoLine("Фреймворк", "Flutter + Fluent UI"),
                    const SizedBox(height: 6),
                    _buildInfoLine("Лицензия", "MIT"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoLine(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              color: ObsidianFluxTheme.onSurfaceMuted,
              fontSize: 11,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: ObsidianFluxTheme.onSurface,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ObsidianFluxTheme.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 1,
          color: ObsidianFluxTheme.outline.withOpacity(0.4),
        ),
      ],
    );
  }

  Widget _buildSettingRow(String title, String subtitle, Widget control) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ObsidianFluxTheme.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: ObsidianFluxTheme.onSurfaceMuted.withOpacity(0.8),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        control,
      ],
    );
  }

  Widget _buildToggleRow(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return _buildSettingRow(
      title,
      subtitle,
      ToggleSwitch(
        checked: value,
        onChanged: onChanged,
        style: ToggleSwitchThemeData(
          checkedDecoration: WidgetStateProperty.all(
            BoxDecoration(
              color: ObsidianFluxTheme.primary,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDirectory(SettingsProvider provider) async {
    try {
      final result = await Process.run('powershell', [
        '-Command',
        '[System.Reflection.Assembly]::LoadWithPartialName("System.Windows.Forms") | Out-Null; '
            '\$dlg = New-Object System.Windows.Forms.FolderBrowserDialog; '
            '\$dlg.Description = "Выберите директорию для временных файлов"; '
            'if (\$dlg.ShowDialog() -eq "OK") { \$dlg.SelectedPath } else { "" }',
      ]);
      final path = result.stdout.toString().trim();
      if (path.isNotEmpty) {
        _tempDirController.text = path;
        provider.updateTempDirectory(path);
      }
    } catch (_) {}
  }
}
