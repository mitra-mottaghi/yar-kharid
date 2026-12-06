import 'package:material_ui/material_ui.dart';
import 'core/state/settings.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

void main() => runApp(const YarKharidApp());

class YarKharidApp extends StatelessWidget {
  const YarKharidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: Settings.themeMode,
      builder: (context, mode, child) {
        return MaterialApp(
          title: 'یار خرید',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          locale: const Locale('fa'),
          supportedLocales: const [Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const SplashScreen(),
        );
      },
    );
  }
}