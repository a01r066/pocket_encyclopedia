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

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Quick, illustrated answers to big questions.'**
  String get aboutTagline;

  /// No description provided for @aboutContentCredits.
  ///
  /// In en, this message translates to:
  /// **'Content credits'**
  String get aboutContentCredits;

  /// No description provided for @aboutNoSources.
  ///
  /// In en, this message translates to:
  /// **'Articles and pictures are written and made by the Pocket Encyclopedia team.'**
  String get aboutNoSources;

  /// No description provided for @aboutSoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get aboutSoftware;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicences;

  /// No description provided for @articleCreditSemantics.
  ///
  /// In en, this message translates to:
  /// **'Credit: {credit}. Opens About.'**
  String articleCreditSemantics(String credit);

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearanceTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSepia;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @appearanceTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get appearanceTextSize;

  /// No description provided for @textSizeSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller'**
  String get textSizeSmaller;

  /// No description provided for @textSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get textSizeDefault;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get textSizeLarger;

  /// No description provided for @textSizeLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get textSizeLargest;

  /// No description provided for @appearanceSample.
  ///
  /// In en, this message translates to:
  /// **'Volcanoes form where melted rock rises up through cracks in the Earth\'s crust.'**
  String get appearanceSample;

  /// No description provided for @appearanceDimImages.
  ///
  /// In en, this message translates to:
  /// **'Dim pictures in dark theme'**
  String get appearanceDimImages;

  /// No description provided for @readAlongListenFromHere.
  ///
  /// In en, this message translates to:
  /// **'Listen from here'**
  String get readAlongListenFromHere;

  /// No description provided for @pictureViewerOpen.
  ///
  /// In en, this message translates to:
  /// **'View picture full screen'**
  String get pictureViewerOpen;

  /// No description provided for @pictureViewerClose.
  ///
  /// In en, this message translates to:
  /// **'Close picture'**
  String get pictureViewerClose;

  /// No description provided for @pictureViewerShowLabels.
  ///
  /// In en, this message translates to:
  /// **'Show labels'**
  String get pictureViewerShowLabels;

  /// No description provided for @pictureViewerHideLabels.
  ///
  /// In en, this message translates to:
  /// **'Hide labels'**
  String get pictureViewerHideLabels;

  /// No description provided for @surpriseMe.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get surpriseMe;

  /// No description provided for @surpriseMeEmpty.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to show yet. Check back soon!'**
  String get surpriseMeEmpty;

  /// No description provided for @loadingArticle.
  ///
  /// In en, this message translates to:
  /// **'Loading article'**
  String get loadingArticle;

  /// No description provided for @readingProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% read'**
  String readingProgress(int percent);

  /// No description provided for @readingLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading level'**
  String get readingLevelLabel;

  /// No description provided for @parentalGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a grown-up'**
  String get parentalGateTitle;

  /// No description provided for @parentalGateBody.
  ///
  /// In en, this message translates to:
  /// **'This part is for parents. To continue, type the answer.'**
  String get parentalGateBody;

  /// No description provided for @parentalGateQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is {a} times {b}?'**
  String parentalGateQuestion(int a, int b);

  /// No description provided for @parentalGateAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get parentalGateAnswer;

  /// No description provided for @parentalGateWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Here\'s a new one.'**
  String get parentalGateWrong;

  /// No description provided for @parentalGateContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get parentalGateContinue;

  /// No description provided for @profileDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get profileDefaultName;

  /// No description provided for @profileSwitchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reading as {name}. Switch reader'**
  String profileSwitchTooltip(String name);

  /// No description provided for @profileWhoIsReading.
  ///
  /// In en, this message translates to:
  /// **'Who\'s reading?'**
  String get profileWhoIsReading;

  /// No description provided for @profileManage.
  ///
  /// In en, this message translates to:
  /// **'Manage readers'**
  String get profileManage;

  /// No description provided for @profileManageHint.
  ///
  /// In en, this message translates to:
  /// **'Add, rename or remove readers'**
  String get profileManageHint;

  /// No description provided for @profilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Readers'**
  String get profilesTitle;

  /// No description provided for @profilesIntro.
  ///
  /// In en, this message translates to:
  /// **'Each reader gets their own name, picture and reading level. Up to {max} readers on this device with Premium.'**
  String profilesIntro(int max);

  /// No description provided for @profileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a reader'**
  String get profileAdd;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit reader'**
  String get profileEdit;

  /// No description provided for @profileRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get profileRemove;

  /// No description provided for @profileRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String profileRemoveTitle(String name);

  /// No description provided for @profileRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Their name, picture and reading level are removed from this device. Saved articles stay.'**
  String get profileRemoveBody;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'First name or nickname'**
  String get profileNameHint;

  /// No description provided for @profilePicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get profilePicture;

  /// No description provided for @profilePictureOption.
  ///
  /// In en, this message translates to:
  /// **'Picture {number}'**
  String profilePictureOption(int number);

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Pocket Premium'**
  String get premiumTitle;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumBadge;

  /// No description provided for @premiumHeadline.
  ///
  /// In en, this message translates to:
  /// **'More to explore for the whole family'**
  String get premiumHeadline;

  /// No description provided for @premiumReasonProfiles.
  ///
  /// In en, this message translates to:
  /// **'Add more readers with Premium'**
  String get premiumReasonProfiles;

  /// No description provided for @premiumReasonGuides.
  ///
  /// In en, this message translates to:
  /// **'Download every field guide with Premium'**
  String get premiumReasonGuides;

  /// No description provided for @premiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything in the free app, plus:'**
  String get premiumSubtitle;

  /// No description provided for @premiumBenefitProfiles.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 readers'**
  String get premiumBenefitProfiles;

  /// No description provided for @premiumBenefitProfilesBody.
  ///
  /// In en, this message translates to:
  /// **'Each child gets their own name, picture and reading level.'**
  String get premiumBenefitProfilesBody;

  /// No description provided for @premiumBenefitOffline.
  ///
  /// In en, this message translates to:
  /// **'All offline field guides'**
  String get premiumBenefitOffline;

  /// No description provided for @premiumBenefitOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Download themed guides for trips, classrooms and days outdoors.'**
  String get premiumBenefitOfflineBody;

  /// No description provided for @premiumBenefitSupport.
  ///
  /// In en, this message translates to:
  /// **'No ads, ever'**
  String get premiumBenefitSupport;

  /// No description provided for @premiumBenefitSupportBody.
  ///
  /// In en, this message translates to:
  /// **'Your subscription pays for new articles and pictures.'**
  String get premiumBenefitSupportBody;

  /// No description provided for @premiumPlanFamilyAnnual.
  ///
  /// In en, this message translates to:
  /// **'Family, yearly'**
  String get premiumPlanFamilyAnnual;

  /// No description provided for @premiumPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Family, monthly'**
  String get premiumPlanMonthly;

  /// No description provided for @premiumYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get premiumYear;

  /// No description provided for @premiumMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get premiumMonth;

  /// No description provided for @premiumSave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String premiumSave(int percent);

  /// No description provided for @premiumTrialDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day free} other{{days} days free}}'**
  String premiumTrialDays(int days);

  /// No description provided for @premiumPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String premiumPerMonth(String price);

  /// No description provided for @premiumPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price}/year'**
  String premiumPerYear(String price);

  /// No description provided for @premiumTrialThen.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day free, then {price}} other{{days} days free, then {price}}}'**
  String premiumTrialThen(int days, String price);

  /// No description provided for @premiumStartTrial.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Start 1-day free trial} other{Start {days}-day free trial}}'**
  String premiumStartTrial(int days);

  /// No description provided for @premiumSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get premiumSubscribe;

  /// No description provided for @premiumAutoRenewTerms.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically until you cancel. Cancel at least 24 hours before the period ends in your App Store or Google Play settings. Payment is taken from your store account.'**
  String get premiumAutoRenewTerms;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestore;

  /// No description provided for @premiumTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get premiumTerms;

  /// No description provided for @premiumPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get premiumPrivacy;

  /// No description provided for @premiumStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store isn\'t available right now. Check your connection and try again.'**
  String get premiumStoreUnavailable;

  /// No description provided for @premiumOn.
  ///
  /// In en, this message translates to:
  /// **'Premium is on'**
  String get premiumOn;

  /// No description provided for @premiumOnShort.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get premiumOnShort;

  /// No description provided for @premiumTileUpsell.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 readers and offline field guides'**
  String get premiumTileUpsell;

  /// No description provided for @premiumOnTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get premiumOnTrial;

  /// No description provided for @premiumFamilyShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with you through Family Sharing'**
  String get premiumFamilyShared;

  /// No description provided for @premiumRenewsOn.
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String premiumRenewsOn(String date);

  /// No description provided for @premiumEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String premiumEndsOn(String date);

  /// No description provided for @premiumOnAccount.
  ///
  /// In en, this message translates to:
  /// **'Included with your family account'**
  String get premiumOnAccount;

  /// No description provided for @premiumManagedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'This plan is managed where it was set up, not in the app store.'**
  String get premiumManagedElsewhere;

  /// No description provided for @premiumManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get premiumManage;

  /// No description provided for @premiumNoticePurchased.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Premium!'**
  String get premiumNoticePurchased;

  /// No description provided for @premiumNoticeRestored.
  ///
  /// In en, this message translates to:
  /// **'Premium restored.'**
  String get premiumNoticeRestored;

  /// No description provided for @premiumNoticeNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found for this store account.'**
  String get premiumNoticeNothingToRestore;

  /// No description provided for @premiumNoticePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval. Premium turns on once it\'s approved.'**
  String get premiumNoticePending;

  /// No description provided for @premiumNoticeFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. You haven\'t been charged.'**
  String get premiumNoticeFailed;

  /// No description provided for @premiumNoticeCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm the purchase yet. We\'ll check again when you\'re online.'**
  String get premiumNoticeCheckFailed;

  /// No description provided for @guidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Field guides'**
  String get guidesTitle;

  /// No description provided for @guidesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download a guide and read it without internet.'**
  String get guidesSubtitle;

  /// No description provided for @guidesSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get guidesSeeAll;

  /// No description provided for @guidesOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. These guides are saved on this device.'**
  String get guidesOffline;

  /// No description provided for @guideArticleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 article} other{{count} articles}}'**
  String guideArticleCount(int count);

  /// No description provided for @guideFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get guideFree;

  /// No description provided for @guideSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get guideSaved;

  /// No description provided for @guideUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get guideUpdateAvailable;

  /// No description provided for @guideDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get guideDownloading;

  /// No description provided for @guideDownload.
  ///
  /// In en, this message translates to:
  /// **'Download for offline'**
  String get guideDownload;

  /// No description provided for @guideUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get guideUnlock;

  /// No description provided for @guideUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get guideUpdate;

  /// No description provided for @guideRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get guideRemove;

  /// No description provided for @guideSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device.'**
  String get guideSavedHint;

  /// No description provided for @guideInThisGuide.
  ///
  /// In en, this message translates to:
  /// **'In this guide'**
  String get guideInThisGuide;

  /// No description provided for @guideDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The download didn\'t finish. Check your connection and try again.'**
  String get guideDownloadFailed;

  /// No description provided for @answerLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick answer'**
  String get answerLabel;

  /// No description provided for @answerReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read the article'**
  String get answerReadMore;

  /// No description provided for @pathsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning paths'**
  String get pathsTitle;

  /// No description provided for @pathsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A few articles in a row, from first steps to the big picture.'**
  String get pathsSubtitle;

  /// No description provided for @pathProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} read'**
  String pathProgress(int done, int total);

  /// No description provided for @pathComplete.
  ///
  /// In en, this message translates to:
  /// **'Finished!'**
  String get pathComplete;

  /// No description provided for @pathCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'You finished this path!'**
  String get pathCompleteTitle;

  /// No description provided for @pathCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Every article read. Try the quiz, or pick another path.'**
  String get pathCompleteBody;

  /// No description provided for @pathStart.
  ///
  /// In en, this message translates to:
  /// **'Start the path'**
  String get pathStart;

  /// No description provided for @pathContinue.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}'**
  String pathContinue(String title);

  /// No description provided for @pathUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get pathUnlock;

  /// No description provided for @pathQuiz.
  ///
  /// In en, this message translates to:
  /// **'Test yourself'**
  String get pathQuiz;

  /// No description provided for @pathStepDone.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get pathStepDone;

  /// No description provided for @premiumReasonPaths.
  ///
  /// In en, this message translates to:
  /// **'Follow every learning path with Premium'**
  String get premiumReasonPaths;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1-day streak} other{{days}-day streak}}'**
  String streakDays(int days);

  /// No description provided for @streakDoneToday.
  ///
  /// In en, this message translates to:
  /// **'You\'ve read something today. See you tomorrow!'**
  String get streakDoneToday;

  /// No description provided for @streakReadToday.
  ///
  /// In en, this message translates to:
  /// **'Read one article today to keep it going.'**
  String get streakReadToday;

  /// No description provided for @streakHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'Finish an article or a quiz on a day to count it. Missed a day? One rest day a week won\'t break your streak.'**
  String get streakHowItWorks;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderTitle;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String reminderAt(String time);

  /// No description provided for @reminderChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get reminderChangeTime;

  /// No description provided for @reminderPickTime.
  ///
  /// In en, this message translates to:
  /// **'Remind at'**
  String get reminderPickTime;

  /// No description provided for @reminderNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for this app. Turn them on in your phone\'s settings.'**
  String get reminderNotAllowed;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Something new to discover'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s curiosity is waiting in Pocket Encyclopedia.'**
  String get reminderNotificationBody;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a fact'**
  String get shareTitle;

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// No description provided for @shareDidYouKnow.
  ///
  /// In en, this message translates to:
  /// **'Did you know?'**
  String get shareDidYouKnow;

  /// No description provided for @shareFrom.
  ///
  /// In en, this message translates to:
  /// **'From: {title}'**
  String shareFrom(String title);

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}. From \"{title}\" in Pocket Encyclopedia.'**
  String shareText(String label, String value, String title);

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share right now. Please try again.'**
  String get shareFailed;

  /// No description provided for @bilingualTitle.
  ///
  /// In en, this message translates to:
  /// **'Side-by-side reading'**
  String get bilingualTitle;

  /// No description provided for @bilingualShowEnglish.
  ///
  /// In en, this message translates to:
  /// **'Show English under each paragraph'**
  String get bilingualShowEnglish;

  /// No description provided for @bilingualShowVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Show Vietnamese under each paragraph'**
  String get bilingualShowVietnamese;

  /// No description provided for @picturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore by picture'**
  String get picturesTitle;

  /// No description provided for @picturesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the labels in our pictures and play \"find it\".'**
  String get picturesSubtitle;

  /// No description provided for @picturesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No labelled pictures yet. Check back soon.'**
  String get picturesEmpty;

  /// No description provided for @picturesLabels.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 label} other{{count} labels}}'**
  String picturesLabels(int count);

  /// No description provided for @picturesLabelsAndGame.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 label · find it} other{{count} labels · find it}}'**
  String picturesLabelsAndGame(int count);

  /// No description provided for @picturesTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a label to find out more.'**
  String get picturesTapHint;

  /// No description provided for @findItTitle.
  ///
  /// In en, this message translates to:
  /// **'Find it'**
  String get findItTitle;

  /// No description provided for @findItPlay.
  ///
  /// In en, this message translates to:
  /// **'Play \"find it\"'**
  String get findItPlay;

  /// No description provided for @findItProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String findItProgress(int current, int total);

  /// No description provided for @findItPrompt.
  ///
  /// In en, this message translates to:
  /// **'Find: {label}'**
  String findItPrompt(String label);

  /// No description provided for @findItTap.
  ///
  /// In en, this message translates to:
  /// **'Tap the spot in the picture.'**
  String get findItTap;

  /// No description provided for @findItTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not there. Try again!'**
  String get findItTryAgain;

  /// No description provided for @findItHint.
  ///
  /// In en, this message translates to:
  /// **'Here\'s a clue: look inside the circle.'**
  String get findItHint;

  /// No description provided for @findItDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'All found!'**
  String get findItDoneTitle;

  /// No description provided for @findItDoneBody.
  ///
  /// In en, this message translates to:
  /// **'You found {firstTry} of {total} on the first try.'**
  String findItDoneBody(int firstTry, int total);

  /// No description provided for @findItAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get findItAgain;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Family report'**
  String get reportTitle;

  /// No description provided for @reportHint.
  ///
  /// In en, this message translates to:
  /// **'What each reader explored this week'**
  String get reportHint;

  /// No description provided for @reportIntro.
  ///
  /// In en, this message translates to:
  /// **'The last seven days, for each reader on this phone. It stays on this device.'**
  String get reportIntro;

  /// No description provided for @reportActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reading days yet} =1{Read on 1 day} other{Read on {count} days}}'**
  String reportActiveDays(int count);

  /// No description provided for @reportArticlesRead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No articles finished} =1{1 article finished} other{{count} articles finished}}'**
  String reportArticlesRead(int count);

  /// No description provided for @reportAndMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String reportAndMore(int count);

  /// No description provided for @reportQuizzes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quiz finished} other{{count} quizzes finished}}'**
  String reportQuizzes(int count);

  /// No description provided for @reportNothingYet.
  ///
  /// In en, this message translates to:
  /// **'{name} hasn\'t finished anything this week yet.'**
  String reportNothingYet(String name);

  /// No description provided for @reportTalkTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk about it'**
  String get reportTalkTitle;

  /// No description provided for @reportTalkQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask {name}: \"{fact}?\" (from {title})'**
  String reportTalkQuestion(String name, String fact, String title);

  /// No description provided for @reportTalkAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String reportTalkAnswer(String answer);

  /// No description provided for @reportShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show the answer'**
  String get reportShowAnswer;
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
