/// S06 複習（T1.14 到期佇列；T1.15 題型作答；T1.18 延遲測驗入口）。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_db.dart' as db;
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/review.dart';
import '../state/settings.dart';
import 'lang_badge.dart';
import 'review_session_screen.dart';

class _ScreenData {
  const _ScreenData(this.queue, this.delayedDue);

  final List<db.Card> queue;
  final bool delayedDue;
}

Future<_ScreenData> _load(WidgetRef ref) async {
  final engine = ref.read(reviewEngineProvider);
  final queue = await engine.todayQueue();
  final prefs = ref.read(sharedPrefsProvider);
  final days = int.tryParse(prefs.getString('delayed_test_days') ?? '') ?? 0;
  var delayedDue = false;
  if (days > 0) {
    final learned = await engine.learnedCards();
    if (learned.isNotEmpty) {
      // learnedCards 依 updatedAt 升冪；首次學習滿 N 天即符合資格（docs/07）
      delayedDue = DateTime.now().isAfter(learned.first.updatedAt.add(Duration(days: days)));
    }
  }
  return _ScreenData(queue, delayedDue);
}

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabReview)),
      body: FutureBuilder<_ScreenData>(
        future: _load(ref),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox.shrink();
          }
          final data = snapshot.data!;
          if (data.queue.isEmpty && !data.delayedDue) {
            return Center(child: Text(l10n.reviewEmpty));
          }
          return ListView(
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: Spacing.md),
                child: Text(
                  l10n.reviewDueToday(data.queue.length),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              for (final (i, card) in data.queue.indexed)
                _QueueTile(index: i, card: card),
              if (data.queue.isNotEmpty)
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ReviewSessionScreen(),
                    ),
                  ),
                  child: Text(l10n.startReview),
                ),
              // T1.18：延遲測驗（FR-19.AC-5 只用看母語說目標語）
              if (data.delayedDue)
                Padding(
                  padding: const EdgeInsets.only(top: Spacing.sm),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.quiz_outlined),
                    label: Text(l10n.startDelayedTest),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ReviewSessionScreen(delayed: true),
                      ),
                    ),
                  ),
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
