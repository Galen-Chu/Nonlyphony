/// 語言卡片（S03）：色條＋代碼徽章＋名稱＋譯文＋拼音（FR-04.AC-5、NFR-12）。
library;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'lang_badge.dart';

enum VariantStatus { loading, done, error }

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
  final VariantStatus status;

  VariantView copyWith({
    String? variantId,
    String? phraseId,
    String? text,
    String? romanization,
    String? ipa,
    bool? isSource,
    bool? cached,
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
        status: status ?? this.status,
      );
}

class LanguageCard extends StatelessWidget {
  const LanguageCard({
    super.key,
    required this.view,
    required this.isZh,
    this.onRetry,
    this.onPlay,
    this.playing = false,
    this.saved = false,
    this.onToggleSave,
    this.onShadow,
  });

  final VariantView view;
  final bool isZh;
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
