/// S08 學習統計（T2.11、FR-22）：依語言顯示句數、近 30 天正確率、
/// 發音等級分布、混淆錯誤次數——只以本機資料計算（AC-2）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/stats.dart';
import 'lang_badge.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsStats)),
      body: FutureBuilder<List<LangStats>>(
        future: ref.watch(statsServiceProvider).byLanguage(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox.shrink();
          }
          final stats = snapshot.data ?? const <LangStats>[];
          if (stats.isEmpty) {
            return Center(child: Text(l10n.statsNoData));
          }
          return ListView(
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              for (final s in stats)
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.md),
                  child: _LangStatsCard(stats: s),
                ),
              // FR-22.AC-2：本機資料聲明
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Text(
                  l10n.statsLocalOnly,
                  style: theme.textTheme.labelSmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LangStatsCard extends StatelessWidget {
  const _LangStatsCard({required this.stats});

  final LangStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final style = langStyleOf(stats.lang);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? style.dark : style.light;
    final rate = stats.recallRate30d;
    String gradeLabel(String g) => switch (g) {
          'great' => l10n.gradeGreat,
          'good' => l10n.gradeGood,
          _ => l10n.gradeTryAgain,
        };
    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(width: 4, color: accent)),
        borderRadius: BorderRadius.circular(Radii.sm),
        color: isDark ? const Color(0xFF1A1D23) : const Color(0xFFF6F7F9),
      ),
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            LangBadge(style: style),
            const SizedBox(width: Spacing.sm),
            Text(
              isZh ? style.nameZhHant : style.nameEn,
              style: theme.textTheme.titleSmall,
            ),
          ]),
          const SizedBox(height: Spacing.xs),
          Text('${l10n.statsLearned}: ${stats.learnedCount}'),
          Text(
            '${l10n.statsRecall30d}: ${rate == null ? '—' : '${(rate * 100).toStringAsFixed(0)}%'}'
            '（${stats.reviewCorrect30d}/${stats.reviewTotal30d}）',
          ),
          Text(
            '${l10n.statsPronunciationDist}: '
            '${gradeLabel('great')} ${stats.pronunciationGrades['great'] ?? 0} · '
            '${gradeLabel('good')} ${stats.pronunciationGrades['good'] ?? 0} · '
            '${gradeLabel('try_again')} ${stats.pronunciationGrades['try_again'] ?? 0}',
          ),
          Text('${l10n.statsConfusionErrors}: ${stats.confusionErrors}'),
        ],
      ),
    );
  }
}
