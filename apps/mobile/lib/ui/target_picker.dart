/// 目標語言選擇器（FR-02；FR-03 語系顯示、同語支干擾提示、認知負荷提醒）。
///
/// 首次設定（onboarding）與設定頁調整共用。
library;

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/settings.dart' show kMaxTargets, kMinTargets, targetLangOrderable;
import 'lang_badge.dart';

/// FR-26.AC-2：目前伺服器不支援的目標語言（未記錄能力＝全部支援）
Set<String> unsupportedOf(Set<String>? serverSupported) {
  if (serverSupported == null) return const {};
  return targetLangOrderable.where((t) => !serverSupported.contains(t)).toSet();
}

/// 語支顯示名（tokens 的 family 實為 languages.json 的 branch 值）
String branchLabelOf(String family, {required bool isZh}) => switch (family) {
      'germanic' => isZh ? '日耳曼語' : 'Germanic',
      'romance' => isZh ? '羅曼語' : 'Romance',
      'japonic' => isZh ? '日本語族' : 'Japonic',
      'koreanic' => isZh ? '韓語族' : 'Koreanic',
      'sinitic' => isZh ? '漢語' : 'Sinitic',
      _ => family,
    };

/// 選取集合中同語支（≥2）的組：[(branch, [code...]), ...]
List<(String, List<String>)> sameBranchGroups(Iterable<String> codes) {
  final byBranch = <String, List<String>>{};
  for (final code in codes) {
    final family = langStyleOf(code).family;
    if (family.isEmpty) continue;
    byBranch.putIfAbsent(family, () => []).add(code);
  }
  return [
    for (final e in byBranch.entries)
      if (e.value.length >= 2) (e.key, e.value),
  ];
}

class TargetPicker extends StatelessWidget {
  const TargetPicker({
    super.key,
    required this.nativeLang,
    required this.minLangs,
    required this.maxLangs,
    required this.selected,
    required this.onToggle,
    required this.onFinish,
    required this.finishLabel,
    this.unsupported = const <String>{},
  });

  final String nativeLang;

  /// FR-24.AC-2：A 組 1 種、B 組 2–3 種；未分組預設 2–6
  final int minLangs;
  final int maxLangs;
  final Set<String> selected;
  final void Function(String code) onToggle;
  final VoidCallback onFinish;
  final String finishLabel;

  /// FR-26.AC-2：目前伺服器不支援的語言（選項停用並標示）
  final Set<String> unsupported;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final options = _optionsOf(nativeLang);
    final tooFew = selected.length < minLangs;
    final tooMany = selected.length > maxLangs;
    final defaultBounds = (minLangs, maxLangs) == (kMinTargets, kMaxTargets);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.onboardingTargetsCount(selected.length, maxLangs)),
        if (defaultBounds) ...[
          if (tooFew) Text(l10n.onboardingTargetsTooFew, style: _errorStyle(context)),
          if (tooMany) Text(l10n.onboardingTargetsTooMany, style: _errorStyle(context)),
        ] else if (tooFew || tooMany)
          Text(l10n.onboardingTargetsRange(minLangs, maxLangs), style: _errorStyle(context)),
        // FR-03.AC-2：同語支 ≥2 → 干擾提示（不阻擋）
        for (final (branch, codes) in sameBranchGroups(selected))
          Text(
            l10n.interferenceHint(
              _namesOf(codes, isZh),
              branchLabelOf(branch, isZh: isZh),
            ),
            style: _hintStyle(context),
          ),
        // FR-03.AC-3：>3 種 → 認知負荷提醒（P1 原則）
        if (selected.length > kCognitiveLoadThreshold)
          Text(l10n.cognitiveLoadHint, style: _hintStyle(context)),
        const SizedBox(height: Spacing.sm),
        for (final code in options)
          _LanguageOptionRow(
            code: code,
            name: isZh ? langStyleOf(code).nameZhHant : langStyleOf(code).nameEn,
            family: langStyleOf(code).family,
            selected: selected.contains(code),
            unsupported: unsupported.contains(code),
            // 已選但伺服器不支援 → 仍可取消（否則無法移除、儲存鈕被鎖死）
            onToggle: unsupported.contains(code) && !selected.contains(code)
                ? null
                : () => onToggle(code),
          ),
        const SizedBox(height: Spacing.md),
        FilledButton(
          onPressed: tooFew || tooMany || selected.any(unsupported.contains)
              ? null
              : onFinish,
          child: Text(finishLabel),
        ),
      ],
    );
  }
}

const kCognitiveLoadThreshold = 3; // FR-03.AC-3

List<String> _optionsOf(String nativeLang) => switch (nativeLang) {
      'en' => targetLangOrderable.where((l) => l != 'en').toList(),
      _ => targetLangOrderable,
    };

String _namesOf(List<String> codes, bool isZh) => codes
    .map((c) => isZh ? langStyleOf(c).nameZhHant : langStyleOf(c).nameEn)
    .join(isZh ? '＋' : ' + ');

TextStyle? _errorStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error);

TextStyle? _hintStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .bodySmall
    ?.copyWith(color: Theme.of(context).colorScheme.tertiary);

/// 語言選項列：色條＋代碼徽章＋名稱＋語系標籤（FR-03.AC-1、NFR-12：不可只有顏色）
class _LanguageOptionRow extends StatelessWidget {
  const _LanguageOptionRow({
    required this.code,
    required this.name,
    required this.family,
    required this.selected,
    required this.onToggle,
    this.unsupported = false,
  });

  final String code;
  final String name;
  final String family;
  final bool selected;

  /// FR-26.AC-2：此伺服器不支援 → 停用（onToggle 為 null）＋標示
  final bool unsupported;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final style = langStyleOf(code);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? style.dark : style.light;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Opacity(
      opacity: unsupported ? 0.45 : 1.0,
      child: Padding(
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
                if (unsupported)
                  Text(l10n.serverUnsupported, style: theme.textTheme.labelSmall)
                else if (family.isNotEmpty)
                  Text(family, style: theme.textTheme.labelSmall),
                const SizedBox(width: Spacing.md),
                Icon(selected ? Icons.check_box : Icons.check_box_outline_blank),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
