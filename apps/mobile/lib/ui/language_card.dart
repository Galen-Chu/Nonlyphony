/// 語言卡片（S03）：色條＋代碼徽章＋名稱＋譯文＋拼音（FR-04.AC-5、NFR-12）；
/// 混淆點標記（FR-11）：命中詞下方虛線、點擊展開說明。
library;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../api/nonlyphony_api.dart';
import '../design/tokens.dart';
import 'lang_badge.dart';

enum VariantStatus { loading, done, error }

/// code point 索引 → UTF-16 索引（API 的 start/end 是 Python 字元索引）
(int, int) utf16SpanOf(String text, int cpStart, int cpEnd) {
  var cp = 0;
  var u16 = 0;
  var start = -1;
  var end = -1;
  for (final rune in text.runes) {
    if (cp == cpStart) start = u16;
    if (cp == cpEnd) end = u16;
    u16 += rune > 0xFFFF ? 2 : 1;
    cp++;
  }
  if (cp == cpStart) start = u16;
  if (cp == cpEnd) end = u16;
  return (start, end);
}

/// FR-11.AC-1：命中詞下方標記（虛線）並可點擊展開說明。
class ConfusionMarkedText extends StatefulWidget {
  const ConfusionMarkedText({
    super.key,
    required this.text,
    required this.hits,
    required this.isZh,
    required this.accent,
  });

  final String text;
  final List<ConfusionHit> hits; // 已依 lang 過濾、start 排序
  final bool isZh;
  final Color accent;

  @override
  State<ConfusionMarkedText> createState() => _ConfusionMarkedTextState();
}

class _ConfusionMarkedTextState extends State<ConfusionMarkedText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  void _showHit(BuildContext context, ConfusionHit hit) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isZh ? '易混淆' : 'Watch out',
                style: Theme.of(sheetContext)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: widget.accent),
              ),
              const SizedBox(height: Spacing.sm),
              Text(hit.explanation, style: Theme.of(sheetContext).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final theme = Theme.of(context);
    final spans = <InlineSpan>[];
    var cursor = 0; // UTF-16
    for (final hit in widget.hits) {
      final (start, end) = utf16SpanOf(widget.text, hit.start, hit.end);
      if (start < cursor || end <= start || end > widget.text.length) continue;
      if (start > cursor) {
        spans.add(TextSpan(text: widget.text.substring(cursor, start)));
      }
      final recognizer = TapGestureRecognizer()
        ..onTap = () => _showHit(context, hit);
      _recognizers.add(recognizer);
      spans.add(
        TextSpan(
          text: widget.text.substring(start, end),
          recognizer: recognizer,
          style: theme.textTheme.bodyLarge?.copyWith(
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.dashed,
            decorationColor: widget.accent,
            decorationThickness: 2.0,
          ),
        ),
      );
      cursor = end;
    }
    if (cursor < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(cursor)));
    }
    return Text.rich(
      TextSpan(style: theme.textTheme.bodyLarge, children: spans),
      key: const ValueKey('confusion-marked-text'),
    );
  }
}

class VariantView {
  const VariantView({
    required this.lang,
    this.variantId,
    this.phraseId,
    this.text,
    this.romanization,
    this.ipa,
    this.isSource = false,
    this.cached = false,
    this.register = 'neutral', // FR-07：語氣（SSE variant.register）
    this.status = VariantStatus.loading,
  });

  final String lang;
  final String? variantId; // 回報錯誤（FR-08）與播放（T1.10）用
  final String? phraseId; // 收藏句卡時記錄（交錯出題避免同 phrase 連續）
  final String? text;
  final String? romanization;
  final String? ipa;
  final bool isSource;
  final bool cached;
  final String register;
  final VariantStatus status;

  VariantView copyWith({
    String? variantId,
    String? phraseId,
    String? text,
    String? romanization,
    String? ipa,
    bool? isSource,
    bool? cached,
    String? register,
    VariantStatus? status,
  }) =>
      VariantView(
        lang: lang,
        variantId: variantId ?? this.variantId,
        phraseId: phraseId ?? this.phraseId,
        text: text ?? this.text,
        romanization: romanization ?? this.romanization,
        ipa: ipa ?? this.ipa,
        isSource: isSource ?? this.isSource,
        cached: cached ?? this.cached,
        register: register ?? this.register,
        status: status ?? this.status,
      );
}

