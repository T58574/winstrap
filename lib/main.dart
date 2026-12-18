import 'dart:ui';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:provider/provider.dart';
import 'features/setup/presentation/providers/setup_provider.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'features/setup/presentation/screens/main_screen.dart';
import 'core/theme/theme.dart';
import 'core/config/logger_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LoggerService.initialize();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    LoggerService.logError(details.exception, details.stack);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    LoggerService.logError(error, stack);
    return true;
  };

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SetupProvider()),
        ChangeNotifierProvider(
          create: (_) {
            final provider = SettingsProvider();
            provider.loadSettings();
            return provider;
          },
        ),
      ],
      child: FluentApp(
        title: 'lumin tweaker',
        themeMode: ThemeMode.dark,
        darkTheme: ObsidianFluxTheme.darkTheme,
        home: const MainScreen(),
      ),
    );
  }
}

