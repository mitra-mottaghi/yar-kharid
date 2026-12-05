import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';

void main() => runApp(const YarKharidApp());

class YarKharidApp extends StatelessWidget {
  const YarKharidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'یار خرید',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const Scaffold(
        body: Center(
          child: Text('یار خرید', style: TextStyle(fontSize: 28)),
        ),
      ),
    );
  }
}
