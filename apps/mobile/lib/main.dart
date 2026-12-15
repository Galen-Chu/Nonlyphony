import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'audio/local_audio.dart';
import 'db/app_db.dart';
import 'l10n/generated/app_localizations.dart';
import 'router.dart';
import 'state/collection.dart';
import 'state/settings.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = await AppDb.open();
  // T2.15：離線音檔快取目錄（應用程式支援目錄，解除安裝時一併移除）
  final supportDir = await getApplicationSupportDirectory();
  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        appDbProvider.overrideWithValue(db),
        localAudioProvider.overrideWithValue(LocalAudioStore(supportDir)),
      ],
      child: const NonlyphonyApp(),
    ),
  );
}

class NonlyphonyApp extends ConsumerWidget {
  const NonlyphonyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localeResolutionCallback: (locale, supported) {
        if (locale == null) return const Locale('en');
        // zh-*（含 zh-Hant）→ zh；其餘退回 en（介面語言僅 zh-Hant 與 en）
        if (locale.languageCode == 'zh') return const Locale('zh');
        for (final supportedLocale in supported) {
          if (supportedLocale.languageCode == locale.languageCode) return supportedLocale;
        }
        return const Locale('en');
      },
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: settings.themeMode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