class LanguageCard extends StatelessWidget {
  const LanguageCard({
    super.key,
    required this.view,
    required this.isZh,
    this.hits = const [],
    this.onRetry,
    this.onPlay,
    this.playing = false,
    this.saved = false,
    this.onToggleSave,
    this.onShadow,
  });

  final VariantView view;
  final bool isZh;

  /// FR-11：此語言命中的混淆點（已過濾、排序）
  final List<ConfusionHit> hits;
  final VoidCallback? onRetry;

  /// 播放單語（FR-12.AC-1）；status != done 或無 variantId 時為 null
  final VoidCallback? onPlay;

  /// 和聲播放中：色條加粗並高亮（ui-spec S03、FR-13.AC-1）
  final bool playing;

  /// 已收藏（FR-17.AC-2）；再點切換
  final bool saved;
  final VoidCallback? onToggleSave;

  /// 跟讀（FR-14，開 S05）；status != done 或無 variantId 時為 null
  final VoidCallback? onShadow;

  @override
  Widget build(BuildContext context) {
    final style = view.isSource ? langStyleOf('source') : langStyleOf(view.lang);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? style.dark : style.light;
    final theme = Theme.of(context);

    return Container(
      key: ValueKey('lang-card-${view.lang}'),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            width: playing
                ? LanguageCardMetrics.accentBarWidth * 2.5
                : LanguageCardMetrics.accentBarWidth,
            color: accent,
          ),
        ),
        borderRadius: BorderRadius.circular(Radii.sm),
        color: isDark ? const Color(0xFF1A1D23) : const Color(0xFFF6F7F9),
      ),
      padding: const EdgeInsets.all(LanguageCardMetrics.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LangBadge(style: style),
              const SizedBox(width: Spacing.sm),
              Text(
                isZh ? style.nameZhHant : style.nameEn,
                style: theme.textTheme.labelSmall,
              ),
              const Spacer(),
              if (playing)
                Padding(
                  padding: const EdgeInsets.only(right: Spacing.xs),
                  child: Icon(Icons.graphic_eq, size: 18, color: accent,
                      semanticLabel: isZh ? '播放中' : 'playing'),
                ),
              // is_source 時名稱已是「原文」，角落只標示快取
              if (!view.isSource && view.cached)
                Text(isZh ? '快取' : 'cached', style: theme.textTheme.labelSmall),
              if (onToggleSave != null)
                IconButton(
                  onPressed: onToggleSave,
                  icon: Icon(saved ? Icons.star : Icons.star_border, color: accent),
                  tooltip: isZh ? '收藏' : 'Save',
                ),
              if (onShadow != null)
                IconButton(
                  onPressed: onShadow,
                  icon: Icon(Icons.record_voice_over, color: accent),
                  tooltip: isZh ? '跟讀' : 'Shadow',
                ),
              if (onPlay != null)
                IconButton(
                  onPressed: onPlay,
                  icon: Icon(Icons.play_arrow, color: accent),
                  tooltip: isZh ? '播放' : 'Play',
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          if (view.status == VariantStatus.loading)
            _skeleton(theme)
          else if (view.status == VariantStatus.error)
            Row(
              children: [
                Text(isZh ? '翻譯失敗' : 'failed', style: theme.textTheme.bodyMedium),
                const Spacer(),
                OutlinedButton(onPressed: onRetry, child: Text(isZh ? '重試' : 'Retry')),
              ],
            )
          else ...[
            if (hits.isNotEmpty && view.text != null)
              ConfusionMarkedText(
                text: view.text!,
                hits: hits,
                isZh: isZh,
                accent: accent,
              )
            else
              Text(view.text ?? '', style: theme.textTheme.bodyLarge),
            if (view.romanization?.isNotEmpty == true) ...[
              const SizedBox(height: Spacing.xs),
              Text(view.romanization!, style: theme.textTheme.labelSmall),
            ],
          ],
        ],
      ),
    );
  }

  Widget _skeleton(ThemeData theme) => Container(
        height: 20,
        decoration: BoxDecoration(
          color: theme.dividerColor,
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
      );
}
