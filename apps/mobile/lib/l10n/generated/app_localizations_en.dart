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
  String get onboardingServerTitle => 'Connect to a server';

  @override
  String get onboardingServerBody =>
      'Nonlyphony needs a self-hosted server to translate. Enter the URL from your server admin.';

  @override
  String get onboardingServerConnect => 'Validate & continue';

  @override
  String get onboardingServerFailed =>
      'Cannot connect. Check the URL and that the server is running.';

  @override
  String get onboardingServerLater => 'Set up later';

  @override
  String get serverNotSet => 'Not set';

  @override
  String get serverMissing =>
      'No server set up yet, so translation is unavailable.';

  @override
  String get serverSetUp => 'Set up';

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
  String get settingsResearch => 'Participate in learning research';

  @override
  String get settingsReminder => 'Review reminders';

  @override
  String get reminderHint => 'Once a day, only when cards are due';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderDenied =>
      'Notifications are off. Turn them on for Nonlyphony in system settings.';

  @override
  String get reminderTitle => 'Time to review';

  @override
  String get reminderBody => 'You have cards due. A few minutes is enough.';

  @override
  String get reminderTestTitle => 'Your learning test is ready';

  @override
  String get reminderTestBody => 'Open the Review tab to take it.';

  @override
  String get settingsDeleteLocalData => 'Delete local data';

  @override
  String get settingsDeleteServerData => 'Delete data on server';

  @override
  String get deleteLocalSubtitle => 'Cards, review records and offline audio';

  @override
  String get deleteLocalConfirm =>
      'All cards, review records and offline audio on this device will be deleted. This can\'t be undone. Your learning settings are kept, and data already uploaded to the server is not affected.';

  @override
  String get deleteLocalDone => 'Local data deleted';

  @override
  String get deleteLocalFailed => 'Deletion didn\'t finish. Please try again.';

  @override
  String get deleteServerConfirm =>
      'Everything linked to you on the current server (guest identity, language settings, pronunciation scores, uploaded review records, translation reports and contribution records) will be deleted immediately. This can\'t be undone, and you will leave the learning research.\n\nPublished community sentences are kept but no longer linked to you. Cards on this device are not affected.';

  @override
  String get deleteServerDone => 'Server data deleted';

  @override
  String get deleteServerFailed =>
      'Couldn\'t delete. Check your connection to the server and try again.';

  @override
  String get deleteConfirmButton => 'Delete';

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
  String get contrastButton => 'Compare';

  @override
  String get contrastTitle => 'Compare & contrast';

  @override
  String get harmonyPlay => 'Harmony play';

  @override
  String get modeSequential => 'In order';

  @override
  String get modeInterleaved => 'Interleaved';

  @override
  String get stopButton => 'Stop';

  @override
  String get speedLabel => 'Speed';

  @override
  String get saveAll => 'Save all';

  @override
  String get shadowTitle => 'Shadow';

  @override
  String get listenStandard => 'Listen to standard';

  @override
  String get recordStart => 'Start recording';

  @override
  String get recordStop => 'Stop recording';

  @override
  String recordCountdown(Object seconds) {
    return '$seconds s';
  }

  @override
  String get gradeGreat => 'Great';

  @override
  String get gradeGood => 'Good';

  @override
  String get gradeTryAgain => 'Try again';

  @override
  String get unsupportedScoring =>
      'Scoring isn\'t available for this language yet. Record and compare with the standard audio.';

  @override
  String get playMyRecording => 'Play my recording';

  @override
  String get micDenied => 'Microphone permission is needed to shadow';

  @override
  String get micOpenSettings => 'Open settings';

  @override
  String get skip => 'Skip';

  @override
  String get uploadFailed => 'Upload failed, please try again';

  @override
  String get tryAgainButton => 'Record again';

  @override
  String get startReview => 'Start review';

  @override
  String get startDelayedTest => 'Start delayed test';

  @override
  String reviewProgress(Object index, Object total) {
    return 'Question $index of $total';
  }

  @override
  String get reviewDone => 'Today\'s review complete!';

  @override
  String get qTypeSpeak => 'Say it';

  @override
  String get qTypeListen => 'Listen & pick';

  @override
  String get qTypeCloze => 'Fill in';

  @override
  String sayItPrompt(Object lang) {
    return 'Say this in $lang';
  }

  @override
  String get selfForgot => 'Forgot';

  @override
  String get selfFuzzy => 'Fuzzy';

  @override
  String get selfRemembered => 'Remembered';

  @override
  String get chooseSentence => 'Pick the sentence you heard';

  @override
  String get correct => 'Correct';

  @override
  String get wrong => 'Wrong';

  @override
  String get clozePrompt => 'Fill in the blank';

  @override
  String get submitAnswer => 'Submit';

  @override
  String get nextQuestion => 'Next';

  @override
  String get backToCards => 'Done';

  @override
  String onboardingTargetsRange(Object min, Object max) {
    return 'As a study participant: choose $min–$max target languages.';
  }

  @override
  String get contrastUnavailable => 'Explanation temporarily unavailable';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get sectionTypeWordOrder => 'Word order';

  @override
  String get sectionTypeKeyWords => 'Key words';

  @override
  String get sectionTypePoliteness => 'Formality';

  @override
  String get sectionTypeGrammar => 'Grammar';

  @override
  String get sectionTypeCulture => 'Culture';

  @override
  String get reportButton => 'Report';

  @override
  String get reportTitle => 'Report a translation issue';

  @override
  String get reportPickVariant => 'Which language has the issue?';

  @override
  String get reportCategoryWrongMeaning => 'Wrong meaning';

  @override
  String get reportCategoryUnnatural => 'Unnatural';

  @override
  String get reportCategoryWrongRomanization => 'Romanization error';

  @override
  String get reportCategoryOffensive => 'Offensive';

  @override
  String get reportCategoryOther => 'Other';

  @override
  String get reportNoteHint => 'Additional note (optional)';

  @override
  String get reportSubmit => 'Submit report';

  @override
  String get reportSent => 'Reported, thank you';

  @override
  String get reportFailed => 'Report failed, try again later';

  @override
  String get darkModeSystem => 'Follow system';

  @override
  String get darkModeLight => 'Light';

  @override
  String get darkModeDark => 'Dark';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String interferenceHint(Object langs, Object branch) {
    return '$langs belong to the same $branch branch and may interfere with each other early on.';
  }

  @override
  String get cognitiveLoadHint =>
      'More than 3 languages is a heavier cognitive load — add more once you feel comfortable.';

  @override
  String get settingsTargetsEdit => 'Edit';

  @override
  String get settingsTargetsEditorTitle => 'Adjust target languages';

  @override
  String get saveButton => 'Save';

  @override
  String get registerLabel => 'Register';

  @override
  String get registerFormal => 'Formal';

  @override
  String get registerCasual => 'Casual';

  @override
  String get voiceHoldToTalk => 'Hold the mic to speak';

  @override
  String voiceRecording(Object seconds) {
    return 'Recording ${seconds}s (release to stop, max 15s)';
  }

  @override
  String get asrProcessing => 'Transcribing…';

  @override
  String get asrFailed => 'Speech recognition failed, try again';

  @override
  String get micPermissionNeeded =>
      'Microphone permission is needed for voice input';

  @override
  String detectedInputLabel(Object lang) {
    return 'Detected input language: $lang';
  }

  @override
  String get cardsTabMine => 'My cards';

  @override
  String get cardsTabPhrasebook => 'Phrasebook';

  @override
  String get phrasebookTopicAll => 'All';

  @override
  String get phrasebookTopicTravel => 'Travel';

  @override
  String get phrasebookTopicWork => 'Work';

  @override
  String get phrasebookTopicDaily => 'Daily';

  @override
  String get phrasebookCollect => 'Collect';

  @override
  String get phrasebookNoVariants =>
      'No reviewed translations yet — they will be machine-translated when collected.';

  @override
  String get phrasebookEmpty => 'No sentences in this topic yet.';

  @override
  String get communityContribute => 'Contribute a sentence';

  @override
  String get communityContributeTitle => 'Contribute to the community library';

  @override
  String get communityContributeHint =>
      'Write a sentence in your native language. After review it joins everyone\'s library and is machine-translated into all target languages.';

  @override
  String get communityTopicLabel => 'Topic (optional)';

  @override
  String get communityTopicNone => 'No topic';

  @override
  String get communityCc0 =>
      'I agree to release this contribution under CC0 1.0 (public domain: no rights reserved; anyone may use and modify it freely).';

  @override
  String get communitySubmit => 'Submit';

  @override
  String get communitySubmitted => 'Submitted — it will appear after review.';

  @override
  String get communityDuplicate =>
      'Already in the library, or already contributed.';

  @override
  String get communityRateLimited => 'Daily contribution limit reached.';

  @override
  String get communityFailed => 'Submission failed. Please try again later.';

  @override
  String get communityBadge => 'Community';

  @override
  String get phrasebookLoading => 'Loading…';

  @override
  String get phrasebookLoadFailed => 'Failed to load the phrasebook';

  @override
  String get collectFailed => 'Failed to collect, try again';

  @override
  String get reviewedBadge => 'Reviewed';

  @override
  String get settingsServer => 'Server';

  @override
  String get serverSwitch => 'Switch server';

  @override
  String get serverCurrent => 'Current';

  @override
  String get serverUrlHint =>
      'Self-hosted server URL (e.g. https://example.com/v1)';

  @override
  String get serverValidate => 'Validate & switch';

  @override
  String get serverValidateFailed =>
      'Cannot connect or validate — keeping the current server.';

  @override
  String serverSwitched(Object name) {
    return 'Switched to $name';
  }

  @override
  String get serverUnsupported => 'Not supported by this server';

  @override
  String get alignmentTitle => 'Word alignment (tap to compare)';

  @override
  String get tutorButton => 'Ask tutor';

  @override
  String get tutorTitle => 'AI tutor';

  @override
  String get tutorHint => 'Ask a language question about this sentence';

  @override
  String get tutorSend => 'Send';

  @override
  String get tutorFailed => 'The answer is unavailable right now, try again';

  @override
  String get settingsStats => 'Learning stats';

  @override
  String get statsLearned => 'Sentences learned';

  @override
  String get statsRecall30d => '30-day recall accuracy';

  @override
  String get statsPronunciationDist => 'Pronunciation grade distribution';

  @override
  String get statsConfusionErrors => 'Confusion errors';

  @override
  String get statsLocalOnly => 'Stats are computed from on-device data only.';

  @override
  String get statsNoData =>
      'No learning records yet — translate and save some sentences!';

  @override
  String influenceHint(Object lang) {
    return 'May be influenced by $lang';
  }

  @override
  String get wrongPhonemeLabel => 'Mispronounced phonemes';

  @override
  String get pitchCurveTitle => 'Pitch curves';

  @override
  String get pitchLegendUser => 'My pitch';

  @override
  String get pitchLegendStandard => 'Standard audio';
}
