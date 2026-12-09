// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Nonlyphony';

  @override
  String get tabTranslate => 'Translate';

  @override
  String get tabReview => 'Review';

  @override
  String get tabCards => 'Cards';

  @override
  String get tabSettings => 'Settings';

  @override
  String get onboardingNativeTitle => 'Your native language';

  @override
  String get onboardingNativeSubtitle =>
      'Explanations will be written in this language.';

  @override
  String get nativeLangZhHant => 'Traditional Chinese';

  @override
  String get nativeLangEn => 'English';

  @override
  String get onboardingConsentTitle => 'Learning research (optional)';

  @override
  String get onboardingConsentBody =>
      'With your consent, anonymized review records help improve multi-language learning design. You can change this anytime in Settings.';

  @override
  String get onboardingConsentAgree => 'Agree';

  @override
  String get onboardingConsentSkip => 'Skip';

  @override
  String get onboardingTargetsTitle => 'Pick target languages';

  @override
  String onboardingTargetsCount(Object count, Object max) {
    return '$count/$max selected';
  }

  @override
  String onboardingTargetsCount_plural(Object count, Object max) {
    return '$count/$max selected';
  }

  @override
  String get onboardingTargetsTooFew => 'Choose at least 2 languages.';

  @override
  String get onboardingTargetsTooMany => 'Choose at most 6 languages.';

  @override
  String get onboardingStart => 'Start learning';

  @override
  String get inputHint => 'Type a sentence in any language';

  @override
  String charCount(Object count) {
    return '$count/200';
  }

  @override
  String get translateButton => 'Translate';

  @override
  String reviewDueToday(Object count) {
    return 'Cards due today: $count';
  }

  @override
  String get reviewEmpty => 'No cards due. Translate and save some sentences!';

  @override
  String get cardsEmpty => 'Saved cards will appear here.';

  @override
  String get settingsLearning => 'Learning';

  @override
  String get settingsNativeLang => 'Native language';

  @override
  String get settingsTargets => 'Target languages';

  @override
  String get settingsShowIpa => 'Show IPA';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsKeepRecordings => 'Keep recordings';

  @override
  String get settingsResearch => 'Participate in learning research';

  @override
  String get settingsDeleteLocalData => 'Delete local data';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get machineGeneratedNotice => 'Machine-generated. May contain errors.';

  @override
  String get languageBadgeSource => 'Original';

  @override
  String get darkModeSystem => 'Follow system';

  @override
  String get darkModeLight => 'Light';

  @override
  String get darkModeDark => 'Dark';

  @override
  String get settingsAppearance => 'Appearance';
}
