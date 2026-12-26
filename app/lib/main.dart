import 'package:material_ui/material_ui.dart';
import 'core/services/api_client.dart';
import 'core/state/compare.dart';
import 'core/state/favorites.dart';
import 'core/state/session.dart';
import 'core/state/settings.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/splash/splash_screen.dart';

final _navigatorKey = GlobalKey<NavigatorState>();
final _messengerKey = GlobalKey<ScaffoldMessengerState>();
bool _handlingExpiry = false;

/// وقتی نشست تمام شده باشد: خروج و برگشت به صفحه‌ی ورود با پیام.
Future<void> _handleSessionExpired() async {
  if (_handlingExpiry) return;
  _handlingExpiry = true;
  try {
    await Session.logout();
    Favorites.ids.value = <String>{};
    Compare.clear();
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
    _messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('نشست شما تمام شد، دوباره وارد شوید')),
    );
  } finally {
    _handlingExpiry = false;
  }
}

void main() {
  ApiClient.onUnauthorized = _handleSessionExpired;
  runApp(const YarKharidApp());
}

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
          navigatorKey: _navigatorKey,
          scaffoldMessengerKey: _messengerKey,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          locale: const Locale('fa'),
          supportedLocales: const [Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            return Stack(
              children: [
                ?child,
                ValueListenableBuilder<bool>(
                  valueListenable: ApiClient.waking,
                  builder: (context, waking, _) {
                    if (!waking) return const SizedBox.shrink();
                    return const _WakingBanner();
                  },
                ),
              ],
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}

/// نوار بالای صفحه وقتی سرور رایگان در حال بیدار شدن است.
class _WakingBanner extends StatelessWidget {
  const _WakingBanner();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: Material(
        color: AppColors.darkGreen,
        child: SafeArea(
          bottom: false,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.gold,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'سرور در حال بیدار شدن است، تا یک دقیقه صبر کن...',
                    style: TextStyle(color: AppColors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}