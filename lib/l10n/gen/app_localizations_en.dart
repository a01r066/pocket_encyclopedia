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
}
