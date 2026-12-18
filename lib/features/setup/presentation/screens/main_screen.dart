import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import '../providers/setup_provider.dart';
import '../widgets/app_card.dart';
import '../../data/models/app_model.dart';
import '../../../../core/theme/theme.dart';
import '../../../settings/presentation/widgets/settings_dialog.dart';
import '../../../settings/presentation/providers/settings_provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedCategoryIndex = 0;
  String _searchQuery = "";
  final _searchController = TextEditingController();

  final List<String> _categories = [
    "development",
    "ai",
    "open_source",
    "utilities",
  ];

  final List<String> _categoryTitles = [
    "Разработка",
    "Интеллект",
    "Open Source",
    "Утилиты",
  ];

  final List<IconData> _categoryIcons = [
    FluentIcons.code,
    FluentIcons.sync,
    FluentIcons.globe,
    FluentIcons.developer_tools,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SetupProvider>().loadApps();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = FluentTheme.of(context);
    final provider = context.watch<SetupProvider>();

    final filteredApps = provider.apps.where((app) {
      final matchesSearch =
          app.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          app.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          app.tags.any(
            (t) => t.toLowerCase().contains(_searchQuery.toLowerCase()),
          );

      final currentCategory = _categories[_selectedCategoryIndex];
      final matchesCategory = app.category == currentCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    final Map<String, List<AppModel>> groupedApps = {};
    for (final app in filteredApps) {
      groupedApps.putIfAbsent(app.group, () => []).add(app);
    }

    final List<String> groupOrder = [
      "IDE",
      "Языки программирования",
      "Инструменты разработки",
      "Системы контроля версий",
      "AI Ассистенты",
      "CLI Инструменты",
      "Awesome подборки",
      "Офисные пакеты",
      "Архиваторы",
      "Браузеры",
      "Мессенджеры",
      "Скачивание файлов",
      "Мультимедиа",
      "Системные утилиты",
      "Игры",
      "Прочее",
    ];

    final sortedGroups = groupedApps.keys.toList()
      ..sort((a, b) {
        final indexA = groupOrder.indexOf(a);
        final indexB = groupOrder.indexOf(b);
        if (indexA != -1 && indexB != -1) {
          return indexA.compareTo(indexB);
        }
        if (indexA != -1) return -1;
        if (indexB != -1) return 1;
        return a.compareTo(b);
      });

    return ScaffoldPage(
      header: _buildTopNavigationBar(context),
      content: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background.png'),
            fit: BoxFit.cover,
            opacity: 0.15,
          ),
          color: ObsidianFluxTheme.background,
        ),
        child: Column(
          children: [
            Expanded(
              child: provider.isLoading
                  ? const Center(
                      child: ProgressRing(
                        activeColor: ObsidianFluxTheme.primary,
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40.0,
                        vertical: 24.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSubHeader(theme),
                          const SizedBox(height: 24.0),
                          if (filteredApps.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 80.0),
                                child: Text(
                                  "нет приложений, соответствующих фильтрам",
                                  style: TextStyle(
                                    color: ObsidianFluxTheme.onSurfaceMuted
                                        .withOpacity(0.8),
                                    fontSize: 13.0,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                            )
                          else
                            ...sortedGroups.map((groupName) {
                              final groupItems = groupedApps[groupName]!;
                              return _buildGroupSection(
                                theme,
                                groupName,
                                groupItems,
                              );
                            }),
                        ],
                      ),
                    ),
            ),
            _buildBottomControlBar(context, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildTopNavigationBar(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      decoration: const BoxDecoration(
        color: ObsidianFluxTheme.surface,
        border: Border(
          bottom: BorderSide(color: ObsidianFluxTheme.outline, width: 1.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6.0),
                child: Image.asset(
                  'assets/icon.png',
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "lumin tweaker",
                    style: TextStyle(
                      color: ObsidianFluxTheme.onSurface,
                      fontSize: 15.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "мастер настройки",
                    style: TextStyle(
                      color: ObsidianFluxTheme.onSurfaceMuted.withOpacity(0.8),
                      fontSize: 10.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: List.generate(_categories.length, (index) {
              final isSelected = _selectedCategoryIndex == index;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCategoryIndex = index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? ObsidianFluxTheme.primary.withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6.0),
                      border: Border.all(
                        color: isSelected
                            ? ObsidianFluxTheme.primary.withOpacity(0.4)
                            : Colors.transparent,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _categoryIcons[index],
                          color: isSelected
                              ? ObsidianFluxTheme.primary
                              : ObsidianFluxTheme.onSurfaceMuted,
                          size: 12,
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          _categoryTitles[index],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : ObsidianFluxTheme.onSurfaceMuted,
                            fontSize: 12.0,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          Row(
            children: [
              SizedBox(
                width: 180,
                height: 32,
                child: TextBox(
                  controller: _searchController,
                  placeholder: "Поиск компонентов...",
                  onChanged: (val) => setState(() => _searchQuery = val),
                  suffix: IconButton(
                    icon: const Icon(FluentIcons.clear, size: 10),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = "");
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: SizedBox(
                  height: 32,
                  child: Button(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        ObsidianFluxTheme.surface,
                      ),
                      foregroundColor: WidgetStateProperty.all(
                        ObsidianFluxTheme.onSurface,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(FluentIcons.settings, size: 12),
                        SizedBox(width: 6),
                        Text(
                          "Настройки",
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => const SettingsDialog(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubHeader(FluentThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Выберите компоненты",
          style: TextStyle(
            color: Color(0xFFFF9D00),
            fontSize: 11.0,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6.0),
        SizedBox(
          width: 640,
          child: Text(
            "Настройте среду разработки, выбрав основные движки и редакторы, необходимые для вашего рабочего процесса. Lumina автоматически обработает конфигурации путей и переменные среды.",
            style: TextStyle(
              color: ObsidianFluxTheme.onSurfaceMuted.withOpacity(0.8),
              fontSize: 12.0,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupSection(
    FluentThemeData theme,
    String groupName,
    List<AppModel> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28.0),
        Text(
          groupName,
          style: const TextStyle(
            color: ObsidianFluxTheme.onSurface,
            fontSize: 15.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6.0),
        Container(
          height: 1.0,
          color: ObsidianFluxTheme.outline.withOpacity(0.5),
        ),
        const SizedBox(height: 16.0),
        Wrap(
          spacing: 16.0,
          runSpacing: 16.0,
          children: items.map((app) {
            return AppCard(
              app: app,
              onTap: () =>
                  context.read<SetupProvider>().toggleAppSelection(app.id),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBottomControlBar(BuildContext context, SetupProvider provider) {
    final theme = FluentTheme.of(context);
    final selectedCount = provider.selectedApps.length;

    if (selectedCount == 0 && !provider.isInstalling) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      decoration: const BoxDecoration(
        color: ObsidianFluxTheme.surface,
        border: Border(
          top: BorderSide(color: ObsidianFluxTheme.outline, width: 1.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (provider.isInstalling) ...[
                  Text(
                    provider.currentStep,
                    style: theme.typography.body!.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.0,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  if (provider.logs.isNotEmpty)
                    Text(
                      provider.logs.last,
                      style: theme.typography.caption!.copyWith(
                        color: ObsidianFluxTheme.onSurfaceMuted,
                        fontFamily: 'Geist',
                        fontSize: 10.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ] else ...[
                  Text(
                    "Выбрано $selectedCount элементов",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 24.0),
          if (provider.isInstalling)
            const ProgressRing(activeColor: ObsidianFluxTheme.primary)
          else
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: FilledButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    ObsidianFluxTheme.primary,
                  ),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0),
                    ),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Row(
                    children: [
                      Icon(FluentIcons.download, size: 12),
                      SizedBox(width: 8),
                      Text(
                        "Установить",
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                onPressed: () {
                  final settingsProvider = context.read<SettingsProvider>();
                  provider.applySettings(settingsProvider.settings);
                  provider.startInstallation();
                },
              ),
            ),
        ],
      ),
    );
  }

}
