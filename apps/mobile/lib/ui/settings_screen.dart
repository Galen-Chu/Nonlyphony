/// S09 設定（FR-02 修改、NFR-09 隱私、外觀＝深色模式）；
/// 切換伺服器（T2.13、FR-26）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/session.dart';
import '../state/settings.dart';
import 'lang_badge.dart';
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
          _header(context, l10n.settingsServer),
          // FR-26.AC-1：輸入自架網址 → 驗證 → 切換（本機句卡保留，AC-3）
          ListTile(
            title: Text(l10n.serverSwitch),
            subtitle: Text('${l10n.serverCurrent}: ${ref.watch(apiBaseUrlProvider)}'),
            trailing: const Icon(Icons.dns_outlined),
            onTap: () => _switchServer(context, ref),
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

  /// FR-26.AC-1：驗證候選伺服器 → 成功切換；失敗保留原設定並顯示錯誤
  Future<void> _switchServer(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _SwitchServerDialog(scaffoldContext: context),
    );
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

/// FR-26.AC-1 的切換對話框（自管 TextEditingController 生命週期）
class _SwitchServerDialog extends ConsumerStatefulWidget {
  const _SwitchServerDialog({required this.scaffoldContext});

  final BuildContext scaffoldContext; // SnackBar 用（對話框關閉後仍有效）

  @override
  ConsumerState<_SwitchServerDialog> createState() => _SwitchServerDialogState();
}

class _SwitchServerDialogState extends ConsumerState<_SwitchServerDialog> {
  final _controller = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _validate() async {
    final l10n = AppLocalizations.of(context);
    var url = _controller.text.trim();
    if (url.isNotEmpty && !url.endsWith('/v1')) url = '$url/v1';
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final info = await ref.read(serverProbeProvider)(url);
      await ref.read(serverSwitchProvider).apply(url, info);
      if (!mounted || !widget.scaffoldContext.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(widget.scaffoldContext).showSnackBar(
        SnackBar(content: Text(l10n.serverSwitched(info.name ?? url))),
      );
    } on Exception {
      // AC-1：驗證失敗保留原設定
      if (!mounted) return;
      setState(() {
        _checking = false;
        _error = l10n.serverValidateFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.serverSwitch),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${l10n.serverCurrent}: ${ref.watch(apiBaseUrlProvider)}'),
          const SizedBox(height: Spacing.md),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: l10n.serverUrlHint,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.sm),
              child: Text(
                _error!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _checking ? null : _validate,
          child: Text(_checking ? l10n.phrasebookLoading : l10n.serverValidate),
        ),
      ],
    );
  }
}
