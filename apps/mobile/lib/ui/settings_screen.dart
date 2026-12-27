/// S09 設定（FR-02 修改、NFR-09 隱私、外觀＝深色模式）；
/// 切換伺服器（T2.13、FR-26）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_info.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/data_deletion.dart';
import '../state/reminders.dart';
import '../state/session.dart';
import '../state/settings.dart';
import '../state/sync.dart';
import 'lang_badge.dart';
import 'server_setup.dart';
import 'stats_screen.dart';
import 'target_picker.dart';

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
          // T2.11（FR-22）：學習統計（S08，僅本機資料）
          ListTile(
            title: Text(l10n.settingsStats),
            trailing: const Icon(Icons.insights_outlined),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const StatsScreen()),
            ),
          ),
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
            // FR-02.AC-4：設定頁可修改目標語言（之後的翻譯立即套用）
            trailing: IconButton(
              tooltip: l10n.settingsTargetsEdit,
              icon: const Icon(Icons.tune),
              onPressed: () => _editTargets(context, ref, settings),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.settingsShowIpa),
            value: settings.showIpa,
            onChanged: notifier.setShowIpa,
          ),
          SwitchListTile(
            title: Text(l10n.settingsReminder),
            subtitle: Text(l10n.reminderHint),
            value: settings.reminderEnabled,
            onChanged: (value) => _setReminder(context, ref, value),
          ),
          if (settings.reminderEnabled)
            ListTile(
              title: Text(l10n.reminderTime),
              trailing: Text(_timeOf(settings.reminderMinute).format(context)),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _timeOf(settings.reminderMinute),
                );
                if (picked != null) {
                  await notifier.setReminderMinute(picked.hour * 60 + picked.minute);
                }
              },
            ),
          _header(context, l10n.settingsServer),
          // FR-26.AC-1：輸入自架網址 → 驗證 → 切換（本機句卡保留，AC-3）
          ListTile(
            title: Text(l10n.serverSwitch),
            subtitle: Text(currentServerLabel(l10n, ref)),
            trailing: const Icon(Icons.dns_outlined),
            onTap: () => showServerDialog(context),
          ),
          _header(context, l10n.settingsAppearance),
          RadioGroup<ThemeMode>(
            groupValue: settings.themeMode,
            onChanged: (m) => notifier.setThemeMode(m!),
            child: Column(
              children: [
                for (final (mode, label) in [
                  (ThemeMode.system, l10n.darkModeSystem),
                  (ThemeMode.light, l10n.darkModeLight),
                  (ThemeMode.dark, l10n.darkModeDark),
                ])
                  RadioListTile(value: mode, title: Text(label)),
              ],
            ),
          ),
          _header(context, l10n.settingsPrivacy),
          // NFR-09：錄音一律評分後刪除，不提供保存選項（keep_recordings 已自契約移除）
          SwitchListTile(
            title: Text(l10n.settingsResearch),
            value: settings.researchConsent,
            onChanged: (value) async {
              final sync = ref.read(syncServiceProvider);
              await notifier.setResearchConsent(value);
              await sync.pushConsent();
            },
          ),
          ListTile(
            title: Text(l10n.settingsDeleteLocalData),
            subtitle: Text(l10n.deleteLocalSubtitle),
            trailing: const Icon(Icons.delete_outline),
            onTap: () => _confirmDelete(
              context,
              title: l10n.settingsDeleteLocalData,
              body: l10n.deleteLocalConfirm,
              done: l10n.deleteLocalDone,
              failed: l10n.deleteLocalFailed,
              action: ref.read(dataDeletionProvider).clearLocal,
            ),
          ),
          if (ref.watch(serverConfiguredProvider))
            ListTile(
              title: Text(l10n.settingsDeleteServerData),
              subtitle: Text(currentServerLabel(l10n, ref)),
              trailing: const Icon(Icons.cloud_off_outlined),
              onTap: () => _confirmDelete(
                context,
                title: l10n.settingsDeleteServerData,
                body: l10n.deleteServerConfirm,
                done: l10n.deleteServerDone,
                failed: l10n.deleteServerFailed,
                action: ref.read(dataDeletionProvider).deleteFromServer,
              ),
            ),
          _header(context, l10n.settingsAbout),
          const ListTile(title: Text('Nonlyphony 不只譯'), subtitle: Text('v$kAppVersion')),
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

  TimeOfDay _timeOf(int minute) => TimeOfDay(hour: minute ~/ 60, minute: minute % 60);

  /// 系統未允許通知時維持關閉，並告知去哪裡開啟
  Future<void> _setReminder(BuildContext context, WidgetRef ref, bool value) async {
    final messenger = ScaffoldMessenger.of(context);
    final denied = AppLocalizations.of(context).reminderDenied;
    final notifier = ref.read(settingsProvider.notifier);
    if (value) {
      var granted = false;
      try {
        granted = await ref.read(reminderNotificationsProvider).requestPermission();
      } on Exception {
        // 平台不支援：與未允許相同處理
      }
      if (!granted) {
        messenger.showSnackBar(SnackBar(content: Text(denied)));
        return;
      }
    }
    await notifier.setReminderEnabled(value);
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.xl, Spacing.lg, Spacing.xs),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );

  /// 刪除無法復原：先確認，再以 SnackBar 告知結果
  Future<void> _confirmDelete(
    BuildContext context, {
    required String title,
    required String body,
    required String done,
    required String failed,
    required Future<void> Function() action,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteConfirmButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    String message;
    try {
      await action();
      message = done;
    } on Exception {
      message = failed;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// FR-02.AC-4：底部面板重選目標語言（2–6）；儲存後立即套用於之後的翻譯
  Future<void> _editTargets(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final working = {...settings.targets};
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsTargetsEditorTitle,
                    style: Theme.of(sheetContext).textTheme.titleMedium),
                const SizedBox(height: Spacing.md),
                TargetPicker(
                  nativeLang: settings.nativeLang,
                  minLangs: kMinTargets,
                  maxLangs: kMaxTargets,
                  selected: working,
                  unsupported: unsupportedOf(ref.watch(serverTargetLanguagesProvider)),
                  onToggle: (code) => setSheetState(() {
                    if (working.contains(code)) {
                      working.remove(code);
                    } else {
                      working.add(code);
                    }
                  }),
                  onFinish: () {
                    // 順序維持原有在前、新增在後（顯示與播放順序）
                    final ordered = [
                      ...settings.targets.where(working.contains),
                      ...working.where((c) => !settings.targets.contains(c)),
                    ];
                    ref.read(settingsProvider.notifier).setTargets(ordered);
                    Navigator.of(sheetContext).pop();
                  },
                  finishLabel: l10n.saveButton,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
