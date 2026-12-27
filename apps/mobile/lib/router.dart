/// 路由（go_router）：首次啟動先進 S01 設定流程，完成後進四頁分頁（ui-spec 導覽結構）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'l10n/generated/app_localizations.dart';
import 'state/settings.dart';
import 'ui/cards_screen.dart';
import 'ui/onboarding_screen.dart';
import 'ui/review_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/translate_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // 只看這一項：其他設定變動時重建路由，會把使用者帶回首頁
  final onboarded = ref.watch(settingsProvider.select((s) => s.onboardingComplete));
  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!onboarded && !onOnboarding) return '/onboarding';
      if (onboarded && onOnboarding) return '/translate';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/translate', builder: (c, s) => const TranslateScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/review', builder: (c, s) => const ReviewScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cards', builder: (c, s) => const CardsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
          ]),
        ],
      ),
    ],
  );
});

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (Icons.translate, l10n.tabTranslate),
      (Icons.replay, l10n.tabReview),
      (Icons.style, l10n.tabCards),
      (Icons.settings, l10n.tabSettings),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final (icon, label) in items)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
