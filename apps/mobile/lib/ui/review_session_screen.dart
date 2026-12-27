/// 複習作答畫面（T1.15、FR-19）：看母語說目標語、聽音選句、填空。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/local_audio.dart';
import '../audio/recorder.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/playback.dart';
import '../state/review_session.dart';
import '../state/session.dart';
import '../state/sync.dart';
import 'lang_badge.dart';

class ReviewSessionScreen extends ConsumerStatefulWidget {
  const ReviewSessionScreen({super.key, this.delayed = false});

  /// T1.18：延遲測驗模式（FR-19.AC-5：只用看母語說目標語）
  final bool delayed;

  @override
  ConsumerState<ReviewSessionScreen> createState() => _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends ConsumerState<ReviewSessionScreen> {
  bool _loaded = false;
  bool _recording = false;
  String? _pronGrade;
  bool _answered = false;
  bool? _lastCorrect;
  final _clozeCtrl = TextEditingController();

  /// 用過才有值；dispose 時不能再用 ref
  RecorderSink? _usedSink;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(reviewSessionProvider.notifier);
    (widget.delayed ? controller.loadDelayed() : controller.load()).then((_) {
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    unawaited(_usedSink?.discard()); // 錄音途中離開：停止麥克風並刪除錄音檔
    _clozeCtrl.dispose();
    super.dispose();
  }

  void _advance() {
    setState(() {
      _answered = false;
      _lastCorrect = null;
      _pronGrade = null;
      _recording = false;
      _clozeCtrl.clear();
    });
  }

  Future<void> _afterAnswer(Future<void> Function() action, {bool? correct}) async {
    await action();
    if (!mounted) return;
    setState(() {
      _answered = true;
      _lastCorrect = correct;
    });
  }

  void _next() {
    ref.read(reviewSessionProvider.notifier).next();
    _advance();
  }

  Future<void> _playTarget(String variantId, {String? text, String? lang}) async {
    // T2.15：聽音選句固定 1.0x——優先用離線本機檔（T3.03 裝置端後備）
    final url = await ref
        .read(audioResolverProvider)
        .resolve(variantId, speed: 1.0, text: text, lang: lang);
    if (url == null || !mounted) return;
    await ref.read(audioSinkProvider).play(url, speed: 1.0);
  }

  /// 看母語說目標語：錄音 → 評分（不支援則略過）→ 自評
  Future<void> _recordForSpeak() async {
    final sink = ref.read(recorderSinkProvider);
    _usedSink = sink;
    if (_recording) {
      final rec = await sink.stop();
      await sink.discard(); // 內容已讀入記憶體，不留檔案
      if (rec == null) {
        setState(() => _recording = false);
        return;
      }
      final q = ref.read(reviewSessionProvider.notifier).current!;
      try {
        final api = ref.read(apiProvider);
        final token = await ref.read(tokenProvider.future);
        final result =
            await api.pronounce(q.card.variantId, audioBytes: rec.bytes, token: token);
        if (mounted) setState(() => _pronGrade = result.grade);
      } on Exception {
        // 評分不可用（409/網路）：退回純自評（FR-14.AC-3 同精神）
      }
      setState(() => _recording = false);
      return;
    }
    if (!await sink.hasPermission()) {
      setState(() => _recording = false);
      return;
    }
    await sink.start();
    setState(() => _recording = true);
  }

  Future<void> _submitSpeak(SelfAssessment self) async {
    final controller = ref.read(reviewSessionProvider.notifier);
    final q = controller.current!;
    await _afterAnswer(
      () => controller.answerSpeak(q, self: self, pronunciationGrade: _pronGrade),
      correct: self != SelfAssessment.forgot,
    );
  }

  Future<void> _submitListen(String choice) async {
    final controller = ref.read(reviewSessionProvider.notifier);
    final q = controller.current!;
    await _afterAnswer(
      () => controller.answerListen(q, choice),
      correct: choice == q.card.variantText,
    );
  }

  Future<void> _submitCloze() async {
    final controller = ref.read(reviewSessionProvider.notifier);
    final q = controller.current!;
    final answer = _clozeCtrl.text;
    await _afterAnswer(
      () => controller.answerCloze(q, answer),
      correct: answer.trim().toLowerCase() == q.blankWord.trim().toLowerCase(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final questions = ref.watch(reviewSessionProvider);
    final controller = ref.read(reviewSessionProvider.notifier);
    final q = controller.current;

    if (!_loaded) {
      return Scaffold(appBar: AppBar(title: Text(l10n.tabReview)), body: const SizedBox.shrink());
    }
    if (q == null) {
      // FR-24.AC-3：完成複習後最佳 effort 上傳（未同意者 no-op）
      ref.read(syncServiceProvider).run();
      return Scaffold(
        appBar: AppBar(title: Text(l10n.tabReview)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l10n.reviewDone, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: Spacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.backToCards),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reviewProgress(controller.index + 1, questions.length)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Text(
            switch (q.type) {
              QuestionType.speakFromNative => l10n.qTypeSpeak,
              QuestionType.listenChoose => l10n.qTypeListen,
              QuestionType.cloze => l10n.qTypeCloze,
            },
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: Spacing.md),
          switch (q.type) {
            QuestionType.speakFromNative => _speakBody(l10n, q),
            QuestionType.listenChoose => _listenBody(l10n, q),
            QuestionType.cloze => _clozeBody(l10n, q),
          },
          if (_answered) ...[
            const SizedBox(height: Spacing.lg),
            Text(
              _lastCorrect == true ? l10n.correct : l10n.wrong,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _lastCorrect == true
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFC62828),
                  ),
            ),
            const SizedBox(height: Spacing.lg),
            FilledButton(
              onPressed: _next,
              child: Text(l10n.nextQuestion),
            ),
          ],
        ],
      ),
    );
  }

  Widget _speakBody(AppLocalizations l10n, QuizQuestion q) {
    final style = langStyleOf(q.card.lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [LangBadge(style: style)]),
        const SizedBox(height: Spacing.md),
        Text(q.card.sourceText, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: Spacing.md),
        Text(l10n.sayItPrompt(
          Localizations.localeOf(context).languageCode == 'zh'
              ? style.nameZhHant
              : style.nameEn,
        )),
        const SizedBox(height: Spacing.lg),
        Center(
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(72, 72),
              shape: const CircleBorder(),
            ),
            onPressed: _answered ? null : _recordForSpeak,
            child: Icon(_recording ? Icons.stop : Icons.mic, size: 32),
          ),
        ),
        if (_pronGrade != null)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.md),
            child: Text(
              switch (_pronGrade) {
                'great' => l10n.gradeGreat,
                'good' => l10n.gradeGood,
                _ => l10n.gradeTryAgain,
              },
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        const SizedBox(height: Spacing.xl),
        if (!_answered)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final (self, label) in [
                (SelfAssessment.forgot, l10n.selfForgot),
                (SelfAssessment.fuzzy, l10n.selfFuzzy),
                (SelfAssessment.remembered, l10n.selfRemembered),
              ])
                OutlinedButton(
                  onPressed: () => _submitSpeak(self),
                  child: Text(label),
                ),
            ],
          ),
      ],
    );
  }

  Widget _listenBody(AppLocalizations l10n, QuizQuestion q) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.volume_up),
          label: Text(l10n.listenStandard),
          onPressed: () =>
              _playTarget(q.card.variantId, text: q.card.variantText, lang: q.card.lang),
        ),
        const SizedBox(height: Spacing.md),
        Text(l10n.chooseSentence),
        const SizedBox(height: Spacing.md),
        for (final option in q.options)
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.sm),
            child: OutlinedButton(
              onPressed: _answered ? null : () => _submitListen(option),
              child: Text(option),
            ),
          ),
      ],
    );
  }

  Widget _clozeBody(AppLocalizations l10n, QuizQuestion q) {
    final blanked = q.card.variantText.replaceAll(q.blankWord, '＿＿');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(blanked, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: Spacing.md),
        Text(l10n.clozePrompt),
        const SizedBox(height: Spacing.sm),
        TextField(
          controller: _clozeCtrl,
          enabled: !_answered,
          onSubmitted: (_) => _submitCloze(),
        ),
        const SizedBox(height: Spacing.md),
        if (!_answered)
          FilledButton(
            onPressed: _submitCloze,
            child: Text(l10n.submitAnswer),
          ),
      ],
    );
  }
}
