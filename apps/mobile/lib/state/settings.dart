/// 學習設定（FR-02）：母語、目標語言（順序＝顯示與播放順序）、顯示 IPA、外觀。
/// 訪客資料只存裝置（ADR-007）——shared_preferences。
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const targetLangOrderable = ['en', 'ja', 'ko', 'es', 'fr', 'de'];
const kMinTargets = 2; // FR-02.AC-3（A/B A 組例外於階段 1 T1.16 處理）
const kMaxTargets = 6;
const kDefaultReminderMinute = 20 * 60;

class AppSettings {
  const AppSettings({
    this.onboardingComplete = false,
    this.nativeLang = 'zh-Hant',
    this.targets = const [],
    this.showIpa = false,
    this.researchConsent = false,
    this.themeMode = ThemeMode.system,
    this.reminderEnabled = false,
    this.reminderMinute = kDefaultReminderMinute,
  });

  final bool onboardingComplete;
  final String nativeLang;

  /// 目標語言，順序即顯示與和聲播放順序（openapi LanguageSettings.targets）
  final List<String> targets;
  final bool showIpa;
  final bool researchConsent;
  final ThemeMode themeMode;
  final bool reminderEnabled;

  /// 每日提醒時間：當地時間，自午夜起的分鐘數
  final int reminderMinute;

  AppSettings copyWith({
    bool? onboardingComplete,
    String? nativeLang,
    List<String>? targets,
    bool? showIpa,
    bool? researchConsent,
    ThemeMode? themeMode,
    bool? reminderEnabled,
    int? reminderMinute,
  }) =>
      AppSettings(
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        nativeLang: nativeLang ?? this.nativeLang,
        targets: targets ?? this.targets,
        showIpa: showIpa ?? this.showIpa,
        researchConsent: researchConsent ?? this.researchConsent,
        themeMode: themeMode ?? this.themeMode,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderMinute: reminderMinute ?? this.reminderMinute,
      );

  /// FR-02.AC-2：母語為 en 時，en 不出現在目標語言選項
  List<String> selectableTargets() => switch (nativeLang) {
        'en' => targetLangOrderable.where((l) => l != 'en').toList(),
        _ => targetLangOrderable,
      };
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _keyOnboard = 'onboardingComplete';
  static const _keyNative = 'nativeLang';
  static const _keyTargets = 'targets';
  static const _keyIpa = 'showIpa';
  static const _keyResearch = 'researchConsent';
  static const _keyTheme = 'themeMode';
  static const _keyReminder = 'reminderEnabled';
  static const _keyReminderMinute = 'reminderMinute';

  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = _prefs;
    return AppSettings(
      onboardingComplete: p.getBool(_keyOnboard) ?? false,
      nativeLang: p.getString(_keyNative) ?? 'zh-Hant',
      targets: p.getStringList(_keyTargets) ?? const [],
      showIpa: p.getBool(_keyIpa) ?? false,
      researchConsent: p.getBool(_keyResearch) ?? false,
      themeMode: ThemeMode.values.asNameMap()[p.getString(_keyTheme)] ?? ThemeMode.system,
      reminderEnabled: p.getBool(_keyReminder) ?? false,
      reminderMinute: p.getInt(_keyReminderMinute) ?? kDefaultReminderMinute,
    );
  }

  Future<void> _persist(void Function(SharedPreferences p) write) async {
    // 呼叫端已先更新 state；這裡只寫入裝置
    write(_prefs);
  }

  Future<void> completeOnboarding({
    required String nativeLang,
    required List<String> targets,
    required bool researchConsent,
  }) async {
    state = state.copyWith(
      onboardingComplete: true,
      nativeLang: nativeLang,
      targets: targets,
      researchConsent: researchConsent,
    );
    await _persist((p) {
      p.setBool(_keyOnboard, true);
      p.setString(_keyNative, nativeLang);
      p.setStringList(_keyTargets, targets);
      p.setBool(_keyResearch, researchConsent);
    });
  }

  Future<void> setTargets(List<String> targets) async {
    state = state.copyWith(targets: targets);
    await _persist((p) => p.setStringList(_keyTargets, targets));
  }

  Future<void> setShowIpa(bool value) async {
    state = state.copyWith(showIpa: value);
    await _persist((p) => p.setBool(_keyIpa, value));
  }

  Future<void> setResearchConsent(bool value) async {
    state = state.copyWith(researchConsent: value);
    await _persist((p) => p.setBool(_keyResearch, value));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _persist((p) => p.setString(_keyTheme, mode.name));
  }

  Future<void> setReminderEnabled(bool value) async {
    state = state.copyWith(reminderEnabled: value);
    await _persist((p) => p.setBool(_keyReminder, value));
  }

  Future<void> setReminderMinute(int value) async {
    state = state.copyWith(reminderMinute: value);
    await _persist((p) => p.setInt(_keyReminderMinute, value));
  }
}

final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('須在 main() 以 ProviderScope overrides 覆寫');
});

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
