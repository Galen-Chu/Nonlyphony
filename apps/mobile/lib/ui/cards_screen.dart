/// S07 句卡庫（FR-17）：本機收藏的句卡清單（drift）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_db.dart' as db;
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/collection.dart';
import 'lang_badge.dart';

class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cards = ref.watch(cardsListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabCards)),
      body: cards.when(
        // 載入用靜態骨架（動畫指示器會讓 pumpAndSettle 測試無法收斂）
        loading: () => ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: List.generate(
            3,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: Spacing.md),
              height: 72,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(Radii.sm),
              ),
            ),
          ),
        ),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return Center(child: Text(l10n.cardsEmpty));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(Spacing.lg),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final card = list[i];
              final style = langStyleOf(card.lang);
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final accent = isDark ? style.dark : style.light;
              return Container(
                margin: const EdgeInsets.only(bottom: Spacing.md),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(width: 4, color: accent),
                  ),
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
                        Localizations.localeOf(context).languageCode == 'zh'
                            ? style.nameZhHant
                            : style.nameEn,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ]),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      card.variantText,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (card.sourceText.isNotEmpty) ...[
                      const SizedBox(height: Spacing.xs),
                      Text(
                        card.sourceText,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

final cardsListProvider = StreamProvider<List<db.Card>>(
  (ref) => ref.watch(appDbProvider).watchActiveCards(),
);
