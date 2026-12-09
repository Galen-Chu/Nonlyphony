/// S01 首次設定：母語 → 研究參與 → 目標語言（順序依 ui-spec.md；FR-02、FR-24）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/settings.dart';
import 'lang_badge.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _nativeLang = 'zh-Hant'; // FR-02.AC-1 由裝置語言預選（main 的 locale 解析）
  bool _research = false;
  final Set<String> _targets = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_step == 0 && _nativeLang == 'zh-Hant') {
      final device = Localizations.localeOf(context);
      if (device.languageCode != 'zh') _nativeLang = 'en'; // 其他 → en
    }
  }

  void _next() => setState(() => _step += 1);

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).completeOnboarding(
          nativeLang: _nativeLang,
          targets: _targets.toList(),
          researchConsent: _research,
        );
    if (mounted) context.go('/translate');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: Stepper(
          currentStep: _step,
          controlsBuilder: (context, details) => const SizedBox.shrink(),
          steps: [
            Step(
              title: Text(l10n.onboardingNativeTitle),
              subtitle: Text(l10n.onboardingNativeSubtitle),
              isActive: _step >= 0,
              state: _step > 0 ? StepState.complete : StepState.indexed,
              content: Column(
                children: [
                  for (final (code, label) in [
                    ('zh-Hant', l10n.nativeLangZhHant),
                    ('en', l10n.nativeLangEn),
                  ])
                    RadioListTile<String>(
                      value: code,
                      groupValue: _nativeLang,
                      onChanged: (v) => setState(() => _nativeLang = v!),
                      title: Text(label),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(onPressed: _next, child: const Text('→')),
                  ),
                ],
              ),
            ),
            Step(
              title: Text(l10n.onboardingConsentTitle),
              isActive: _step >= 1,
              state: _step > 1 ? StepState.complete : StepState.indexed,
              content: Column(
                children: [
                  Text(l10n.onboardingConsentBody),
                  const SizedBox(height: Spacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          _research = false;
                          _next();
                        },
                        child: Text(l10n.onboardingConsentSkip),
                      ),
                      const SizedBox(width: Spacing.sm),
                      FilledButton(
                        onPressed: () {
                          _research = true;
                          _next();
                        },
                        child: Text(l10n.onboardingConsentAgree),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Step(
              title: Text(l10n.onboardingTargetsTitle),
              isActive: _step >= 2,
              content: _TargetPicker(
                nativeLang: _nativeLang,
                selected: _targets,
                onToggle: (code) => setState(() {
                  if (_targets.contains(code)) {
                    _targets.remove(code);
                  } else {
                    _targets.add(code);
                  }
                }),
                onFinish: _finish,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetPicker extends StatelessWidget {
  const _TargetPicker({
    required this.nativeLang,
    required this.selected,
    required this.onToggle,
    required this.onFinish,
  });

  final String nativeLang;
  final Set<String> selected;
  final void Function(String code) onToggle;
  final Future<void> Function() onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final options = AppSettings().copyWith(nativeLang: nativeLang).selectableTargets();
    final tooFew = selected.length < kMinTargets;
    final tooMany = selected.length > kMaxTargets;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.onboardingTargetsCount(selected.length, kMaxTargets)),
        if (tooFew) Text(l10n.onboardingTargetsTooFew, style: errorStyle(context)),
        if (tooMany) Text(l10n.onboardingTargetsTooMany, style: errorStyle(context)),
        const SizedBox(height: Spacing.sm),
        for (final code in options)
          _LanguageOptionRow(
            code: code,
            name: isZh ? langStyleOf(code).nameZhHant : langStyleOf(code).nameEn,
            family: langStyleOf(code).family,
            selected: selected.contains(code),
            onToggle: () => onToggle(code),
          ),
        const SizedBox(height: Spacing.md),
        FilledButton(
          onPressed: tooFew || tooMany ? null : () => onFinish(),
          child: Text(l10n.onboardingStart),
        ),
      ],
    );
  }

  TextStyle? errorStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error);
}

/// 語言選項列：色條＋代碼徽章＋名稱＋語系標籤（FR-03.AC-1、NFR-12：不可只有顏色）
class _LanguageOptionRow extends StatelessWidget {
  const _LanguageOptionRow({
    required this.code,
    required this.name,
    required this.family,
    required this.selected,
    required this.onToggle,
  });

  final String code;
  final String name;
  final String family;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final style = langStyleOf(code);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? style.dark : style.light;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: InkWell(
        onTap: onToggle,
        child: Container(
          constraints: const BoxConstraints(minHeight: LanguageCardMetrics.minTouchTarget),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(width: LanguageCardMetrics.accentBarWidth, color: accent)),
            borderRadius: BorderRadius.circular(Radii.sm),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: LanguageCardMetrics.padding,
            vertical: Spacing.sm,
          ),
          child: Row(
            children: [
              LangBadge(style: style),
              const SizedBox(width: Spacing.md),
              Expanded(child: Text(name)),
              if (family.isNotEmpty)
                Text(family, style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(width: Spacing.md),
              Icon(selected ? Icons.check_box : Icons.check_box_outline_blank),
            ],
          ),
        ),
      ),
    );
  }
}
