/// S07 句卡庫（FR-17）：本機收藏的句卡清單（drift）；
/// 官方主題句庫分頁（T2.09、FR-20）：依主題瀏覽、一鍵收藏、已校對標示。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import '../db/app_db.dart' as db;
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/collection.dart';
import '../state/session.dart';
import '../state/settings.dart';
import 'lang_badge.dart';
import 'language_card.dart';

class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  int _tab = 0; // 0＝我的收藏（FR-17）；1＝官方句庫（FR-20）

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabCards)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.lg, 0),
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 0, label: Text(l10n.cardsTabMine)),
                ButtonSegment(value: 1, label: Text(l10n.cardsTabPhrasebook)),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
          ),
          Expanded(child: _tab == 0 ? const _MyCardsList() : const _PhrasebookList()),
        ],
      ),
    );
  }
}

class _MyCardsList extends ConsumerWidget {
  const _MyCardsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cards = ref.watch(cardsListProvider);
    return cards.when(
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
    );
  }
}

class _PhrasebookList extends ConsumerStatefulWidget {
  const _PhrasebookList();

  @override
  ConsumerState<_PhrasebookList> createState() => _PhrasebookListState();
}

class _PhrasebookListState extends ConsumerState<_PhrasebookList> {
  String? _topic; // null＝全部
  List<PhrasebookEntry>? _entries;
  String? _error;
  final _collecting = <String>{};
  final _collectedPhrases = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _entries = null;
    });
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final targets = ref.read(settingsProvider).targets;
      final entries = await api.getPhrasebook(topic: _topic, langs: targets, token: token);
      if (mounted) setState(() => _entries = entries);
    } on Exception {
      if (mounted) setState(() => _error = 'load failed');
    }
  }

  /// FR-20.AC-1：一鍵加入收藏——既有（已校對）譯文直接收藏，
  /// 缺少的目標語言以翻譯補齊（AC-2：取用人工校對版本優先）。
  Future<void> _collect(PhrasebookEntry entry) async {
    if (_collecting.contains(entry.phraseId)) return;
    setState(() => _collecting.add(entry.phraseId));
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final settings = ref.read(settingsProvider);
      final targets = settings.targets;
      final views = <VariantView>[
        for (final v in entry.variants)
          if (targets.contains(v.lang))
            VariantView(
              lang: v.lang,
              variantId: v.variantId,
              phraseId: v.phraseId,
              text: v.text,
              romanization: v.romanization,
            ),
      ];
      final have = views.map((v) => v.lang).toSet();
      final missing = targets.where((t) => !have.contains(t)).toList();
      if (missing.isNotEmpty) {
        await for (final ev in api.translate(
          TranslateRequest(
            text: entry.sourceText,
            targets: missing,
            sourceLang: settings.nativeLang,
          ),
          token: token,
        )) {
          if (ev.event == 'variant') {
            views.add(_viewFromEvent(ev));
          }
        }
      }
      await ref.read(cardCollectionProvider).collectAll(views, entry.sourceText);
      if (mounted) {
        setState(() => _collectedPhrases.add(entry.phraseId));
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).collectFailed)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _collecting.remove(entry.phraseId));
      }
    }
  }

  VariantView _viewFromEvent(SseEvent ev) => VariantView(
        lang: ev.data['lang'] as String,
        variantId: ev.data['variant_id'] as String?,
        phraseId: ev.data['phrase_id'] as String?,
        text: ev.data['text'] as String?,
        romanization: ev.data['romanization'] as String?,
        ipa: ev.data['ipa'] as String?,
        register: ev.data['register'] as String? ?? 'neutral',
        isSource: ev.data['is_source'] == true,
        status: VariantStatus.done,
      );

  /// T3.04（ADR-014）：貢獻句子到社群句庫——母語一句＋選填主題＋CC0 明確同意。
  /// 對話框自持 TextEditingController（退場動畫完成後才 dispose，見 _ContributeDialog）。
  Future<void> _showContributeDialog() async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<({String text, String? topic})>(
      context: context,
      builder: (context) => const _ContributeDialog(),
    );
    if (result == null) return;
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      await api.contributeCommunity(text: result.text, topic: result.topic, token: token);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.communitySubmitted)));
    } on ApiException catch (e) {
      if (!mounted) return;
      final msg = switch (e.statusCode) {
        409 => l10n.communityDuplicate,
        429 => l10n.communityRateLimited,
        _ => l10n.communityFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.communityFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final collected = ref.watch(cardsListProvider).value ?? const <db.Card>[];
    final collectedIds = {
      // 伺服器已知的收藏（含先前收藏的機器譯文，皆帶 phraseId）
      for (final c in collected)
        if (c.phraseId.isNotEmpty) c.phraseId,
      ..._collectedPhrases,
    };
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.phrasebookLoadFailed),
            TextButton(onPressed: _load, child: Text(l10n.retry)),
          ],
        ),
      );
    }
    final entries = _entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          child: Wrap(
            spacing: Spacing.sm,
            children: [
              for (final (t, label) in [
                (null, l10n.phrasebookTopicAll),
                ('travel', l10n.phrasebookTopicTravel),
                ('work', l10n.phrasebookTopicWork),
                ('daily', l10n.phrasebookTopicDaily),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _topic == t,
                  onSelected: (_) {
                    setState(() => _topic = t);
                    _load();
                  },
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.xs, Spacing.lg, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: _showContributeDialog,
              icon: const Icon(Icons.add),
              label: Text(l10n.communityContribute),
            ),
          ),
        ),
        if (entries == null)
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Text(l10n.phrasebookLoading),
          )
        else if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Text(l10n.phrasebookEmpty),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(Spacing.lg),
              itemCount: entries.length,
              itemBuilder: (context, i) => _PhrasebookRow(
                entry: entries[i],
                collecting: _collecting.contains(entries[i].phraseId),
                collected: collectedIds.contains(entries[i].phraseId),
                onCollect: () => _collect(entries[i]),
              ),
            ),
          ),
      ],
    );
  }
}

