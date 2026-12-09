// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pocket Encyclopedia';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabSaved => 'Saved';

  @override
  String get tabQuizzes => 'Quizzes';

  @override
  String get exploreHeading => 'What would you like to explore?';

  @override
  String get exploreSubheading => 'Pick a subject to start a trail.';

  @override
  String get categoryArticlesEmpty =>
      'No topics here yet — new ones are on the way.';

  @override
  String articleReadingTime(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min read',
      one: '1 min read',
    );
    return '$_temp0';
  }

  @override
  String articleReviewedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Reviewed $dateString';
  }

  @override
  String get articleNotReviewed => 'Not yet editorially reviewed';

  @override
  String get articleKeyFacts => 'Key facts';

  @override
  String get articleKeepExploring => 'Keep exploring';

  @override
  String get articleSources => 'Sources';

  @override
  String get articleExploreImage => 'Tap a label to learn more';

  @override
  String imageCredit(String credit) {
    return 'Image: $credit';
  }

  @override
  String get illustrationComingSoon => 'Illustration coming soon';

  @override
  String labelHotspot(String label) {
    return 'Label: $label';
  }

  @override
  String get bookmarkSave => 'Save topic';

  @override
  String get bookmarkRemove => 'Remove from saved';

  @override
  String get bookmarkSignInPrompt => 'Sign in to save topics.';

  @override
  String get signIn => 'Sign in';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedEmpty =>
      'Nothing saved yet. Tap the bookmark on any topic to keep it here.';

  @override
  String get savedSignedOutTitle => 'Keep your favourite topics';

  @override
  String get savedSignedOutBody =>
      'Sign in with a parent or adult account to save topics and find them on any device.';

  @override
  String get savedRemoved => 'Removed from saved';

  @override
  String get undo => 'Undo';

  @override
  String get searchHint => 'Search topics or ask a question';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchClearRecent => 'Clear';

  @override
  String get searchTryAsking => 'Try asking';

  @override
  String get searchSuggestion1 => 'Why do volcanoes erupt?';

  @override
  String get searchSuggestion2 => 'How does the heart pump blood?';

  @override
  String get searchSuggestion3 => 'Why do magnets stick to the fridge?';

  @override
  String searchNoResults(String query) {
    return 'No topics found for “$query”';
  }

  @override
  String get searchNoResultsHint =>
      'Try fewer words, or a topic name like “volcano”.';

  @override
  String get searchClear => 'Clear search';

  @override
  String get quizzesTitle => 'Quizzes';

  @override
  String get quizzesEmpty => 'No quizzes yet — check back soon.';

  @override
  String quizQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String quizProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get quizCorrect => 'Correct!';

  @override
  String get quizIncorrect => 'Not quite.';

  @override
  String get quizNext => 'Next question';

  @override
  String get quizFinish => 'See my score';

  @override
  String quizScore(int score, int total) {
    return 'You got $score out of $total';
  }

  @override
  String get quizPerfect => 'Perfect score!';

  @override
  String get quizKeepGoing =>
      'Nice work — every quiz makes the next one easier.';

  @override
  String get quizTryAgain => 'Try again';

  @override
  String get quizBackToList => 'More quizzes';

  @override
  String get quizReadMore => 'Read about this';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginCreateTitle => 'Create account';

  @override
  String get loginSubtitle =>
      'For parents and adults. Children can explore everything without an account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get signUpSubmit => 'Create account';

  @override
  String get loginSwitchToSignUp => 'New here? Create an account';

  @override
  String get loginSwitchToSignIn => 'Already have an account? Sign in';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetEmailSent =>
      'If that address has an account, a reset link is on its way.';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get passwordTooShort => 'Use at least 8 characters';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountTooltip => 'Account';

  @override
  String accountSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get articleContents => 'Contents';

  @override
  String get readAloudStart => 'Read aloud';

  @override
  String get readAloudStop => 'Stop reading';

  @override
  String get readingLevelJunior => 'Younger';

  @override
  String get readingLevelStandard => 'Older';

  @override
  String get previewReadArticle => 'Read article';

  @override
  String get todayTitle => 'Today';

  @override
  String get todayCuriosity => 'Curiosity of the day';

  @override
  String get todayDidYouKnow => 'Did you know?';

  @override
  String get todayQuestion => 'Question of the day';

  @override
  String get todayPlayQuiz => 'Play the full quiz';

  @override
  String get todayContinue => 'Continue reading';

  @override
  String get todayAllDone => 'That\'s all for today — new picks tomorrow.';

  @override
  String get todayCardOptions => 'Card options';

  @override
  String get todayHideForToday => 'Hide for today';

  @override
  String get todayDontShow => 'Don\'t show this card';

  @override
  String get todayHiddenSnack => 'Hidden until tomorrow';

  @override
  String get todayDisabledSnack =>
      'Card turned off. Turn it back on in Customise.';

  @override
  String get todayCustomise => 'Customise';

  @override
  String get todayCustomiseTitle => 'Cards on Today';

  @override
  String get todayShowPicks => 'Show Today\'s picks';

  @override
  String get browseSubjects => 'Browse subjects';

  @override
  String get retry => 'Try again';

  @override
  String get errorNetwork =>
      'You seem to be offline. Check your connection and try again.';

  @override
  String get errorPermission => 'You don\'t have access to this.';

  @override
  String get errorNotFound => 'We couldn\'t find that topic.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorAuthInvalid => 'That email and password don\'t match.';

  @override
  String get errorAuthEmailInUse =>
      'An account with this email already exists.';

  @override
  String get errorAuthWeakPassword => 'Choose a stronger password.';

  @override
  String get errorAuthInvalidEmail => 'That email address doesn\'t look right.';

  @override
  String get errorAuthTooMany =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutTagline => 'Quick, illustrated answers to big questions.';

  @override
  String get aboutContentCredits => 'Content credits';

  @override
  String get aboutNoSources =>
      'Articles and pictures are written and made by the Pocket Encyclopedia team.';

  @override
  String get aboutSoftware => 'Software';

  @override
  String get aboutLicences => 'Open-source licences';

  @override
  String articleCreditSemantics(String credit) {
    return 'Credit: $credit. Opens About.';
  }

  @override
  String get appearanceTitle => 'Reading appearance';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get themeDark => 'Dark';

  @override
  String get appearanceTextSize => 'Text size';

  @override
  String get textSizeSmaller => 'Smaller';

  @override
  String get textSizeDefault => 'Default';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeLarger => 'Larger';

  @override
  String get textSizeLargest => 'Largest';

  @override
  String get appearanceSample =>
      'Volcanoes form where melted rock rises up through cracks in the Earth\'s crust.';

  @override
  String get appearanceDimImages => 'Dim pictures in dark theme';

  @override
  String get readAlongListenFromHere => 'Listen from here';

  @override
  String get pictureViewerOpen => 'View picture full screen';

  @override
  String get pictureViewerClose => 'Close picture';

  @override
  String get pictureViewerShowLabels => 'Show labels';

  @override
  String get pictureViewerHideLabels => 'Hide labels';

  @override
  String get surpriseMe => 'Surprise me';

  @override
  String get surpriseMeEmpty =>
      'There\'s nothing to show yet. Check back soon!';

  @override
  String get loadingArticle => 'Loading article';

  @override
  String readingProgress(int percent) {
    return '$percent% read';
  }

  @override
  String get readingLevelLabel => 'Reading level';

  @override
  String get parentalGateTitle => 'Ask a grown-up';

  @override
  String get parentalGateBody =>
      'This part is for parents. To continue, type the answer.';

  @override
  String parentalGateQuestion(int a, int b) {
    return 'What is $a times $b?';
  }

  @override
  String get parentalGateAnswer => 'Answer';

  @override
  String get parentalGateWrong => 'Not quite. Here\'s a new one.';

  @override
  String get parentalGateContinue => 'Continue';

  @override
  String get profileDefaultName => 'Reader';

  @override
  String profileSwitchTooltip(String name) {
    return 'Reading as $name. Switch reader';
  }

  @override
  String get profileWhoIsReading => 'Who\'s reading?';

  @override
  String get profileManage => 'Manage readers';

  @override
  String get profileManageHint => 'Add, rename or remove readers';

  @override
  String get profilesTitle => 'Readers';

  @override
  String profilesIntro(int max) {
    return 'Each reader gets their own name, picture and reading level. Up to $max readers on this device with Premium.';
  }

  @override
  String get profileAdd => 'Add a reader';

  @override
  String get profileEdit => 'Edit reader';

  @override
  String get profileRemove => 'Remove';

  @override
  String profileRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get profileRemoveBody =>
      'Their name, picture and reading level are removed from this device. Saved articles stay.';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNameHint => 'First name or nickname';

  @override
  String get profilePicture => 'Picture';

  @override
  String profilePictureOption(int number) {
    return 'Picture $number';
  }

  @override
  String get profileSave => 'Save';

  @override
  String get premiumTitle => 'Pocket Premium';

  @override
  String get premiumBadge => 'Premium';

  @override
  String get premiumHeadline => 'More to explore for the whole family';

  @override
  String get premiumReasonProfiles => 'Add more readers with Premium';

  @override
  String get premiumReasonGuides => 'Download every field guide with Premium';

  @override
  String get premiumSubtitle => 'Everything in the free app, plus:';

  @override
  String get premiumBenefitProfiles => 'Up to 5 readers';

  @override
  String get premiumBenefitProfilesBody =>
      'Each child gets their own name, picture and reading level.';

  @override
  String get premiumBenefitOffline => 'All offline field guides';

  @override
  String get premiumBenefitOfflineBody =>
      'Download themed guides for trips, classrooms and days outdoors.';

  @override
  String get premiumBenefitSupport => 'No ads, ever';

  @override
  String get premiumBenefitSupportBody =>
      'Your subscription pays for new articles and pictures.';

  @override
  String get premiumPlanFamilyAnnual => 'Family, yearly';

  @override
  String get premiumPlanMonthly => 'Family, monthly';

  @override
  String get premiumYear => 'per year';

  @override
  String get premiumMonth => 'per month';

  @override
  String premiumSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String premiumTrialDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days free',
      one: '1 day free',
    );
    return '$_temp0';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price/month';
  }

  @override
  String premiumPerYear(String price) {
    return '$price/year';
  }

  @override
  String premiumTrialThen(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days free, then $price',
      one: '1 day free, then $price',
    );
    return '$_temp0';
  }

  @override
  String premiumStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Start $days-day free trial',
      one: 'Start 1-day free trial',
    );
    return '$_temp0';
  }

  @override
  String get premiumSubscribe => 'Subscribe';

  @override
  String get premiumAutoRenewTerms =>
      'Renews automatically until you cancel. Cancel at least 24 hours before the period ends in your App Store or Google Play settings. Payment is taken from your store account.';

  @override
  String get premiumRestore => 'Restore purchases';

  @override
  String get premiumTerms => 'Terms of use';

  @override
  String get premiumPrivacy => 'Privacy policy';

  @override
  String get premiumStoreUnavailable =>
      'The store isn\'t available right now. Check your connection and try again.';

  @override
  String get premiumOn => 'Premium is on';

  @override
  String get premiumOnShort => 'On';

  @override
  String get premiumTileUpsell => 'Up to 5 readers and offline field guides';

  @override
  String get premiumOnTrial => 'Free trial';

  @override
  String get premiumFamilyShared => 'Shared with you through Family Sharing';

  @override
  String premiumRenewsOn(String date) {
    return 'Renews $date';
  }

  @override
  String premiumEndsOn(String date) {
    return 'Ends $date';
  }

  @override
  String get premiumOnAccount => 'Included with your family account';

  @override
  String get premiumManagedElsewhere =>
      'This plan is managed where it was set up, not in the app store.';

  @override
  String get premiumManage => 'Manage subscription';

  @override
  String get premiumNoticePurchased => 'Welcome to Premium!';

  @override
  String get premiumNoticeRestored => 'Premium restored.';

  @override
  String get premiumNoticeNothingToRestore =>
      'No active subscription found for this store account.';

  @override
  String get premiumNoticePending =>
      'Waiting for approval. Premium turns on once it\'s approved.';

  @override
  String get premiumNoticeFailed =>
      'The purchase didn\'t go through. You haven\'t been charged.';

  @override
  String get premiumNoticeCheckFailed =>
      'Couldn\'t confirm the purchase yet. We\'ll check again when you\'re online.';

  @override
  String get guidesTitle => 'Field guides';

  @override
  String get guidesSubtitle => 'Download a guide and read it without internet.';

  @override
  String get guidesSeeAll => 'See all';

  @override
  String get guidesOffline =>
      'You\'re offline. These guides are saved on this device.';

  @override
  String guideArticleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get guideFree => 'Free';

  @override
  String get guideSaved => 'Saved';

  @override
  String get guideUpdateAvailable => 'Update available';

  @override
  String get guideDownloading => 'Downloading…';

  @override
  String get guideDownload => 'Download for offline';

  @override
  String get guideUnlock => 'Unlock with Premium';

  @override
  String get guideUpdate => 'Update';

  @override
  String get guideRemove => 'Remove download';

  @override
  String get guideSavedHint => 'Saved on this device.';

  @override
  String get guideInThisGuide => 'In this guide';

  @override
  String get guideDownloadFailed =>
      'The download didn\'t finish. Check your connection and try again.';

  @override
  String get answerLabel => 'Quick answer';

  @override
  String get answerReadMore => 'Read the article';

  @override
  String get pathsTitle => 'Learning paths';

  @override
  String get pathsSubtitle =>
      'A few articles in a row, from first steps to the big picture.';

  @override
  String pathProgress(int done, int total) {
    return '$done of $total read';
  }

  @override
  String get pathComplete => 'Finished!';

  @override
  String get pathCompleteTitle => 'You finished this path!';

  @override
  String get pathCompleteBody =>
      'Every article read. Try the quiz, or pick another path.';

  @override
  String get pathStart => 'Start the path';

  @override
  String pathContinue(String title) {
    return 'Next: $title';
  }

  @override
  String get pathUnlock => 'Unlock with Premium';

  @override
  String get pathQuiz => 'Test yourself';

  @override
  String get pathStepDone => 'Read';

  @override
  String get premiumReasonPaths => 'Follow every learning path with Premium';

  @override
  String streakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get streakDoneToday =>
      'You\'ve read something today. See you tomorrow!';

  @override
  String get streakReadToday => 'Read one article today to keep it going.';

  @override
  String get streakHowItWorks =>
      'Finish an article or a quiz on a day to count it. Missed a day? One rest day a week won\'t break your streak.';

  @override
  String get reminderTitle => 'Daily reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String reminderAt(String time) {
    return 'Every day at $time';
  }

  @override
  String get reminderChangeTime => 'Change time';

  @override
  String get reminderPickTime => 'Remind at';

  @override
  String get reminderNotAllowed =>
      'Notifications are turned off for this app. Turn them on in your phone\'s settings.';

  @override
  String get reminderNotificationTitle => 'Something new to discover';

  @override
  String get reminderNotificationBody =>
      'Today\'s curiosity is waiting in Pocket Encyclopedia.';

  @override
  String get shareTitle => 'Share a fact';

  @override
  String get shareButton => 'Share';

  @override
  String get shareDidYouKnow => 'Did you know?';

  @override
  String shareFrom(String title) {
    return 'From: $title';
  }

  @override
  String shareText(String label, String value, String title) {
    return '$label: $value. From \"$title\" in Pocket Encyclopedia.';
  }

  @override
  String get shareFailed => 'Couldn\'t share right now. Please try again.';

  @override
  String get bilingualTitle => 'Side-by-side reading';

  @override
  String get bilingualShowEnglish => 'Show English under each paragraph';

  @override
  String get bilingualShowVietnamese => 'Show Vietnamese under each paragraph';

  @override
  String get picturesTitle => 'Explore by picture';

  @override
  String get picturesSubtitle =>
      'Tap the labels in our pictures and play \"find it\".';

  @override
  String get picturesEmpty => 'No labelled pictures yet. Check back soon.';

  @override
  String picturesLabels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels',
      one: '1 label',
    );
    return '$_temp0';
  }

  @override
  String picturesLabelsAndGame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels · find it',
      one: '1 label · find it',
    );
    return '$_temp0';
  }

  @override
  String get picturesTapHint => 'Tap a label to find out more.';

  @override
  String get findItTitle => 'Find it';

  @override
  String get findItPlay => 'Play \"find it\"';

  @override
  String findItProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String findItPrompt(String label) {
    return 'Find: $label';
  }

  @override
  String get findItTap => 'Tap the spot in the picture.';

  @override
  String get findItTryAgain => 'Not there. Try again!';

  @override
  String get findItHint => 'Here\'s a clue: look inside the circle.';

  @override
  String get findItDoneTitle => 'All found!';

  @override
  String findItDoneBody(int firstTry, int total) {
    return 'You found $firstTry of $total on the first try.';
  }

  @override
  String get findItAgain => 'Play again';

  @override
  String get reportTitle => 'Family report';

  @override
  String get reportHint => 'What each reader explored this week';

  @override
  String get reportIntro =>
      'The last seven days, for each reader on this phone. It stays on this device.';

  @override
  String reportActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Read on $count days',
      one: 'Read on 1 day',
      zero: 'No reading days yet',
    );
    return '$_temp0';
  }

  @override
  String reportArticlesRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles finished',
      one: '1 article finished',
      zero: 'No articles finished',
    );
    return '$_temp0';
  }

  @override
  String reportAndMore(int count) {
    return 'and $count more';
  }

  @override
  String reportQuizzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quizzes finished',
      one: '1 quiz finished',
    );
    return '$_temp0';
  }

  @override
  String reportNothingYet(String name) {
    return '$name hasn\'t finished anything this week yet.';
  }

  @override
  String get reportTalkTitle => 'Talk about it';

  @override
  String reportTalkQuestion(String name, String fact, String title) {
    return 'Ask $name: \"$fact?\" (from $title)';
  }

  @override
  String reportTalkAnswer(String answer) {
    return 'Answer: $answer';
  }

  @override
  String get reportShowAnswer => 'Show the answer';
}
