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

  @override
  String get tabDiscover => 'Discover';

  @override
  String get tabProfile => 'Profile';

  @override
  String get seeAll => 'See all';

  @override
  String discoverGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get discoverSubheading =>
      'Here is something new to wonder about today.';

  @override
  String get exploreFeatured => 'Featured';

  @override
  String get exploreTrending => 'Trending this week';

  @override
  String get exploreRecentlyUpdated => 'Recently updated';

  @override
  String get exploreEditorsPicks => 'Editors\' picks';

  @override
  String get exploreMoreWays => 'More ways to explore';

  @override
  String get exploreQuizzesSubtitle =>
      'Test what you know, with an explanation for every answer.';

  @override
  String get exploreSectionEmpty => 'Nothing here yet. Check back soon.';

  @override
  String get profileFamilyGroup => 'Family';

  @override
  String get profileReportSubtitle => 'See what everyone read this week';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profileAboutGroup => 'About and policies';

  @override
  String get profileAboutSubtitle => 'Sources, credits and licences';

  @override
  String profileVersion(String version) {
    return 'Version $version';
  }

  @override
  String get profileSignedOutTitle => 'Keep reading in step';

  @override
  String get profileSignedOutBody =>
      'A grown-up can sign in to save articles, keep reading history and Premium on every device.';

  @override
  String get profileFamilyAccount => 'Family account';

  @override
  String get profileManageAccount => 'Manage';

  @override
  String profileReadingNow(String name) {
    return '$name is reading';
  }

  @override
  String get profileSwitchReader => 'Tap to switch reader';

  @override
  String get profilePremiumOn => 'Premium is on';

  @override
  String get profilePremiumOff =>
      'Extra readers, every field guide and learning path';

  @override
  String get profilePremiumWeb =>
      'Get the family plan with PayPal, or sign in to an account that has it';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsReading => 'Reading';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get legalEditorialPolicy => 'How we write articles';

  @override
  String get legalSourcesPolicy => 'Where our facts come from';

  @override
  String get legalCopyright => 'Copyright and credits';

  @override
  String get legalPrivacy => 'Privacy';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalReadFull => 'Read the full version';

  @override
  String get languageDevice => 'Device language';

  @override
  String get languageDeviceHint => 'Follows your phone or browser';

  @override
  String get languageHint => 'The language of the app and its articles.';

  @override
  String get languageArticlesNote =>
      'When an article is not written in this language yet, the app says so and offers the version that exists.';

  @override
  String settingsReadingHint(String name) {
    return 'Reading settings for $name. Each reader has their own level.';
  }

  @override
  String get settingsNotificationsHint =>
      'One gentle reminder a day, only if you turn it on.';

  @override
  String get privacyOnDeviceTitle => 'On this device';

  @override
  String get privacyOnDeviceBody =>
      'Readers, reading levels, streaks, the family report and recent searches stay on this device.';

  @override
  String get privacyAccountTitle => 'With a family account';

  @override
  String get privacyAccountBody =>
      'Saved articles, reading history and Premium are kept with the account so they follow you to other devices.';

  @override
  String get privacyNeverTitle => 'Never';

  @override
  String get privacyNeverBody =>
      'No ads, no ad trackers, no third-party analytics, and no selling of personal information.';

  @override
  String get privacyClearSearches => 'Clear recent searches';

  @override
  String get privacySearchesCleared => 'Recent searches cleared';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Removes the account and everything saved with it';

  @override
  String get deleteAccountConfirmTitle => 'Delete this account?';

  @override
  String get deleteAccountConfirmBody =>
      'Saved articles, reading history and the account itself will be deleted. This cannot be undone. Subscriptions are not cancelled: cancel them in the App Store, Google Play or PayPal first.';

  @override
  String get deleteAccountConfirm => 'Delete';

  @override
  String get deleteAccountDone => 'Your account has been deleted';

  @override
  String historyContinueAt(int percent) {
    return 'Continue reading · $percent%';
  }

  @override
  String collectionArticleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get collectionsTitle => 'Collections';

  @override
  String get collectionsSubtitle =>
      'Reading lists on a theme, put together by our editors';

  @override
  String get collectionNotFound => 'This collection is no longer available.';

  @override
  String get collectionKicker => 'Collection';

  @override
  String collectionProgress(int done, int total) {
    return '$done of $total read';
  }

  @override
  String get collectionContinue => 'Continue';

  @override
  String get collectionStart => 'Start reading';

  @override
  String get collectionSave => 'Save collection';

  @override
  String get collectionUnsave => 'Remove from saved';

  @override
  String get collectionSignInToSave =>
      'A grown-up can sign in to save collections.';

  @override
  String get collectionsBrowse => 'Browse collections';

  @override
  String get historyFinished => 'Finished';

  @override
  String historyProgress(int percent) {
    return '$percent% read';
  }

  @override
  String get savedArticlesTab => 'Articles';

  @override
  String get historyTitle => 'History';

  @override
  String get savedCollectionsEmpty => 'Collections you save show up here.';

  @override
  String get historyEmpty =>
      'Articles you read show up here, so you can pick up where you left off.';

  @override
  String get historySynced =>
      'Kept in step on every device signed in to this account.';

  @override
  String get historyThisDevice =>
      'Kept on this device. Sign in to keep it on every device.';

  @override
  String get historyClear => 'Clear';

  @override
  String get historyClearTitle => 'Clear reading history?';

  @override
  String get historyClearBody =>
      'This removes the list and where each article was left off, on this device and in the account.';

  @override
  String get searchTitleSuggestions => 'Titles';

  @override
  String get searchResultsHeading => 'Results';

  @override
  String get searchAllSubjects => 'All subjects';

  @override
  String citationLabel(int number) {
    return 'Source $number';
  }

  @override
  String get typeArticle => 'Article';

  @override
  String get typePerson => 'Person';

  @override
  String get typePlace => 'Place';

  @override
  String get typeEvent => 'Event';

  @override
  String get typeConcept => 'Idea';

  @override
  String get typeOrganization => 'Group';

  @override
  String get typeSpecies => 'Living thing';

  @override
  String get searchAllTypes => 'All kinds';

  @override
  String get feedbackReport => 'Report a problem';

  @override
  String get feedbackThanks => 'Thank you. Our editors will take a look.';

  @override
  String get feedbackMistake => 'Something is wrong';

  @override
  String get feedbackUnclear => 'Hard to understand';

  @override
  String get feedbackPicture => 'Problem with a picture';

  @override
  String get feedbackOther => 'Something else';

  @override
  String get feedbackNote => 'What should we look at? (optional)';

  @override
  String get feedbackNoteHint =>
      'Please don\'t include names, email addresses or other personal details.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get articleNotInVietnamese =>
      'This article isn\'t written in Tiếng Việt yet, so you\'re reading the English version.';

  @override
  String get articleNotInLanguage =>
      'This article isn\'t written in your language yet, so you\'re reading the English version.';

  @override
  String get privacyCountsTitle => 'Anonymous counts';

  @override
  String get privacyCountsBody =>
      'To see which articles are read and which searches find nothing, the app sends totals without any account, device or reader details: which articles were opened, how many searches were made, single words that found nothing (kept for 30 days), and whether the app ran on iPhone, Android or the web and in which language. Reports you send with “Report a problem” carry no account details either.';

  @override
  String get webPayIntro =>
      'Premium belongs to your family account, so it also works in the app on any phone or tablet where you sign in.';

  @override
  String get webPayAnnual => 'Family, yearly';

  @override
  String get webPayMonthly => 'Family, monthly';

  @override
  String webPayPerYear(String price) {
    return '$price/year';
  }

  @override
  String webPayPerMonth(String price) {
    return '$price/month';
  }

  @override
  String webPayTrialThen(int days, String price) {
    return '$days days free, then $price/year';
  }

  @override
  String webPaySave(int percent) {
    return 'Save $percent%';
  }

  @override
  String webPayTrialBadge(int days) {
    return '$days days free';
  }

  @override
  String get webPayAdult =>
      'I\'m a parent or guardian, 18 or older, and I will pay for this subscription';

  @override
  String get webPaySignInBody =>
      'Sign in or create a family account first. Premium is attached to that account.';

  @override
  String get webPaySignIn => 'Sign in or create account';

  @override
  String webPaySignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get webPayBody =>
      'You\'ll confirm the subscription in PayPal, with your PayPal balance, bank account or card.';

  @override
  String get webPayRenew =>
      'Renews automatically until you cancel. Cancel any time in PayPal before the next payment. Premium is for one family account and up to 5 readers.';

  @override
  String get webPayChecking => 'Confirming with PayPal…';

  @override
  String get webPayNotReady => 'Payments are not set up on this site yet.';

  @override
  String webPayNotReadyDev(String list) {
    return 'Missing PayPal settings: $list. See docs/web-onboarding.md.';
  }

  @override
  String get webPayLoadFailed =>
      'PayPal couldn\'t load. Check your connection and try again.';

  @override
  String get webPayDoneTitle => 'Premium is on!';

  @override
  String webPayDoneBody(String email) {
    return 'On your child\'s phone or tablet, open Pocket Encyclopedia, tap the account button and sign in with $email.';
  }

  @override
  String webPayDoneTrial(int days) {
    return 'Your free trial ends in $days days. PayPal will email you before the first payment.';
  }

  @override
  String get webPayErrPayment =>
      'The payment didn\'t go through. You haven\'t been charged.';

  @override
  String get webPayErrVerify =>
      'PayPal approved it, but we couldn\'t confirm yet. Premium will turn on by itself within a few minutes; you won\'t be charged twice.';

  @override
  String get webPayErrOtherAccount =>
      'That subscription belongs to another account.';

  @override
  String get webPayManage =>
      'Manage or cancel any time in your PayPal account under Automatic payments.';

  @override
  String get webSiteDescription =>
      'Illustrated, carefully reviewed articles for curious kids and the grown-ups who read with them. In English and Vietnamese.';

  @override
  String categoryPartOf(String subject) {
    return 'Part of $subject';
  }

  @override
  String searchShowMore(int count) {
    return 'Show more ($count more)';
  }

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get timelineSubtitle => 'Events and lives in order';

  @override
  String get timelineEmpty =>
      'Nothing on the timeline yet. Articles appear here once an editor adds a date.';

  @override
  String get timelineBce => 'BCE';

  @override
  String timelineBefore(String year) {
    return 'Before $year';
  }

  @override
  String timelineSince(String year) {
    return '$year to today';
  }

  @override
  String get mapTitle => 'Map';

  @override
  String get mapSubtitle => 'Places around the world';

  @override
  String get mapEmpty =>
      'No places on the map yet. Articles appear here once an editor adds where they are.';

  @override
  String get mapShowList => 'Show as a list';

  @override
  String get mapShowMap => 'Show the map';

  @override
  String mapSemantics(int count) {
    return 'World map with $count places. Use the list for each place.';
  }

  @override
  String mapHere(int count) {
    return '$count articles here';
  }

  @override
  String get mapRead => 'Read';

  @override
  String get mapZoomHint => 'Pinch or scroll to zoom. Tap a dot.';

  @override
  String get mapCredit => 'Map outline: Natural Earth (public domain)';

  @override
  String get articleSeeOnTimeline => 'On the timeline';

  @override
  String get articleSeeOnMap => 'On the map';

  @override
  String articleWhen(String value) {
    return 'When: $value';
  }

  @override
  String articleWhere(String value) {
    return 'Where: $value';
  }

  @override
  String get offlineSave => 'Read offline';

  @override
  String get offlineSaved => 'On this device';

  @override
  String get offlineSaving => 'Saving…';

  @override
  String get offlineRemove => 'Remove from this device';

  @override
  String offlineFull(int count) {
    return 'You can keep up to $count articles on this device. Remove one first.';
  }

  @override
  String get offlineFailed =>
      'Couldn\'t save it. Check your connection and try again.';

  @override
  String get offlineTitle => 'On this device';

  @override
  String get offlineHint =>
      'Read these without a connection. No account needed.';

  @override
  String becauseYouRead(String title) {
    return 'Because you read $title';
  }

  @override
  String get connectionsTitle => 'How it connects';

  @override
  String get connectionsExplore => 'Explore connections';

  @override
  String connectionsMapLabel(String title, int count) {
    return 'Connections of $title: $count articles. The list below names each one.';
  }

  @override
  String get connPartOf => 'Part of';

  @override
  String get connIncludes => 'Includes';

  @override
  String get connCauses => 'Led to';

  @override
  String get connCausedBy => 'Caused by';

  @override
  String get connInfluenced => 'Influenced';

  @override
  String get connInfluencedBy => 'Influenced by';

  @override
  String get connCreatedBy => 'Made by';

  @override
  String get connCreated => 'Made';

  @override
  String get connLocatedIn => 'Found in';

  @override
  String get connLocationOf => 'Home to';

  @override
  String get connRelatedTo => 'Linked to';

  @override
  String get connectionsEmpty =>
      'No links for this topic yet. Open the article to read it on its own.';

  @override
  String get connectionsOpenArticle => 'Open the article';
}
