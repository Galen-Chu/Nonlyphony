/// S02 翻譯首頁（FR-04 輸入；T2.04 FR-05 語音輸入：長按麥克風；
/// T3.03 FR-27：裝置端 ASR 離線後備——OS 引擎可用時直接邊聽邊轉）。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../audio/device_speech.dart';
import '../audio/recorder.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/session.dart';
import '../state/settings.dart';
import 'lang_badge.dart';
import 'results_screen.dart';
import 'server_setup.dart';

class TranslateScreen extends ConsumerStatefulWidget {
  const TranslateScreen({super.key});

  @override
  ConsumerState<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends ConsumerState<TranslateScreen> {
  static const maxLength = 200; // FR-04.AC-2
  static const maxRecordSeconds = 15; // FR-05.AC-1
  final _controller = TextEditingController();
  bool _recording = false;
  bool _transcribing = false;
  int _remaining = maxRecordSeconds;
  String? _detectedLang; // FR-05.AC-2：ASR 偵測語言＝輸入語言預設
  Timer? _timer;

  /// T3.03：裝置端 ASR（OS 引擎可用時以此取代錄音＋伺服器轉寫）
  bool _usingDeviceAsr = false;
  String _deviceWords = '';

  /// 用過才有值；dispose 時不能再用 ref
  RecorderSink? _usedSink;

  RecorderSink get _sink {
    final sink = ref.read(recorderSinkProvider);
    _usedSink = sink;
    return sink;
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_usedSink?.discard()); // 錄音途中離開：停止麥克風並刪除錄音檔
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (_recording || _transcribing) return;

    // FR-27.AC-1：裝置端引擎可用 → 直接 live 辨識（離線也可用）
    if (await _tryStartDeviceAsr()) return;

    if (!await _sink.hasPermission()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).micPermissionNeeded)),
      );
      return;
    }
    await _sink.start();
    setState(() {
      _recording = true;
      _remaining = maxRecordSeconds;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining -= 1);
      if (_remaining <= 0) _stopAndTranscribe(); // ≤15 秒自動停
    });
  }

  /// 回傳 true 表示裝置端 ASR 已啟動（伺服器流程不需要跑）
  Future<bool> _tryStartDeviceAsr() async {
    final asr = ref.read(deviceAsrProvider);
    try {
      final ready = await asr.initialize() && asr.available;
      if (!ready) return false;
      _deviceWords = '';
      asr.start(
        lang: _detectedLang ?? 'zh-Hant',
        onResult: (words) {
          if (words.isNotEmpty) _deviceWords = words;
        },
      );
      if (!mounted) return false;
      setState(() {
        _recording = true;
        _usingDeviceAsr = true;
        _remaining = maxRecordSeconds;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() => _remaining -= 1);
        if (_remaining <= 0) _stopAndTranscribe();
      });
      return true;
    } on Exception {
      return false; // FR-27.AC-2：裝置端不可用 → 伺服器流程
    }
  }

  Future<void> _stopAndTranscribe() async {
    _timer?.cancel();
    if (!_recording) return;
    if (_usingDeviceAsr) {
      await ref.read(deviceAsrProvider).stop();
      if (!mounted) return;
      setState(() {
        _recording = false;
        _usingDeviceAsr = false;
      });
      if (_deviceWords.isNotEmpty) {
        _controller.text = _deviceWords; // AC-1：填入輸入框，可修改後送出
        setState(() {}); // 更新字數
      }
      return;
    }
    final recording = await _sink.stop();
    await _sink.discard(); // 內容已讀入記憶體，不留檔案
    if (!mounted) return;
    if (recording == null) {
      setState(() => _recording = false);
      return;
    }
    setState(() {
      _recording = false;
      _transcribing = true;
    });
    try {
      final api = ref.read(apiProvider);
      final token = await ref.read(tokenProvider.future);
      final result = await api.transcribe(audioBytes: recording.bytes, token: token);
      if (!mounted) return;
      setState(() {
        _controller.text = result.text; // AC-1：填入輸入框，可修改後送出
        _detectedLang = result.detectedLang; // AC-2
        _transcribing = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() => _transcribing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).asrFailed)),
      );
    }
  }

  void _cancelRecording() {
    _timer?.cancel();
    if (!_recording) return;
    if (_usingDeviceAsr) {
      ref.read(deviceAsrProvider).stop();
      _usingDeviceAsr = false;
    } else {
      _sink.discard(); // 取消：丟棄錄音不上傳
    }
    setState(() => _recording = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final length = _controller.value.text.characters.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabTranslate),
        actions: [
          // 右上：目前目標語言縮圖（點擊進設定）
          IconButton(
            tooltip: l10n.settingsTargets,
            onPressed: () => context.go('/settings'),
            icon: Row(children: [for (final code in settings.targets.take(3)) LangBadge(style: langStyleOf(code))]),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ServerMissingBanner(),
            TextField(
              controller: _controller,
              maxLength: maxLength,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.inputHint,
                border: const OutlineInputBorder(),
                counterText: l10n.charCount(length),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Spacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    // T1.06：送出 → S03 多語結果（SSE 串流）
                    onPressed: length >= 1
                        ? () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ResultsScreen(
                                  text: _controller.text,
                                  sourceLang: _detectedLang,
                                ),
                              ),
                            )
                        : null,
                    child: Text(l10n.translateButton),
                  ),
                ),
                const SizedBox(width: Spacing.md),
                // FR-05.AC-1：長按錄音、放開轉文字
                // （不用 IconButton/Tooltip：其內建長按手勢會與長按錄音搶手勢）
                GestureDetector(
                  onLongPressStart: (_) => _startRecording(),
                  onLongPressEnd: (_) => _stopAndTranscribe(),
                  onLongPressCancel: _cancelRecording,
                  child: Semantics(
                    label: l10n.voiceHoldToTalk,
                    button: true,
                    child: Container(
                      padding: const EdgeInsets.all(Spacing.md),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                      child: Icon(
                        _recording ? Icons.stop_circle : Icons.mic,
                        color: _recording
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_recording)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Text(
                  l10n.voiceRecording(maxRecordSeconds - _remaining + 1),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              ),
            if (_transcribing)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Text(l10n.asrProcessing, style: Theme.of(context).textTheme.labelMedium),
              ),
            if (!_recording && !_transcribing && _detectedLang != null)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Text(
                  l10n.detectedInputLabel(_detectedLang!.toUpperCase()),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            const SizedBox(height: Spacing.xl),
            Text(l10n.machineGeneratedNotice,
                style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
