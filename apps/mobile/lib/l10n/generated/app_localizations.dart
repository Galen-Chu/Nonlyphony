import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Nonlyphony'**
  String get appTitle;

  /// No description provided for @tabTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get tabTranslate;

  /// No description provided for @tabReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get tabReview;

  /// No description provided for @tabCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get tabCards;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @onboardingNativeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your native language'**
  String get onboardingNativeTitle;

  /// No description provided for @onboardingNativeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explanations will be written in this language.'**
  String get onboardingNativeSubtitle;

  /// No description provided for @nativeLangZhHant.
  ///
  /// In en, this message translates to:
  /// **'Traditional Chinese'**
  String get nativeLangZhHant;

  /// No description provided for @nativeLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get nativeLangEn;

  /// No description provided for @onboardingServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to a server'**
  String get onboardingServerTitle;

  /// No description provided for @onboardingServerBody.
  ///
  /// In en, this message translates to:
  /// **'Nonlyphony needs a self-hosted server to translate. Enter the URL from your server admin.'**
  String get onboardingServerBody;

  /// No description provided for @onboardingServerConnect.
  ///
  /// In en, this message translates to:
  /// **'Validate & continue'**
  String get onboardingServerConnect;

  /// No description provided for @onboardingServerFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect. Check the URL and that the server is running.'**
  String get onboardingServerFailed;

  /// No description provided for @onboardingServerLater.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get onboardingServerLater;

  /// No description provided for @serverNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get serverNotSet;

  /// No description provided for @serverMissing.
  ///
  /// In en, this message translates to:
  /// **'No server set up yet, so translation is unavailable.'**
  String get serverMissing;

  /// No description provided for @serverSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get serverSetUp;

  /// No description provided for @onboardingConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning research (optional)'**
  String get onboardingConsentTitle;

  /// No description provided for @onboardingConsentBody.
  ///
  /// In en, this message translates to:
  /// **'With your consent, anonymized review records help improve multi-language learning design. You can change this anytime in Settings.'**
  String get onboardingConsentBody;

  /// No description provided for @onboardingConsentAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get onboardingConsentAgree;

  /// No description provided for @onboardingConsentSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingConsentSkip;

  /// No description provided for @onboardingTargetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick target languages'**
  String get onboardingTargetsTitle;

  /// No description provided for @onboardingTargetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max} selected'**
  String onboardingTargetsCount(Object count, Object max);

  /// No description provided for @onboardingTargetsCount_plural.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max} selected'**
  String onboardingTargetsCount_plural(Object count, Object max);

  /// No description provided for @onboardingTargetsTooFew.
  ///
  /// In en, this message translates to:
  /// **'Choose at least 2 languages.'**
  String get onboardingTargetsTooFew;

  /// No description provided for @onboardingTargetsTooMany.
  ///
  /// In en, this message translates to:
  /// **'Choose at most 6 languages.'**
  String get onboardingTargetsTooMany;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get onboardingStart;

  /// No description provided for @inputHint.
  ///
  /// In en, this message translates to:
  /// **'Type a sentence in any language'**
  String get inputHint;

  /// No description provided for @charCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/200'**
  String charCount(Object count);

  /// No description provided for @translateButton.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateButton;

  /// No description provided for @reviewDueToday.
  ///
  /// In en, this message translates to:
  /// **'Cards due today: {count}'**
  String reviewDueToday(Object count);

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cards due. Translate and save some sentences!'**
  String get reviewEmpty;

  /// No description provided for @cardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Saved cards will appear here.'**
  String get cardsEmpty;

  /// No description provided for @settingsLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get settingsLearning;

  /// No description provided for @settingsNativeLang.
  ///
  /// In en, this message translates to:
  /// **'Native language'**
  String get settingsNativeLang;

  /// No description provided for @settingsTargets.
  ///
  /// In en, this message translates to:
  /// **'Target languages'**
  String get settingsTargets;

  /// No description provided for @settingsShowIpa.
  ///
  /// In en, this message translates to:
  /// **'Show IPA'**
  String get settingsShowIpa;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsResearch.
  ///
  /// In en, this message translates to:
  /// **'Participate in learning research'**
  String get settingsResearch;

  /// No description provided for @settingsReminder.
  ///
  /// In en, this message translates to:
  /// **'Review reminders'**
  String get settingsReminder;

  /// No description provided for @reminderHint.
  ///
  /// In en, this message translates to:
  /// **'Once a day, only when cards are due'**
  String get reminderHint;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Turn them on for Nonlyphony in system settings.'**
  String get reminderDenied;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to review'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'You have cards due. A few minutes is enough.'**
  String get reminderBody;

  /// No description provided for @reminderTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning test is ready'**
  String get reminderTestTitle;

  /// No description provided for @reminderTestBody.
  ///
  /// In en, this message translates to:
  /// **'Open the Review tab to take it.'**
  String get reminderTestBody;

  /// No description provided for @settingsDeleteLocalData.
  ///
  /// In en, this message translates to:
  /// **'Delete local data'**
  String get settingsDeleteLocalData;

  /// No description provided for @settingsDeleteServerData.
  ///
  /// In en, this message translates to:
  /// **'Delete data on server'**
  String get settingsDeleteServerData;

  /// No description provided for @deleteLocalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cards, review records and offline audio'**
  String get deleteLocalSubtitle;

  /// No description provided for @deleteLocalConfirm.
  ///
  /// In en, this message translates to:
  /// **'All cards, review records and offline audio on this device will be deleted. This can\'t be undone. Your learning settings are kept, and data already uploaded to the server is not affected.'**
  String get deleteLocalConfirm;

  /// No description provided for @deleteLocalDone.
  ///
  /// In en, this message translates to:
  /// **'Local data deleted'**
  String get deleteLocalDone;

  /// No description provided for @deleteLocalFailed.
  ///
  /// In en, this message translates to:
  /// **'Deletion didn\'t finish. Please try again.'**
  String get deleteLocalFailed;

  /// No description provided for @deleteServerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Everything linked to you on the current server (guest identity, language settings, pronunciation scores, uploaded review records, translation reports and contribution records) will be deleted immediately. This can\'t be undone, and you will leave the learning research.\n\nPublished community sentences are kept but no longer linked to you. Cards on this device are not affected.'**
  String get deleteServerConfirm;

  /// No description provided for @deleteServerDone.
  ///
  /// In en, this message translates to:
  /// **'Server data deleted'**
  String get deleteServerDone;

  /// No description provided for @deleteServerFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Check your connection to the server and try again.'**
  String get deleteServerFailed;

  /// No description provided for @deleteConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteConfirmButton;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// No description provided for @machineGeneratedNotice.
  ///
  /// In en, this message translates to:
  /// **'Machine-generated. May contain errors.'**
  String get machineGeneratedNotice;

  /// No description provided for @languageBadgeSource.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get languageBadgeSource;

  /// No description provided for @contrastButton.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get contrastButton;

  /// No description provided for @contrastTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare & contrast'**
  String get contrastTitle;

  /// No description provided for @harmonyPlay.
  ///
  /// In en, this message translates to:
  /// **'Harmony play'**
  String get harmonyPlay;

  /// No description provided for @modeSequential.
  ///
  /// In en, this message translates to:
  /// **'In order'**
  String get modeSequential;

  /// No description provided for @modeInterleaved.
  ///
  /// In en, this message translates to:
  /// **'Interleaved'**
  String get modeInterleaved;

  /// No description provided for @stopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopButton;

  /// No description provided for @speedLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speedLabel;

  /// No description provided for @saveAll.
  ///
  /// In en, this message translates to:
  /// **'Save all'**
  String get saveAll;

  /// No description provided for @shadowTitle.
  ///
  /// In en, this message translates to:
  /// **'Shadow'**
  String get shadowTitle;

  /// No description provided for @listenStandard.
  ///
  /// In en, this message translates to:
  /// **'Listen to standard'**
  String get listenStandard;

  /// No description provided for @recordStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get recordStart;

  /// No description provided for @recordStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recordStop;

  /// No description provided for @recordCountdown.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String recordCountdown(Object seconds);

  /// No description provided for @gradeGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get gradeGreat;

  /// No description provided for @gradeGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get gradeGood;

  /// No description provided for @gradeTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gradeTryAgain;

  /// No description provided for @unsupportedScoring.
  ///
  /// In en, this message translates to:
  /// **'Scoring isn\'t available for this language yet. Record and compare with the standard audio.'**
  String get unsupportedScoring;

  /// No description provided for @playMyRecording.
  ///
  /// In en, this message translates to:
  /// **'Play my recording'**
  String get playMyRecording;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is needed to shadow'**
  String get micDenied;

  /// No description provided for @micOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get micOpenSettings;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed, please try again'**
  String get uploadFailed;

  /// No description provided for @tryAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get tryAgainButton;

  /// No description provided for @startReview.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get startReview;

  /// No description provided for @startDelayedTest.
  ///
  /// In en, this message translates to:
  /// **'Start delayed test'**
  String get startDelayedTest;

  /// No description provided for @reviewProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {index} of {total}'**
  String reviewProgress(Object index, Object total);

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s review complete!'**
  String get reviewDone;

  /// No description provided for @qTypeSpeak.
  ///
  /// In en, this message translates to:
  /// **'Say it'**
  String get qTypeSpeak;

  /// No description provided for @qTypeListen.
  ///
  /// In en, this message translates to:
  /// **'Listen & pick'**
  String get qTypeListen;

  /// No description provided for @qTypeCloze.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get qTypeCloze;

  /// No description provided for @sayItPrompt.
  ///
  /// In en, this message translates to:
  /// **'Say this in {lang}'**
  String sayItPrompt(Object lang);

  /// No description provided for @selfForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot'**
  String get selfForgot;

  /// No description provided for @selfFuzzy.
  ///
  /// In en, this message translates to:
  /// **'Fuzzy'**
  String get selfFuzzy;

  /// No description provided for @selfRemembered.
  ///
  /// In en, this message translates to:
  /// **'Remembered'**
  String get selfRemembered;

  /// No description provided for @chooseSentence.
  ///
  /// In en, this message translates to:
  /// **'Pick the sentence you heard'**
  String get chooseSentence;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get wrong;

  /// No description provided for @clozePrompt.
  ///
  /// In en, this message translates to:
  /// **'Fill in the blank'**
  String get clozePrompt;

  /// No description provided for @submitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitAnswer;

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextQuestion;

  /// No description provided for @backToCards.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get backToCards;

  /// No description provided for @onboardingTargetsRange.
  ///
  /// In en, this message translates to:
  /// **'As a study participant: choose {min}–{max} target languages.'**
  String onboardingTargetsRange(Object min, Object max);

  /// No description provided for @contrastUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Explanation temporarily unavailable'**
  String get contrastUnavailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @sectionTypeWordOrder.
  ///
  /// In en, this message translates to:
  /// **'Word order'**
  String get sectionTypeWordOrder;

  /// No description provided for @sectionTypeKeyWords.
  ///
  /// In en, this message translates to:
  /// **'Key words'**
  String get sectionTypeKeyWords;

  /// No description provided for @sectionTypePoliteness.
  ///
  /// In en, this message translates to:
  /// **'Formality'**
  String get sectionTypePoliteness;

  /// No description provided for @sectionTypeGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get sectionTypeGrammar;

  /// No description provided for @sectionTypeCulture.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get sectionTypeCulture;

  /// No description provided for @reportButton.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportButton;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a translation issue'**
  String get reportTitle;

  /// No description provided for @reportPickVariant.
  ///
  /// In en, this message translates to:
  /// **'Which language has the issue?'**
  String get reportPickVariant;

  /// No description provided for @reportCategoryWrongMeaning.
  ///
  /// In en, this message translates to:
  /// **'Wrong meaning'**
  String get reportCategoryWrongMeaning;

  /// No description provided for @reportCategoryUnnatural.
  ///
  /// In en, this message translates to:
  /// **'Unnatural'**
  String get reportCategoryUnnatural;

  /// No description provided for @reportCategoryWrongRomanization.
  ///
  /// In en, this message translates to:
  /// **'Romanization error'**
  String get reportCategoryWrongRomanization;

  /// No description provided for @reportCategoryOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive'**
  String get reportCategoryOffensive;

  /// No description provided for @reportCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportCategoryOther;

  /// No description provided for @reportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Additional note (optional)'**
  String get reportNoteHint;

  /// No description provided for @reportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get reportSubmit;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Reported, thank you'**
  String get reportSent;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Report failed, try again later'**
  String get reportFailed;

  /// No description provided for @darkModeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get darkModeSystem;

  /// No description provided for @darkModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get darkModeLight;

  /// No description provided for @darkModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkModeDark;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @interferenceHint.
  ///
  /// In en, this message translates to:
  /// **'{langs} belong to the same {branch} branch and may interfere with each other early on.'**
  String interferenceHint(Object langs, Object branch);

  /// No description provided for @cognitiveLoadHint.
  ///
  /// In en, this message translates to:
  /// **'More than 3 languages is a heavier cognitive load — add more once you feel comfortable.'**
  String get cognitiveLoadHint;

  /// No description provided for @settingsTargetsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get settingsTargetsEdit;

  /// No description provided for @settingsTargetsEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust target languages'**
  String get settingsTargetsEditorTitle;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @registerLabel.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerLabel;

  /// No description provided for @registerFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get registerFormal;

  /// No description provided for @registerCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get registerCasual;

  /// No description provided for @voiceHoldToTalk.
  ///
  /// In en, this message translates to:
  /// **'Hold the mic to speak'**
  String get voiceHoldToTalk;

  /// No description provided for @voiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording {seconds}s (release to stop, max 15s)'**
  String voiceRecording(Object seconds);

  /// No description provided for @asrProcessing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing…'**
  String get asrProcessing;

  /// No description provided for @asrFailed.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition failed, try again'**
  String get asrFailed;

  /// No description provided for @micPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is needed for voice input'**
  String get micPermissionNeeded;

  /// No description provided for @detectedInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Detected input language: {lang}'**
  String detectedInputLabel(Object lang);

  /// No description provided for @cardsTabMine.
  ///
  /// In en, this message translates to:
  /// **'My cards'**
  String get cardsTabMine;

  /// No description provided for @cardsTabPhrasebook.
  ///
  /// In en, this message translates to:
  /// **'Phrasebook'**
  String get cardsTabPhrasebook;

  /// No description provided for @phrasebookTopicAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get phrasebookTopicAll;

  /// No description provided for @phrasebookTopicTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get phrasebookTopicTravel;

  /// No description provided for @phrasebookTopicWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get phrasebookTopicWork;

  /// No description provided for @phrasebookTopicDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get phrasebookTopicDaily;

  /// No description provided for @phrasebookCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get phrasebookCollect;

  /// No description provided for @phrasebookNoVariants.
  ///
  /// In en, this message translates to:
  /// **'No reviewed translations yet — they will be machine-translated when collected.'**
  String get phrasebookNoVariants;

  /// No description provided for @phrasebookEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sentences in this topic yet.'**
  String get phrasebookEmpty;

  /// No description provided for @communityContribute.
  ///
  /// In en, this message translates to:
  /// **'Contribute a sentence'**
  String get communityContribute;

  /// No description provided for @communityContributeTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribute to the community library'**
  String get communityContributeTitle;

  /// No description provided for @communityContributeHint.
  ///
  /// In en, this message translates to:
  /// **'Write a sentence in your native language. After review it joins everyone\'s library and is machine-translated into all target languages.'**
  String get communityContributeHint;

  /// No description provided for @communityTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic (optional)'**
  String get communityTopicLabel;

  /// No description provided for @communityTopicNone.
  ///
  /// In en, this message translates to:
  /// **'No topic'**
  String get communityTopicNone;

  /// No description provided for @communityCc0.
  ///
  /// In en, this message translates to:
  /// **'I agree to release this contribution under CC0 1.0 (public domain: no rights reserved; anyone may use and modify it freely).'**
  String get communityCc0;

  /// No description provided for @communitySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get communitySubmit;

  /// No description provided for @communitySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted — it will appear after review.'**
  String get communitySubmitted;

  /// No description provided for @communityDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already in the library, or already contributed.'**
  String get communityDuplicate;

  /// No description provided for @communityRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Daily contribution limit reached.'**
  String get communityRateLimited;

  /// No description provided for @communityFailed.
  ///
  /// In en, this message translates to:
  /// **'Submission failed. Please try again later.'**
  String get communityFailed;

  /// No description provided for @communityBadge.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityBadge;

  /// No description provided for @phrasebookLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get phrasebookLoading;

  /// No description provided for @phrasebookLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the phrasebook'**
  String get phrasebookLoadFailed;

  /// No description provided for @collectFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to collect, try again'**
  String get collectFailed;

  /// No description provided for @reviewedBadge.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reviewedBadge;

  /// No description provided for @settingsServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get settingsServer;

  /// No description provided for @serverSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch server'**
  String get serverSwitch;

  /// No description provided for @serverCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get serverCurrent;

  /// No description provided for @serverUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Self-hosted server URL (e.g. https://example.com/v1)'**
  String get serverUrlHint;

  /// No description provided for @serverValidate.
  ///
  /// In en, this message translates to:
  /// **'Validate & switch'**
  String get serverValidate;

  /// No description provided for @serverValidateFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect or validate — keeping the current server.'**
  String get serverValidateFailed;

  /// No description provided for @serverSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to {name}'**
  String serverSwitched(Object name);

  /// No description provided for @serverUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported by this server'**
  String get serverUnsupported;

  /// No description provided for @alignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Word alignment (tap to compare)'**
  String get alignmentTitle;

  /// No description provided for @tutorButton.
  ///
  /// In en, this message translates to:
  /// **'Ask tutor'**
  String get tutorButton;

  /// No description provided for @tutorTitle.
  ///
  /// In en, this message translates to:
  /// **'AI tutor'**
  String get tutorTitle;

  /// No description provided for @tutorHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a language question about this sentence'**
  String get tutorHint;

  /// No description provided for @tutorSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get tutorSend;

  /// No description provided for @tutorFailed.
  ///
  /// In en, this message translates to:
  /// **'The answer is unavailable right now, try again'**
  String get tutorFailed;

  /// No description provided for @settingsStats.
  ///
  /// In en, this message translates to:
  /// **'Learning stats'**
  String get settingsStats;

  /// No description provided for @statsLearned.
  ///
  /// In en, this message translates to:
  /// **'Sentences learned'**
  String get statsLearned;

  /// No description provided for @statsRecall30d.
  ///
  /// In en, this message translates to:
  /// **'30-day recall accuracy'**
  String get statsRecall30d;

  /// No description provided for @statsPronunciationDist.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation grade distribution'**
  String get statsPronunciationDist;

  /// No description provided for @statsConfusionErrors.
  ///
  /// In en, this message translates to:
  /// **'Confusion errors'**
  String get statsConfusionErrors;

  /// No description provided for @statsLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Stats are computed from on-device data only.'**
  String get statsLocalOnly;

  /// No description provided for @statsNoData.
  ///
  /// In en, this message translates to:
  /// **'No learning records yet — translate and save some sentences!'**
  String get statsNoData;

  /// No description provided for @influenceHint.
  ///
  /// In en, this message translates to:
  /// **'May be influenced by {lang}'**
  String influenceHint(Object lang);

  /// No description provided for @wrongPhonemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mispronounced phonemes'**
  String get wrongPhonemeLabel;

  /// No description provided for @pitchCurveTitle.
  ///
  /// In en, this message translates to:
  /// **'Pitch curves'**
  String get pitchCurveTitle;

  /// No description provided for @pitchLegendUser.
  ///
  /// In en, this message translates to:
  /// **'My pitch'**
  String get pitchLegendUser;

  /// No description provided for @pitchLegendStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard audio'**
  String get pitchLegendStandard;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
