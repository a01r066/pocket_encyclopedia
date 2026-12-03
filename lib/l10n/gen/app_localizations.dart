import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pocket Encyclopedia'**
  String get appTitle;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @tabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tabSaved;

  /// No description provided for @tabQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get tabQuizzes;

  /// No description provided for @exploreHeading.
  ///
  /// In en, this message translates to:
  /// **'What would you like to explore?'**
  String get exploreHeading;

  /// No description provided for @exploreSubheading.
  ///
  /// In en, this message translates to:
  /// **'Pick a subject to start a trail.'**
  String get exploreSubheading;

  /// No description provided for @categoryArticlesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No topics here yet — new ones are on the way.'**
  String get categoryArticlesEmpty;

  /// No description provided for @articleReadingTime.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 min read} other{{minutes} min read}}'**
  String articleReadingTime(int minutes);

  /// No description provided for @articleReviewedOn.
  ///
  /// In en, this message translates to:
  /// **'Reviewed {date}'**
  String articleReviewedOn(DateTime date);

  /// No description provided for @articleNotReviewed.
  ///
  /// In en, this message translates to:
  /// **'Not yet editorially reviewed'**
  String get articleNotReviewed;

  /// No description provided for @articleKeyFacts.
  ///
  /// In en, this message translates to:
  /// **'Key facts'**
  String get articleKeyFacts;

  /// No description provided for @articleKeepExploring.
  ///
  /// In en, this message translates to:
  /// **'Keep exploring'**
  String get articleKeepExploring;

  /// No description provided for @articleSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get articleSources;

  /// No description provided for @articleExploreImage.
  ///
  /// In en, this message translates to:
  /// **'Tap a label to learn more'**
  String get articleExploreImage;

  /// No description provided for @imageCredit.
  ///
  /// In en, this message translates to:
  /// **'Image: {credit}'**
  String imageCredit(String credit);

  /// No description provided for @illustrationComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Illustration coming soon'**
  String get illustrationComingSoon;

  /// No description provided for @labelHotspot.
  ///
  /// In en, this message translates to:
  /// **'Label: {label}'**
  String labelHotspot(String label);

  /// No description provided for @bookmarkSave.
  ///
  /// In en, this message translates to:
  /// **'Save topic'**
  String get bookmarkSave;

  /// No description provided for @bookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get bookmarkRemove;

  /// No description provided for @bookmarkSignInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save topics.'**
  String get bookmarkSignInPrompt;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @savedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. Tap the bookmark on any topic to keep it here.'**
  String get savedEmpty;

  /// No description provided for @savedSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your favourite topics'**
  String get savedSignedOutTitle;

  /// No description provided for @savedSignedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a parent or adult account to save topics and find them on any device.'**
  String get savedSignedOutBody;

  /// No description provided for @savedRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get savedRemoved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search topics or ask a question'**
  String get searchHint;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClearRecent;

  /// No description provided for @searchTryAsking.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get searchTryAsking;

  /// No description provided for @searchSuggestion1.
  ///
  /// In en, this message translates to:
  /// **'Why do volcanoes erupt?'**
  String get searchSuggestion1;

  /// No description provided for @searchSuggestion2.
  ///
  /// In en, this message translates to:
  /// **'How does the heart pump blood?'**
  String get searchSuggestion2;

  /// No description provided for @searchSuggestion3.
  ///
  /// In en, this message translates to:
  /// **'Why do magnets stick to the fridge?'**
  String get searchSuggestion3;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No topics found for “{query}”'**
  String searchNoResults(String query);

  /// No description provided for @searchNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try fewer words, or a topic name like “volcano”.'**
  String get searchNoResultsHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @quizzesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzesTitle;

  /// No description provided for @quizzesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet — check back soon.'**
  String get quizzesEmpty;

  /// No description provided for @quizQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String quizQuestionCount(int count);

  /// No description provided for @quizProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String quizProgress(int current, int total);

  /// No description provided for @quizCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get quizCorrect;

  /// No description provided for @quizIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite.'**
  String get quizIncorrect;

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get quizNext;

  /// No description provided for @quizFinish.
  ///
  /// In en, this message translates to:
  /// **'See my score'**
  String get quizFinish;

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'You got {score} out of {total}'**
  String quizScore(int score, int total);

  /// No description provided for @quizPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect score!'**
  String get quizPerfect;

  /// No description provided for @quizKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Nice work — every quiz makes the next one easier.'**
  String get quizKeepGoing;

  /// No description provided for @quizTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get quizTryAgain;

  /// No description provided for @quizBackToList.
  ///
  /// In en, this message translates to:
  /// **'More quizzes'**
  String get quizBackToList;

  /// No description provided for @quizReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read about this'**
  String get quizReadMore;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginCreateTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For parents and adults. Children can explore everything without an account.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @signUpSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpSubmit;

  /// No description provided for @loginSwitchToSignUp.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get loginSwitchToSignUp;

  /// No description provided for @loginSwitchToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get loginSwitchToSignIn;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If that address has an account, a reset link is on its way.'**
  String get resetEmailSent;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountTooltip.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTooltip;

  /// No description provided for @accountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String accountSignedInAs(String email);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @articleContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get articleContents;

  /// No description provided for @readAloudStart.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get readAloudStart;

  /// No description provided for @readAloudStop.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get readAloudStop;

  /// No description provided for @readingLevelJunior.
  ///
  /// In en, this message translates to:
  /// **'Younger'**
  String get readingLevelJunior;

  /// No description provided for @readingLevelStandard.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get readingLevelStandard;

  /// No description provided for @previewReadArticle.
  ///
  /// In en, this message translates to:
  /// **'Read article'**
  String get previewReadArticle;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @todayCuriosity.
  ///
  /// In en, this message translates to:
  /// **'Curiosity of the day'**
  String get todayCuriosity;

  /// No description provided for @todayDidYouKnow.
  ///
  /// In en, this message translates to:
  /// **'Did you know?'**
  String get todayDidYouKnow;

  /// No description provided for @todayQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question of the day'**
  String get todayQuestion;

  /// No description provided for @todayPlayQuiz.
  ///
  /// In en, this message translates to:
  /// **'Play the full quiz'**
  String get todayPlayQuiz;

  /// No description provided for @todayContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get todayContinue;

  /// No description provided for @todayAllDone.
  ///
  /// In en, this message translates to:
  /// **'That\'s all for today — new picks tomorrow.'**
  String get todayAllDone;

  /// No description provided for @todayCardOptions.
  ///
  /// In en, this message translates to:
  /// **'Card options'**
  String get todayCardOptions;

  /// No description provided for @todayHideForToday.
  ///
  /// In en, this message translates to:
  /// **'Hide for today'**
  String get todayHideForToday;

  /// No description provided for @todayDontShow.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this card'**
  String get todayDontShow;

  /// No description provided for @todayHiddenSnack.
  ///
  /// In en, this message translates to:
  /// **'Hidden until tomorrow'**
  String get todayHiddenSnack;

  /// No description provided for @todayDisabledSnack.
  ///
  /// In en, this message translates to:
  /// **'Card turned off. Turn it back on in Customise.'**
  String get todayDisabledSnack;

  /// No description provided for @todayCustomise.
  ///
  /// In en, this message translates to:
  /// **'Customise'**
  String get todayCustomise;

  /// No description provided for @todayCustomiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Cards on Today'**
  String get todayCustomiseTitle;

  /// No description provided for @todayShowPicks.
  ///
  /// In en, this message translates to:
  /// **'Show Today\'s picks'**
  String get todayShowPicks;

  /// No description provided for @browseSubjects.
  ///
  /// In en, this message translates to:
  /// **'Browse subjects'**
  String get browseSubjects;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'You seem to be offline. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errorPermission;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that topic.'**
  String get errorNotFound;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorAuthInvalid.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match.'**
  String get errorAuthInvalid;

  /// No description provided for @errorAuthEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get errorAuthEmailInUse;

  /// No description provided for @errorAuthWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get errorAuthWeakPassword;

  /// No description provided for @errorAuthInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address doesn\'t look right.'**
  String get errorAuthInvalidEmail;

  /// No description provided for @errorAuthTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errorAuthTooMany;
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
