/// 設計變數（對應 docs/design/design-tokens.json；測試驗證兩者一致）。
///
/// 顏色不可作為辨識語言的唯一依據：卡片必須同時顯示語言代碼徽章（NFR-12）。
library;

import 'package:material_ui/material_ui.dart';

@immutable
class LangStyle {
  const LangStyle({
    required this.code,
    required this.badge,
    required this.light,
    required this.dark,
    required this.nameZhHant,
    required this.nameEn,
    required this.family,
  });

  final String code;
  final String badge;
  final Color light;
  final Color dark;
  final String nameZhHant;
  final String nameEn;
  final String family; // 語系（FR-03 干擾提示用）
}

const langStyles = <String, LangStyle>{
  'en': LangStyle(
    code: 'en',
    badge: 'EN',
    light: Color(0xFF0072B2),
    dark: Color(0xFF5AB0E8),
    nameZhHant: '英文',
    nameEn: 'English',
    family: 'germanic',
  ),
  'ja': LangStyle(
    code: 'ja',
    badge: 'JA',
    light: Color(0xFFD55E00),
    dark: Color(0xFFFF8A3D),
    nameZhHant: '日文',
    nameEn: 'Japanese',
    family: 'japonic',
  ),
  'ko': LangStyle(
    code: 'ko',
    badge: 'KO',
    light: Color(0xFF009E73),
    dark: Color(0xFF3FD3A5),
    nameZhHant: '韓文',
    nameEn: 'Korean',
    family: 'koreanic',
  ),
  'es': LangStyle(
    code: 'es',
    badge: 'ES',
    light: Color(0xFFB57F00),
    dark: Color(0xFFF2C14E),
    nameZhHant: '西班牙文',
    nameEn: 'Spanish',
    family: 'romance',
  ),
  'fr': LangStyle(
    code: 'fr',
    badge: 'FR',
    light: Color(0xFFB4568F),
    dark: Color(0xFFE59CC8),
    nameZhHant: '法文',
    nameEn: 'French',
    family: 'romance',
  ),
  'de': LangStyle(
    code: 'de',
    badge: 'DE',
    light: Color(0xFF3E8EBF),
    dark: Color(0xFF8CCBF0),
    nameZhHant: '德文',
    nameEn: 'German',
    family: 'germanic',
  ),
  'source': LangStyle(
    code: 'source',
    badge: '原文 / Original',
    light: Color(0xFF5F6368),
    dark: Color(0xFFBDC1C6),
    nameZhHant: '原文',
    nameEn: 'Original',
    family: '',
  ),
};

LangStyle langStyleOf(String code) =>
    langStyles[code] ??
    (throw ArgumentError('未知語言代碼：$code（顏色只能來自 design tokens）'));

/// 字級（design tokens font.size）
class FontSizes {
  static const caption = 12.0;
  static const body = 15.0;
  static const bodyLarge = 17.0;
  static const title = 20.0;
  static const headline = 24.0;
}

/// 間距（design tokens space）
class Spacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// 圓角（design tokens radius）
class Radii {
  static const sm = 6.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const pill = 999.0;
}

/// 語言卡片（design tokens languageCard）
class LanguageCardMetrics {
  static const accentBarWidth = 4.0;
  static const padding = 16.0;
  static const gap = 12.0;
  static const minTouchTarget = 44.0;
}

/// 和聲播放（design tokens motion）
class Motion {
  static const harmonyGapMs = 800;
  static const highlightFadeMs = 200;
}

/// 發音等級門檻（design tokens pronunciationGrade；門檻初值 docs/05 §6）
class GradeThresholds {
  static const greatMin = 80;
  static const goodMin = 60;
}

const gradeLabelZh = {'great': '很棒', 'good': '不錯', 'try_again': '再試一次'};
const gradeLabelEn = {'great': 'Great', 'good': 'Good', 'try_again': 'Try again'};