/// T3.04 貢獻對話框：StatefulWidget 自持 controller——退場動畫完成後才 dispose
///（showDialog 的 future 在 pop 當下就完成，動畫中的 TextField 仍需要 controller）。
class _ContributeDialog extends StatefulWidget {
  const _ContributeDialog();

  @override
  State<_ContributeDialog> createState() => _ContributeDialogState();
}

class _ContributeDialogState extends State<_ContributeDialog> {
  final _controller = TextEditingController();
  String _topic = 'daily'; // 預設日常；可改選「不指定」（null）
  bool _topicNull = false;
  bool _cc0 = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.communityContributeTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.communityContributeHint, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: Spacing.md),
            TextField(
              controller: _controller,
              maxLength: 200,
              minLines: 1,
              maxLines: 3,
              onChanged: (_) => setState(() {}), // 空白與否影響送出鈕
              decoration: InputDecoration(labelText: l10n.communityContribute),
            ),
            const SizedBox(height: Spacing.sm),
            Text(l10n.communityTopicLabel, style: Theme.of(context).textTheme.labelSmall),
            Wrap(
              spacing: Spacing.sm,
              children: [
                for (final (t, label) in [
                  (null, l10n.communityTopicNone),
                  ('travel', l10n.phrasebookTopicTravel),
                  ('work', l10n.phrasebookTopicWork),
                  ('daily', l10n.phrasebookTopicDaily),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _topicNull ? t == null : t == _topic,
                    onSelected: (_) => setState(() {
                      _topicNull = t == null;
                      if (t != null) _topic = t;
                    }),
                  ),
              ],
            ),
            CheckboxListTile(
              value: _cc0,
              onChanged: (v) => setState(() => _cc0 = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.communityCc0, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _cc0 && _controller.text.trim().isNotEmpty
              ? () => Navigator.pop(
                    context,
                    (text: _controller.text.trim(), topic: _topicNull ? null : _topic),
                  )
              : null,
          child: Text(l10n.communitySubmit),
        ),
      ],
    );
  }
}

class _PhrasebookRow extends StatelessWidget {
  const _PhrasebookRow({
    required this.entry,
    required this.collecting,
    required this.collected,
    required this.onCollect,
  });

  final PhrasebookEntry entry;
  final bool collecting;
  final bool collected;
  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Material(
        borderRadius: BorderRadius.circular(Radii.sm),
        clipBehavior: Clip.antiAlias,
        color: theme.brightness == Brightness.dark
            ? const Color(0xFF1A1D23)
            : const Color(0xFFF6F7F9),
        child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        childrenPadding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
        title: Text(entry.sourceText, style: theme.textTheme.bodyLarge),
        subtitle: Row(
          children: [
            if (entry.topic != null) ...[
              Text(entry.topic!, style: theme.textTheme.labelSmall),
              const SizedBox(width: Spacing.sm),
            ],
            // FR-20.AC-2：官方句標示「已校對」；T3.04：社群句標示「社群貢獻」
            Text(
              entry.origin == 'community' ? l10n.communityBadge : l10n.reviewedBadge,
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(width: Spacing.sm),
            for (final v in entry.variants.take(4)) ...[
              LangBadge(style: langStyleOf(v.lang)),
              const SizedBox(width: Spacing.xs),
            ],
          ],
        ),
        trailing: collecting
            ? Padding(
                padding: const EdgeInsets.all(Spacing.md),
                child: Icon(
                  Icons.hourglass_top,
                  size: 20,
                  semanticLabel: 'collecting',
                ),
              )
            : IconButton(
                tooltip: l10n.phrasebookCollect,
                onPressed: onCollect,
                icon: Icon(
                  collected ? Icons.check_circle : Icons.add_circle_outline,
                  color: collected ? theme.colorScheme.primary : null,
                ),
              ),
        children: [
          if (entry.variants.isEmpty)
            Text(l10n.phrasebookNoVariants, style: theme.textTheme.labelSmall)
          else
            for (final v in entry.variants)
              Padding(
                padding: const EdgeInsets.only(bottom: Spacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LangBadge(style: langStyleOf(v.lang)),
                    const SizedBox(width: Spacing.sm),
                    Expanded(child: Text(v.text)),
                    if (v.reviewed)
                      // FR-20.AC-2：人工校對標示
                      Text(l10n.reviewedBadge, style: theme.textTheme.labelSmall),
                  ],
                ),
              ),
        ],
        ),
      ),
    );
  }
}

final cardsListProvider = StreamProvider<List<db.Card>>(
  (ref) => ref.watch(appDbProvider).watchActiveCards(),
);
