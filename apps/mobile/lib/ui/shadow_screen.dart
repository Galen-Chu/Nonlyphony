/// S05 跟讀（T1.12、FR-14）：錄音 ≤15 秒、評分等級＋逐詞、
/// 不支援語言退回回放對照（AC-3）、麥克風未授權引導（AC-5）。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import '../audio/local_audio.dart';
import '../audio/recorder.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/playback.dart';
import '../state/session.dart';
import 'lang_badge.dart';
import 'language_card.dart';

class ShadowScreen extends ConsumerStatefulWidget {
  const ShadowScreen({super.key, required this.view});

  final VariantView view;

  @override
  ConsumerState<ShadowScreen> createState() => _ShadowScreenState();
}

enum _ShadowPhase { idle, recording, uploading, scored, unsupported, failed, denied }

class _ShadowScreenState extends ConsumerState<ShadowScreen> {
  _ShadowPhase _phase = _ShadowPhase.idle;
  int _remaining = 15;
  Timer? _timer;
  PronunciationResult? _result;
  String? _recordingPath;
  double _amplitude = 0;
  StreamSubscription<double>? _amp;

  // dispose 時不能再用 ref，先取出
  late final RecorderSink _sink;

  @override
  void initState() {
    super.initState();
    _sink = ref.read(recorderSinkProvider);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amp?.cancel();
    unawaited(_sink.discard()); // 離開畫面：停止錄音並刪除錄音檔
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    if (_phase == _ShadowPhase.recording) {
      await _stopAndUpload();
      return;
    }
    // AC-5：麥克風未授權 → 引導（可略過）
    if (!await _sink.hasPermission()) {
      setState(() => _phase = _ShadowPhase.denied);
      return;
    }
    _result = null;
    _recordingPath = null; // 舊錄音會被刪除
    await _sink.start();
    _amp?.cancel();
    _amp = _sink.amplitude().listen((a) {
      if (mounted) setState(() => _amplitude = a);
    });
    setState(() {
      _phase = _ShadowPhase.recording;
      _remaining = 15; // FR-14.AC-1：≤ 15 秒
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining -= 1);
      if (_remaining <= 0) _stopAndUpload();
    });
  }

  Future<void> _stopAndUpload() async {
    _timer?.cancel();
    _amp?.cancel();
    final recording = await _sink.stop();
    if (!mounted) return;
    if (recording == null) {
      setState(() => _phase = _ShadowPhase.failed);
      return;
    }
    _recordingPath = recording.path;
    setState(() => _phase = _ShadowPhase.uploading);
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final result = await api.pronounce(
        widget.view.variantId!,
        audioBytes: recording.bytes,
        token: token,
      );
      if (mounted) setState(() => _result = result);
      setState(() => _phase = _ShadowPhase.scored);
    } on ApiException catch (e) {
      // AC-3：不支援 → 回放對照模式
      if (e.statusCode == 409) {
        setState(() => _phase = _ShadowPhase.unsupported);
      } else {
        setState(() => _phase = _ShadowPhase.failed);
      }
    } on Exception {
      if (mounted) setState(() => _phase = _ShadowPhase.failed);
    }
  }

  Future<void> _listenStandard() async {
    // T2.15：聽標準音固定 1.0x——優先用離線本機檔（T3.03 裝置端後備）
    final url = await ref.read(audioResolverProvider).resolve(
          widget.view.variantId!,
          speed: 1.0,
          text: widget.view.text,
          lang: widget.view.lang,
        );
    await _sink.stopPlayback();
    if (url == null) return;
    await ref.read(audioSinkProvider).play(url, speed: 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = widget.view;
    final style = view.isSource ? langStyleOf('source') : langStyleOf(view.lang);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shadowTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Row(children: [LangBadge(style: style)]),
          const SizedBox(height: Spacing.md),
          Text(view.text ?? '', style: Theme.of(context).textTheme.headlineSmall),
          if (view.romanization?.isNotEmpty == true) ...[
            const SizedBox(height: Spacing.xs),
            Text(view.romanization!, style: Theme.of(context).textTheme.labelMedium),
          ],
          const SizedBox(height: Spacing.lg),
          OutlinedButton.icon(
            icon: const Icon(Icons.volume_up),
            label: Text(l10n.listenStandard),
            onPressed: _listenStandard,
          ),
          const SizedBox(height: Spacing.xl),
          if (_phase == _ShadowPhase.denied) ...[
            Text(l10n.micDenied, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: Spacing.md),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.skip),
            ),
          ] else ...[
            _recordButton(),
            if (_phase == _ShadowPhase.recording)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.md),
                child: Text(l10n.recordCountdown(_remaining),
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            if (_phase == _ShadowPhase.recording)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: LinearProgressIndicator(value: _amplitude, minHeight: 4),
              ),
            if (_phase == _ShadowPhase.uploading)
              const Padding(
                padding: EdgeInsets.only(top: Spacing.md),
                child: Text('…'),
              ),
          ],
          if (_phase == _ShadowPhase.scored && _result != null) ...[
            const SizedBox(height: Spacing.xl),
            _gradeBadge(context, l10n, _result!.grade),
            const SizedBox(height: Spacing.md),
            _wordDots(context, l10n, _result!.words),
            if (_result!.influenceHint != null) ...[
              const SizedBox(height: Spacing.md),
              _influenceBanner(context, l10n, _result!.influenceHint!),
            ],
            if (_result!.pitch != null) ...[
              const SizedBox(height: Spacing.md),
              _pitchSection(context, l10n, _result!.pitch!),
            ],
            const SizedBox(height: Spacing.lg),
            OutlinedButton(
              onPressed: () => setState(() => _phase = _ShadowPhase.idle),
              child: Text(l10n.tryAgainButton),
            ),
          ],
          if (_phase == _ShadowPhase.unsupported) ...[
            const SizedBox(height: Spacing.xl),
            Text(l10n.unsupportedScoring),
            const SizedBox(height: Spacing.md),
            OutlinedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.playMyRecording),
              onPressed:
                  _recordingPath == null ? null : () => _sink.playFile(_recordingPath!),
            ),
          ],
          if (_phase == _ShadowPhase.failed) ...[
            const SizedBox(height: Spacing.xl),
            Text(l10n.uploadFailed),
            const SizedBox(height: Spacing.md),
            OutlinedButton(
              onPressed: () => setState(() => _phase = _ShadowPhase.idle),
              child: Text(l10n.tryAgainButton),
            ),
          ],
        ],
      ),
    );
  }

  Widget _recordButton() {
    final recording = _phase == _ShadowPhase.recording;
    return Center(
      child: FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(72, 72),
          shape: const CircleBorder(),
        ),
        onPressed: _phase == _ShadowPhase.uploading ? null : _toggleRecord,
        child: Icon(recording ? Icons.stop : Icons.mic, size: 32),
      ),
    );
  }

  Widget _gradeBadge(BuildContext context, AppLocalizations l10n, String grade) {
    final (label, color) = switch (grade) {
      'great' => (l10n.gradeGreat, const Color(0xFF2E7D32)),
      'good' => (l10n.gradeGood, const Color(0xFFF9A825)),
      _ => (l10n.gradeTryAgain, const Color(0xFFC62828)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.pill),
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color),
      ),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color)),
    );
  }

  /// 逐詞等級：色點＋文字等級（無障礙，不以顏色單獨承載）；
  /// 有音素回饋時附音素列——錯誤音素（FR-15.AC-1）以底線＋ ✗ 標記。
  Widget _wordDots(BuildContext context, AppLocalizations l10n, List<WordScore> words) {
    return Wrap(
      spacing: Spacing.md,
      runSpacing: Spacing.sm,
      children: [
        for (final w in words)
          Semantics(
            label: '${w.word} ${_gradeLabel(l10n, w.grade)}'
                '${_wrongPhonemeSummary(l10n, w)}',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _dotColor(w.grade),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: Spacing.xs),
                Text(w.word),
              ]),
              if (w.phonemes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 14, top: 2),
                  child: Wrap(
                    spacing: 4,
                    children: [
                      for (final p in w.phonemes)
                        if (p.ok)
                          Text(
                            '[${p.expected}]',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          )
                        else
                          Text(
                            '[${p.expected} ✗→${p.heard}]',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFFC62828),
                                  decoration: TextDecoration.underline,
                                  decorationColor: const Color(0xFFC62828),
                                ),
                          ),
                    ],
                  ),
                ),
            ]),
          ),
      ],
    );
  }

  String _wrongPhonemeSummary(AppLocalizations l10n, WordScore w) {
    final wrong = w.phonemes.where((p) => !p.ok).toList();
    if (wrong.isEmpty) return '';
    return '，${l10n.wrongPhonemeLabel}：${wrong.map((p) => p.expected).join(' ')}';
  }

  bool _pitchExpanded = false;

  /// T3.02（FR-16.AC-1）：可展開的使用者／標準音音高曲線（同一時間軸）
  Widget _pitchSection(BuildContext context, AppLocalizations l10n, PitchCurves pitch) {
    final color = Theme.of(context).colorScheme.primary;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextButton.icon(
        onPressed: () => setState(() => _pitchExpanded = !_pitchExpanded),
        icon: Icon(_pitchExpanded ? Icons.expand_less : Icons.expand_more, size: 20),
        label: Text(l10n.pitchCurveTitle),
      ),
      if (_pitchExpanded) ...[
        SizedBox(
          height: 120,
          width: double.infinity,
          child: CustomPaint(
            key: const ValueKey('pitch-curve'),
            painter: _PitchPainter(
              user: pitch.user,
              standard: pitch.standard,
              userColor: color,
              standardColor: Theme.of(context).colorScheme.tertiary,
            ),
          ),
        ),
        Row(children: [
          _pitchLegend(context, color, l10n.pitchLegendUser),
          const SizedBox(width: Spacing.md),
          _pitchLegend(
            context,
            Theme.of(context).colorScheme.tertiary,
            l10n.pitchLegendStandard,
          ),
        ]),
      ],
    ]);
  }

  Widget _pitchLegend(BuildContext context, Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 16, height: 3, color: color),
      const SizedBox(width: Spacing.xs),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ]);
  }

  /// T3.01（FR-15.AC-1）：「可能受 {lang} 影響」橫幅
  Widget _influenceBanner(
    BuildContext context,
    AppLocalizations l10n,
    InfluenceHint hint,
  ) {
    final color = Theme.of(context).colorScheme.tertiary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.pill),
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.psychology_alt_outlined, size: 18, color: color),
        const SizedBox(width: Spacing.xs),
        Flexible(
          child: Text(
            l10n.influenceHint(hint.lang),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ]),
    );
  }

  String _gradeLabel(AppLocalizations l10n, String grade) => switch (grade) {
        'great' => l10n.gradeGreat,
        'good' => l10n.gradeGood,
        _ => l10n.gradeTryAgain,
      };

  Color _dotColor(String grade) => switch (grade) {
        'great' => const Color(0xFF2E7D32),
        'good' => const Color(0xFFF9A825),
        _ => const Color(0xFFC62828),
      };
}

