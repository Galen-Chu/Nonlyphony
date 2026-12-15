/// S03 多語結果（T1.06、FR-04）：串流卡片、重試、原文標示、語言色＋代碼。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/collection.dart';
import '../state/playback.dart';
import '../state/session.dart';
import '../state/settings.dart';
import 'contrast_panel.dart';
import 'lang_badge.dart';
import 'language_card.dart';
import 'shadow_screen.dart';
import 'tutor_sheet.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key, required this.text, this.sourceLang});

  final String text;
  final String? sourceLang;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  final Map<String, VariantView> _views = {};
  String? _detectedLang;
  double? _confidence;
  bool _needsConfirmation = false;
  String? _phraseId; // done 事件回傳；對比面板（T1.08）使用
  List<ConfusionHit> _confusionHits = const []; // FR-11：混淆點標記（T2.08）
  String _register = 'neutral'; // FR-07：語氣（T2.05）
  late final PlaybackController _playback; // dispose 時 ref 不可用，先持有

  @override
  void initState() {
    super.initState();
    _playback = ref.read(playbackProvider.notifier);
    final targets = ref.read(settingsProvider).targets;
    for (final lang in targets) {
      _views[lang] = VariantView(lang: lang);
    }
    _startStream();
  }

  Future<void> _startStream() async {
    final api = ref.read(apiProvider);
    final token = await ref.read(tokenProvider.future);
    final targets = ref.read(settingsProvider).targets;
    _sub = api
        .translate(
          TranslateRequest(
            text: widget.text,
            targets: targets,
            sourceLang: widget.sourceLang,
            register: _register,
          ),
          token: token,
        )
        .listen(_onEvent, onError: (_) => _markAllPendingError());
  }

  StreamSubscription<SseEvent>? _sub;

  void _onEvent(SseEvent event) {
    setState(() {
      switch (event.event) {
        case 'detected':
          _detectedLang = event.data['lang'] as String?;
          _confidence = (event.data['confidence'] as num?)?.toDouble();
          _needsConfirmation = event.data['needs_confirmation'] == true;
        case 'variant':
          final lang = event.data['lang'] as String;
          _views[lang] = VariantView(
            lang: lang,
            variantId: event.data['variant_id'] as String?,
            phraseId: event.data['phrase_id'] as String?,
            text: event.data['text'] as String?,
            romanization: event.data['romanization'] as String?,
            ipa: event.data['ipa'] as String?,
            isSource: event.data['is_source'] == true,
            cached: event.data['cached'] == true,
            register: event.data['register'] as String? ?? 'neutral',
            status: VariantStatus.done,
          );
        case 'variant_error':
          final lang = event.data['lang'] as String;
          _views[lang] = (_views[lang] ?? VariantView(lang: lang))
              .copyWith(status: VariantStatus.error);
        case 'done':
          _phraseId = event.data['phrase_id'] as String?;
          _fetchConfusions();
      }
    });
  }

  /// FR-11：翻譯完成後抓混淆點標記；失敗靜默降級（標記不得影響主流程）。
  Future<void> _fetchConfusions() async {
    final phraseId = _phraseId;
    if (phraseId == null) return;
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final langs = ref.read(settingsProvider).targets;
      final hits = await api.getConfusions(phraseId, langs, token: token);
      if (mounted) setState(() => _confusionHits = hits);
    } on ApiException {
      // 靜默降級：不標記
    }
  }

  void _markAllPendingError() {
    setState(() {
      for (final entry in _views.entries) {
        if (entry.value.status == VariantStatus.loading) {
          _views[entry.key] = entry.value.copyWith(status: VariantStatus.error);
        }
      }
    });
  }

  /// FR-07.AC-1：切換語氣 → 重新產生所有語言翻譯（再點同段取消＝回中性）
  void _switchRegister(String register) {
    if (register == _register) return;
    setState(() {
      _register = register;
      _phraseId = null;
      _confusionHits = const [];
      for (final lang in _views.keys.toList()) {
        _views[lang] = VariantView(lang: lang);
      }
    });
    _startStream();
  }

  Future<void> _retry(String lang) async {
    setState(() => _views[lang] = _views[lang]!.copyWith(status: VariantStatus.loading));
    // 重試：對單一語言重送（快取讓已完成的語言瞬間回來）
    final api = ref.read(apiProvider);
    final token = await ref.read(tokenProvider.future);
    await api
        .translate(
          TranslateRequest(
            text: widget.text,
            targets: [lang],
            sourceLang: widget.sourceLang ?? _detectedLang,
          ),
          token: token,
        )
        .listen(_onEvent, onError: (_) => _markAllPendingError())
        .asFuture<void>();
  }

  @override
  void dispose() {
    _sub?.cancel();
    // 離開頁面停止播放（未曾播放時 stop 本身為 no-op）
    _playback.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final playback = ref.watch(playbackProvider);
    final collected = ref.watch(collectedVariantIdsProvider).value ?? <String>{};
    final views = _views.values.toList()
      ..sort((a, b) => ref
          .read(settingsProvider)
          .targets
          .indexOf(a.lang)
          .compareTo(ref.read(settingsProvider).targets.indexOf(b.lang)));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabTranslate)),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Row(children: [
            Expanded(child: Text(widget.text, style: Theme.of(context).textTheme.bodyLarge)),
            if (_detectedLang != null)
              LangBadge(
                style: _detectedLang == 'zh-Hant' ? langStyleOf('source') : langStyleOf('en'),
              ),
          ]),
          if (_needsConfirmation)
            Text(
              isZh
                  ? '請確認輸入語言（信心 ${(_confidence ?? 0).toStringAsFixed(0)}%）'
                  : 'Please confirm the input language '
                      '(${(_confidence ?? 0).toStringAsFixed(0)}%)',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          const SizedBox(height: Spacing.md),
          // S03 工具列：和聲播放（模式）＋語速＋對比（收藏於 T1.13 加入）
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<HarmonyMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: HarmonyMode.sequential,
                    label: Text(l10n.modeSequential),
                  ),
                  ButtonSegment(
                    value: HarmonyMode.interleaved,
                    label: Text(l10n.modeInterleaved),
                  ),
                ],
                selected: {playback.mode},
                onSelectionChanged: (s) =>
                    ref.read(playbackProvider.notifier).setMode(s.first),
              ),
              FilledButton.icon(
                onPressed: _views.values.every((v) => v.status != VariantStatus.done)
                    ? null
                    : () {
                        final controller = ref.read(playbackProvider.notifier);
                        if (playback.playingLang != null) {
                          controller.stop();
                        } else {
                          controller.playHarmony(
                            views.where((v) => v.status == VariantStatus.done).toList(),
                            // ADR-012：輸入語言非目標之一時，母語段以裝置端 TTS 合成
                            sourceText: widget.text,
                            sourceLang: widget.sourceLang ?? _detectedLang,
                          );
                        }
                      },
                icon: Icon(
                  playback.playingLang != null ? Icons.stop_circle : Icons.play_circle,
                ),
                label: Text(
                  playback.playingLang != null ? l10n.stopButton : l10n.harmonyPlay,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.speedLabel, style: Theme.of(context).textTheme.labelSmall),
                  const SizedBox(width: Spacing.xs),
                  DropdownButton<double>(
                    value: playback.speed,
                    items: [
                      for (final s in kAllowedSpeeds)
                        DropdownMenuItem(value: s, child: Text('$s×')),
                    ],
                    onChanged: (v) {
                      if (v != null) ref.read(playbackProvider.notifier).setSpeed(v);
                    },
                  ),
                ],
              ),
              // FR-07：語氣切換（正式/口語；未選＝中性，再點取消回中性）
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.registerLabel, style: Theme.of(context).textTheme.labelSmall),
                  const SizedBox(width: Spacing.xs),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    emptySelectionAllowed: true,
                    segments: [
                      ButtonSegment(value: 'formal', label: Text(l10n.registerFormal)),
                      ButtonSegment(value: 'casual', label: Text(l10n.registerCasual)),
                    ],
                    selected: _register == 'neutral' ? const <String>{} : {_register},
                    onSelectionChanged: (s) =>
                        _switchRegister(s.isEmpty ? 'neutral' : s.first),
                  ),
                ],
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.compare_arrows),
                label: Text(l10n.contrastButton),
                onPressed: _phraseId == null
                    ? null
                    : () => showContrastSheet(
                          context,
                          phraseId: _phraseId!,
                          variants: views,
                        ),
              ),
              // FR-21（T2.10）：AI 家教（S10 底部面板）
              OutlinedButton.icon(
                icon: const Icon(Icons.school_outlined),
                label: Text(l10n.tutorButton),
                onPressed: _views.values.any((v) => v.variantId != null)
                    ? () => showTutorSheet(
                          context,
                          variants: views
                              .where((v) => v.variantId != null && v.status == VariantStatus.done)
                              .toList(),
                        )
                    : null,
              ),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          for (final view in views)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.md),
              // FR-13.AC-3：播放中點任一卡片立即停止
              child: InkWell(
                onTap: playback.playingLang != null
                    ? () => ref.read(playbackProvider.notifier).stop()
                    : null,
                child: LanguageCard(
                  view: view,
                  isZh: isZh,
                  hits: _confusionHits.where((h) => h.lang == view.lang).toList()
                    ..sort((a, b) => a.start.compareTo(b.start)),
                  playing: playback.playingLang == view.lang,
                  onPlay: view.status == VariantStatus.done && view.variantId != null
                      ? () => ref.read(playbackProvider.notifier).playOne(view)
                      : null,
                  saved: view.variantId != null && collected.contains(view.variantId),
                  onToggleSave: view.status == VariantStatus.done && view.variantId != null
                      ? () => ref
                          .read(cardCollectionProvider)
                          .toggle(view, widget.text)
                      : null,
                  onShadow: view.status == VariantStatus.done && view.variantId != null
                      ? () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ShadowScreen(view: view),
                            ),
                          )
                      : null,
                  onRetry: view.status == VariantStatus.error ? () => _retry(view.lang) : null,
                ),
              ),
            ),
          Text(l10n.machineGeneratedNotice,
              style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: Spacing.md),
          // S03 底部：全部收藏（FR-17.AC-1：每個目標語言各一張卡）
          Align(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.stars_outlined),
              label: Text(l10n.saveAll),
              onPressed: _views.values.any((v) => v.status == VariantStatus.done)
                  ? () => ref
                      .read(cardCollectionProvider)
                      .collectAll(views.where((v) => v.status == VariantStatus.done).toList(), widget.text)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
