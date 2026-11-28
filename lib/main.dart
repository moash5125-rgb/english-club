import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rive/rive.dart' show RiveNative;
import 'core/config/supabase_config.dart';
import 'core/theme/app_themes.dart';
import 'data/local/app_database.dart';
import 'data/local/admin_secure_storage.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 0. Initialize Rive Native C++ Renderer (required for ViewModel Enum & WebP assets)
  try {
    await RiveNative.init();
  } catch (e) {
    debugPrint('[Main] RiveNative init note: $e');
  }

  // 1. Initialize SQLite Desktop Support (Windows / Linux / macOS)
  AppDatabase.initializePlatform();

  // 2. Initialize Supabase if environment credentials provided (otherwise remains 100% offline)
  await SupabaseConfig.initializeIfConfigured();

  // 3. Initialize Secure Admin Keyring (with pre-computed PBKDF2 hash, zero plaintext PINs in code)
  await AdminSecureStorage().initializeDefaultAdminIfNeeded();

  // 4. True Fullscreen Immersive Mode on mobile (browsers handle viewport directly)
  if (!kIsWeb) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  runApp(
    const ProviderScope(
      child: EnglishAcademyApp(),
    ),
  );
}

class EnglishAcademyApp extends ConsumerStatefulWidget {
  const EnglishAcademyApp({super.key});

  @override
  ConsumerState<EnglishAcademyApp> createState() => _EnglishAcademyAppState();
}

class _EnglishAcademyAppState extends ConsumerState<EnglishAcademyApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // Re-enforce sticky immersive fullscreen mode whenever app resumes from background
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (!kIsWeb) {
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeThemeTrack = ref.watch(activeThemeTrackProvider);

    ThemeData theme;
    switch (activeThemeTrack) {
      case AppTrackTheme.kidsArcade:
        theme = AppThemes.kidsArcadeTheme;
        break;
      case AppTrackTheme.youthNeon:
        theme = AppThemes.youthNeonTheme;
        break;
      case AppTrackTheme.luxuryEmerald:
        theme = AppThemes.luxuryEmeraldTheme;
        break;
    }

    return MaterialApp(
      title: 'Oxford & Cambridge Salon - English Academy',
      debugShowCheckedModeBanner: false,
      theme: theme,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final clampedScale = mq.textScaler.scale(1.0).clamp(0.85, 1.10);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(clampedScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const LoginScreen(),
    );
  }
}