/// FR-16.AC-1：兩條音高曲線畫在同一時間軸（x＝時間、y＝Hz；
/// null＝無聲段斷線；y 軸以兩曲線的最大值正規化）。
class _PitchPainter extends CustomPainter {
  _PitchPainter({
    required this.user,
    required this.standard,
    required this.userColor,
    required this.standardColor,
  });

  final List<double?> user;
  final List<double?> standard;
  final Color userColor;
  final Color standardColor;

  @override
  void paint(Canvas canvas, Size size) {
    final maxY = [...user, ...standard].whereType<double>().fold<double>(0, (a, b) => a > b ? a : b);
    if (maxY <= 0) return;
    const pad = 4.0;

    void draw(List<double?> values, Color color, bool dashed) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      // 有聲段各自成段（無聲段斷開）
      final segments = <Path>[];
      Path? current;
      for (var i = 0; i < values.length; i++) {
        final v = values[i];
        final x = size.width * i / (values.length - 1).clamp(1, values.length - 1);
        if (v == null) {
          if (current != null) segments.add(current);
          current = null;
          continue;
        }
        final y = pad + (1 - v / maxY) * (size.height - pad * 2);
        if (current == null) {
          current = Path()..moveTo(x, y);
        } else {
          current.lineTo(x, y);
        }
      }
      if (current != null) segments.add(current);
      for (final segment in segments) {
        _strokePath(canvas, segment, paint, dashed: dashed);
      }
    }

    draw(standard, standardColor, true);
    draw(user, userColor, false);
  }

  void _strokePath(Canvas canvas, Path path, Paint paint, {bool dashed = false}) {
    if (!dashed) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = metric.extractPath(distance, distance + 6);
        canvas.drawPath(next, paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_PitchPainter old) =>
      old.user != user || old.standard != standard || old.userColor != userColor;
}
