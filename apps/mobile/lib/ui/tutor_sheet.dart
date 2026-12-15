/// S10 AI 家教底部面板（T2.10、FR-21）：以母語串流回答、離題婉拒（伺服器端）、
/// AI 產生標示（AC-3）；對話歷史隨每次提問上傳（≤6 則）。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/session.dart';
import 'language_card.dart';

Future<void> showTutorSheet(
  BuildContext context, {
  required List<VariantView> variants,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TutorSheet(variants: variants),
  );
}

class TutorSheet extends ConsumerStatefulWidget {
  const TutorSheet({super.key, required this.variants});

  final List<VariantView> variants;

  @override
  ConsumerState<TutorSheet> createState() => _TutorSheetState();
}

class _TutorSheetState extends ConsumerState<TutorSheet> {
  final _controller = TextEditingController();
  final _history = <({String role, String content})>[];
  String? _variantId;
  bool _asking = false;
  bool _failed = false;
  final _answer = StringBuffer();

  @override
  void initState() {
    super.initState();
    _variantId = widget.variants.firstOrNull?.variantId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _controller.text.trim();
    final variantId = _variantId;
    if (_asking || question.isEmpty || variantId == null) return;
    setState(() {
      _asking = true;
      _failed = false;
      _answer.clear();
    });
    StreamSubscription<SseEvent>? sub;
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final stream = api.askTutor(
        variantId: variantId,
        question: question,
        history: _history.take(6).toList(),
        token: token,
      );
      final done = Completer<void>();
      sub = stream.listen(
        (ev) {
          if (ev.event == 'delta') {
            setState(() => _answer.write(ev.data['text'] as String? ?? ''));
          } else if (ev.event == 'error') {
            if (!done.isCompleted) done.complete();
            if (mounted) setState(() => _failed = true);
          } else if (ev.event == 'done') {
            if (!done.isCompleted) done.complete();
          }
        },
        onError: (_) {
          if (!done.isCompleted) done.complete();
          if (mounted) setState(() => _failed = true);
        },
        onDone: () {
          if (!done.isCompleted) done.complete();
        },
      );
      await done.future;
      await sub.cancel();
      if (_answer.isNotEmpty) {
        setState(() {
          _history..add((role: 'user', content: question))..add(
                (role: 'assistant', content: _answer.toString()));
          _controller.clear();
        });
      }
    } finally {
      await sub?.cancel();
      if (mounted) setState(() => _asking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final answer = _answer.toString();
    return Padding(
      padding: EdgeInsets.only(
        left: Spacing.lg,
        right: Spacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + Spacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.tutorTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            children: [
              for (final v in widget.variants)
                ChoiceChip(
                  label: Text(v.lang.toUpperCase()),
                  selected: _variantId == v.variantId,
                  onSelected: (_) => setState(() => _variantId = v.variantId),
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          TextField(
            controller: _controller,
            maxLength: 300,
            decoration: InputDecoration(
              hintText: l10n.tutorHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}), // 送出鈕啟用狀態跟著輸入
            onSubmitted: (_) => _ask(),
          ),
          const SizedBox(height: Spacing.sm),
          FilledButton.icon(
            onPressed: _asking || _controller.text.trim().isEmpty ? null : _ask,
            icon: const Icon(Icons.send_outlined),
            label: Text(l10n.tutorSend),
          ),
          const SizedBox(height: Spacing.md),
          if (_failed) Text(l10n.tutorFailed, style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.error)),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (answer.isNotEmpty)
                    Text(answer, key: const ValueKey('tutor-answer')),
                ],
              ),
            ),
          ),
          // FR-21.AC-3：每次回答顯示「AI 產生，可能有誤」
          if (answer.isNotEmpty || _asking)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.sm),
              child: Text(
                l10n.machineGeneratedNotice,
                style: theme.textTheme.labelSmall,
                key: const ValueKey('tutor-notice'),
              ),
            ),
        ],
      ),
    );
  }
}
