/// S04 對比解說底部面板（T1.08、FR-09）：可拉至全螢幕；機器產生標示＋回報（FR-08 入口）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/session.dart';
import 'language_card.dart';

/// 開啟底部面板（S04：可拉至全螢幕）
Future<void> showContrastSheet(
  BuildContext context, {
  required String phraseId,
  required List<VariantView> variants,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, scrollController) => ContrastSheet(
        phraseId: phraseId,
        variants: variants,
        scrollController: scrollController,
      ),
    ),
  );
}

class ContrastSheet extends ConsumerStatefulWidget {
  const ContrastSheet({
    super.key,
    required this.phraseId,
    required this.variants,
    this.scrollController,
  });

  final String phraseId;
  final List<VariantView> variants;
  final ScrollController? scrollController;

  @override
  ConsumerState<ContrastSheet> createState() => _ContrastSheetState();
}

class _ContrastSheetState extends ConsumerState<ContrastSheet> {
  ContrastNote? _note;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final langs = widget.variants.map((v) => v.lang).toList();
      final note = await api.getContrast(widget.phraseId, langs, token: token);
      if (mounted) setState(() => _note = note);
    } on Exception {
      // FR-09.AC-4：503（或其他失敗）→ 顯示「解說暫時無法產生」＋重試
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.md),
            child: Text(l10n.contrastTitle, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (_loading)
            Expanded(child: _skeletonList(context))
          else if (_failed)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.contrastUnavailable),
                  const SizedBox(height: Spacing.md),
                  OutlinedButton(onPressed: _fetch, child: Text(l10n.retry)),
                ],
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                controller: widget.scrollController,
                itemCount: _note!.sections.length + 2, // summary＋sections＋頁腳
                itemBuilder: (context, i) {
                  if (i == 0) {
                    final summary = _note!.summary;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: Spacing.md),
                      child: Text(
                        summary ?? '',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    );
                  }
                  if (i == _note!.sections.length + 1) return _footer(context, l10n);
                  final s = _note!.sections[i - 1];
                  return _section(context, l10n, s);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, AppLocalizations l10n, ContrastSection s) {
    final typeLabel = switch (s.type) {
      'word_order' => l10n.sectionTypeWordOrder,
      'key_words' => l10n.sectionTypeKeyWords,
      'politeness' => l10n.sectionTypePoliteness,
      'grammar' => l10n.sectionTypeGrammar,
      'culture' => l10n.sectionTypeCulture,
      _ => s.type,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.pill),
                color: Theme.of(context).colorScheme.secondaryContainer,
              ),
              child: Text(typeLabel, style: Theme.of(context).textTheme.labelSmall),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(child: Text(s.title, style: Theme.of(context).textTheme.titleSmall)),
          ]),
          const SizedBox(height: Spacing.xs),
          Text(s.body),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.machineGeneratedNotice,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
          TextButton(
            // FR-09.AC-5：回報入口（FR-08）
            onPressed: () => _openReport(context, l10n),
            child: Text(l10n.reportButton),
          ),
        ],
      ),
    );
  }

  Future<void> _openReport(BuildContext context, AppLocalizations l10n) async {
    final reported = await showDialog<bool>(
      context: context,
      builder: (_) => ReportDialog(variants: widget.variants),
    );
    if (!mounted || reported == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(content: Text(reported ? l10n.reportSent : l10n.reportFailed)));
  }

  Widget _skeletonList(BuildContext context) => Column(
        children: List.generate(
          3,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: Spacing.md),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(Radii.sm),
              ),
            ),
          ),
        ),
      );
}

class ReportDialog extends ConsumerStatefulWidget {
  const ReportDialog({super.key, required this.variants});

  final List<VariantView> variants;

  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  String? _variantId;
  String _category = 'wrong_meaning';
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _variantId = widget.variants.firstOrNull?.variantId;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    if (_variantId == null || _sending) return;
    setState(() => _sending = true);
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final note = _note.text.trim();
      await api.reportVariant(
        _variantId!,
        category: _category,
        note: note.isEmpty ? null : note,
        token: token,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Exception {
      if (mounted) Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reportable =
        widget.variants.where((v) => v.variantId != null && v.status == VariantStatus.done).toList();
    final categoryLabels = <String, String>{
      'wrong_meaning': l10n.reportCategoryWrongMeaning,
      'unnatural': l10n.reportCategoryUnnatural,
      'wrong_romanization': l10n.reportCategoryWrongRomanization,
      'offensive': l10n.reportCategoryOffensive,
      'other': l10n.reportCategoryOther,
    };
    return AlertDialog(
      title: Text(l10n.reportTitle),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.reportPickVariant, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: Spacing.xs),
            Wrap(
              spacing: Spacing.sm,
              children: [
                for (final v in reportable)
                  ChoiceChip(
                    label: Text(v.lang.toUpperCase()),
                    selected: _variantId == v.variantId,
                    onSelected: (_) => setState(() => _variantId = v.variantId),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.xs,
              children: [
                for (final entry in categoryLabels.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _category == entry.key,
                    onSelected: (_) => setState(() => _category = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            TextField(
              controller: _note,
              maxLength: 500,
              decoration: InputDecoration(hintText: l10n.reportNoteHint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: _sending || _variantId == null ? null : () => _submit(l10n),
          child: Text(l10n.reportSubmit),
        ),
      ],
    );
  }
}
