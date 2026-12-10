/// S06 複習（T1.14 到期佇列；T1.15 題型作答）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_db.dart' as db;
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/review.dart';
import 'lang_badge.dart';
import 'review_session_screen.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabReview)),
      body: FutureBuilder<List<db.Card>>(
        future: ref.watch(reviewEngineProvider).todayQueue(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox.shrink();
          }
          final queue = snapshot.data!;
          if (queue.isEmpty) {
            return Center(child: Text(l10n.reviewEmpty));
          }
          return ListView(
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: Spacing.md),
                child: Text(
                  l10n.reviewDueToday(queue.length),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              for (final (i, card) in queue.indexed)
                _QueueTile(index: i, card: card),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ReviewSessionScreen(),
                  ),
                ),
                child: Text(l10n.startReview),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({required this.index, required this.card});

  final int index;
  final db.Card card;

  @override
  Widget build(BuildContext context) {
    final style = langStyleOf(card.lang);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? style.dark : style.light;
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.md),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(width: 4, color: accent)),
        borderRadius: BorderRadius.circular(Radii.sm),
        color: isDark ? const Color(0xFF1A1D23) : const Color(0xFFF6F7F9),
      ),
      padding: const EdgeInsets.all(Spacing.md),
      child: Row(
        children: [
          Text('${index + 1}', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(width: Spacing.sm),
          LangBadge(style: style),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(
              card.variantText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
