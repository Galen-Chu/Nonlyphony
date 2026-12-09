/// S09 設定（FR-02 修改、NFR-09 隱私、外觀＝深色模式）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/settings.dart';
import 'lang_badge.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabSettings)),
      body: ListView(
        children: [
          _header(context, l10n.settingsLearning),
          ListTile(
            title: Text(l10n.settingsNativeLang),
            trailing: Text(
              settings.nativeLang == 'zh-Hant' ? l10n.nativeLangZhHant : l10n.nativeLangEn,
            ),
          ),
          ListTile(
            title: Text(l10n.settingsTargets),
            subtitle: Wrap(
              spacing: Spacing.sm,
              children: [
                for (final code in settings.targets) LangBadge(style: langStyleOf(code)),
              ],
            ),
          ),
          SwitchListTile(
            title: Text(l10n.settingsShowIpa),
            value: settings.showIpa,
            onChanged: notifier.setShowIpa,
          ),
          _header(context, l10n.settingsAppearance),
          for (final (mode, label) in [
            (ThemeMode.system, l10n.darkModeSystem),
            (ThemeMode.light, l10n.darkModeLight),
            (ThemeMode.dark, l10n.darkModeDark),
          ])
            RadioListTile(
              value: mode,
              groupValue: settings.themeMode,
              onChanged: (m) => notifier.setThemeMode(m!),
              title: Text(label),
            ),
          _header(context, l10n.settingsPrivacy),
          SwitchListTile(
            title: Text(l10n.settingsKeepRecordings),
            subtitle: Text(l10n.machineGeneratedNotice),
            value: settings.keepRecordings,
            onChanged: notifier.setKeepRecordings,
          ),
          SwitchListTile(
            title: Text(l10n.settingsResearch),
            value: settings.researchConsent,
            onChanged: notifier.setResearchConsent,
          ),
          _header(context, l10n.settingsAbout),
          const ListTile(title: Text('Nonlyphony 不只譯'), subtitle: Text('v0.1.0 (phase 0)')),
          ListTile(
            title: Text(l10n.settingsLicenses),
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationLegalese: 'MIT',
            ),
          ),
          if (!isZh) const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.xl, Spacing.lg, Spacing.xs),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}
