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

  /// No description provided for @tabDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get tabDiscover;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @discoverGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String discoverGreeting(String name);

  /// No description provided for @discoverSubheading.
  ///
  /// In en, this message translates to:
  /// **'Here is something new to wonder about today.'**
  String get discoverSubheading;

  /// No description provided for @exploreFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get exploreFeatured;

  /// No description provided for @exploreTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending this week'**
  String get exploreTrending;

  /// No description provided for @exploreRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get exploreRecentlyUpdated;

  /// No description provided for @exploreEditorsPicks.
  ///
  /// In en, this message translates to:
  /// **'Editors\' picks'**
  String get exploreEditorsPicks;

  /// No description provided for @exploreMoreWays.
  ///
  /// In en, this message translates to:
  /// **'More ways to explore'**
  String get exploreMoreWays;

  /// No description provided for @exploreQuizzesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Test what you know, with an explanation for every answer.'**
  String get exploreQuizzesSubtitle;

  /// No description provided for @exploreSectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Check back soon.'**
  String get exploreSectionEmpty;

  /// No description provided for @profileFamilyGroup.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get profileFamilyGroup;

  /// No description provided for @profileReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See what everyone read this week'**
  String get profileReportSubtitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @profileAboutGroup.
  ///
  /// In en, this message translates to:
  /// **'About and policies'**
  String get profileAboutGroup;

  /// No description provided for @profileAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sources, credits and licences'**
  String get profileAboutSubtitle;

  /// No description provided for @profileVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String profileVersion(String version);

  /// No description provided for @profileSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep reading in step'**
  String get profileSignedOutTitle;

  /// No description provided for @profileSignedOutBody.
  ///
  /// In en, this message translates to:
  /// **'A grown-up can sign in to save articles, keep reading history and Premium on every device.'**
  String get profileSignedOutBody;

  /// No description provided for @profileFamilyAccount.
  ///
  /// In en, this message translates to:
  /// **'Family account'**
  String get profileFamilyAccount;

  /// No description provided for @profileManageAccount.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get profileManageAccount;

  /// No description provided for @profileReadingNow.
  ///
  /// In en, this message translates to:
  /// **'{name} is reading'**
  String profileReadingNow(String name);

  /// No description provided for @profileSwitchReader.
  ///
  /// In en, this message translates to:
  /// **'Tap to switch reader'**
  String get profileSwitchReader;

  /// No description provided for @profilePremiumOn.
  ///
  /// In en, this message translates to:
  /// **'Premium is on'**
  String get profilePremiumOn;

  /// No description provided for @profilePremiumOff.
  ///
  /// In en, this message translates to:
  /// **'Extra readers, every field guide and learning path'**
  String get profilePremiumOff;

  /// No description provided for @profilePremiumWeb.
  ///
  /// In en, this message translates to:
  /// **'Get the family plan with PayPal, or sign in to an account that has it'**
  String get profilePremiumWeb;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get settingsReading;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @legalEditorialPolicy.
  ///
  /// In en, this message translates to:
  /// **'How we write articles'**
  String get legalEditorialPolicy;

  /// No description provided for @legalSourcesPolicy.
  ///
  /// In en, this message translates to:
  /// **'Where our facts come from'**
  String get legalSourcesPolicy;

  /// No description provided for @legalCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright and credits'**
  String get legalCopyright;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTerms;

  /// No description provided for @legalReadFull.
  ///
  /// In en, this message translates to:
  /// **'Read the full version'**
  String get legalReadFull;

  /// No description provided for @languageDevice.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageDevice;

  /// No description provided for @languageDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Follows your phone or browser'**
  String get languageDeviceHint;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'The language of the app and its articles.'**
  String get languageHint;

  /// No description provided for @languageArticlesNote.
  ///
  /// In en, this message translates to:
  /// **'When an article is not written in this language yet, the app says so and offers the version that exists.'**
  String get languageArticlesNote;

  /// No description provided for @settingsReadingHint.
  ///
  /// In en, this message translates to:
  /// **'Reading settings for {name}. Each reader has their own level.'**
  String settingsReadingHint(String name);

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'One gentle reminder a day, only if you turn it on.'**
  String get settingsNotificationsHint;

  /// No description provided for @privacyOnDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get privacyOnDeviceTitle;

  /// No description provided for @privacyOnDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Readers, reading levels, streaks, the family report and recent searches stay on this device.'**
  String get privacyOnDeviceBody;

  /// No description provided for @privacyAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'With a family account'**
  String get privacyAccountTitle;

  /// No description provided for @privacyAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Saved articles, reading history and Premium are kept with the account so they follow you to other devices.'**
  String get privacyAccountBody;

  /// No description provided for @privacyNeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get privacyNeverTitle;

  /// No description provided for @privacyNeverBody.
  ///
  /// In en, this message translates to:
  /// **'No ads, no ad trackers, no third-party analytics, and no selling of personal information.'**
  String get privacyNeverBody;

  /// No description provided for @privacyClearSearches.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches'**
  String get privacyClearSearches;

  /// No description provided for @privacySearchesCleared.
  ///
  /// In en, this message translates to:
  /// **'Recent searches cleared'**
  String get privacySearchesCleared;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes the account and everything saved with it'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Saved articles, reading history and the account itself will be deleted. This cannot be undone. Subscriptions are not cancelled: cancel them in the App Store, Google Play or PayPal first.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get deleteAccountDone;

  /// No description provided for @historyContinueAt.
  ///
  /// In en, this message translates to:
  /// **'Continue reading · {percent}%'**
  String historyContinueAt(int percent);

  /// No description provided for @collectionArticleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 article} other{{count} articles}}'**
  String collectionArticleCount(int count);

  /// No description provided for @collectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collectionsTitle;

  /// No description provided for @collectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reading lists on a theme, put together by our editors'**
  String get collectionsSubtitle;

  /// No description provided for @collectionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This collection is no longer available.'**
  String get collectionNotFound;

  /// No description provided for @collectionKicker.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collectionKicker;

  /// No description provided for @collectionProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} read'**
  String collectionProgress(int done, int total);

  /// No description provided for @collectionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get collectionContinue;

  /// No description provided for @collectionStart.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get collectionStart;

  /// No description provided for @collectionSave.
  ///
  /// In en, this message translates to:
  /// **'Save collection'**
  String get collectionSave;

  /// No description provided for @collectionUnsave.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get collectionUnsave;

  /// No description provided for @collectionSignInToSave.
  ///
  /// In en, this message translates to:
  /// **'A grown-up can sign in to save collections.'**
  String get collectionSignInToSave;

  /// No description provided for @collectionsBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse collections'**
  String get collectionsBrowse;

  /// No description provided for @historyFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get historyFinished;

  /// No description provided for @historyProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% read'**
  String historyProgress(int percent);

  /// No description provided for @savedArticlesTab.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get savedArticlesTab;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @savedCollectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Collections you save show up here.'**
  String get savedCollectionsEmpty;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Articles you read show up here, so you can pick up where you left off.'**
  String get historyEmpty;

  /// No description provided for @historySynced.
  ///
  /// In en, this message translates to:
  /// **'Kept in step on every device signed in to this account.'**
  String get historySynced;

  /// No description provided for @historyThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Kept on this device. Sign in to keep it on every device.'**
  String get historyThisDevice;

  /// No description provided for @historyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get historyClear;

  /// No description provided for @historyClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear reading history?'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the list and where each article was left off, on this device and in the account.'**
  String get historyClearBody;

  /// No description provided for @searchTitleSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get searchTitleSuggestions;

  /// No description provided for @searchResultsHeading.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get searchResultsHeading;

  /// No description provided for @searchAllSubjects.
  ///
  /// In en, this message translates to:
  /// **'All subjects'**
  String get searchAllSubjects;

  /// No description provided for @citationLabel.
  ///
  /// In en, this message translates to:
  /// **'Source {number}'**
  String citationLabel(int number);

  /// No description provided for @typeArticle.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get typeArticle;

  /// No description provided for @typePerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get typePerson;

  /// No description provided for @typePlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get typePlace;

  /// No description provided for @typeEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get typeEvent;

  /// No description provided for @typeConcept.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get typeConcept;

  /// No description provided for @typeOrganization.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get typeOrganization;

  /// No description provided for @typeSpecies.
  ///
  /// In en, this message translates to:
  /// **'Living thing'**
  String get typeSpecies;

  /// No description provided for @searchAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All kinds'**
  String get searchAllTypes;

  /// No description provided for @feedbackReport.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get feedbackReport;

  /// No description provided for @feedbackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Our editors will take a look.'**
  String get feedbackThanks;

  /// No description provided for @feedbackMistake.
  ///
  /// In en, this message translates to:
  /// **'Something is wrong'**
  String get feedbackMistake;

  /// No description provided for @feedbackUnclear.
  ///
  /// In en, this message translates to:
  /// **'Hard to understand'**
  String get feedbackUnclear;

  /// No description provided for @feedbackPicture.
  ///
  /// In en, this message translates to:
  /// **'Problem with a picture'**
  String get feedbackPicture;

  /// No description provided for @feedbackOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get feedbackOther;

  /// No description provided for @feedbackNote.
  ///
  /// In en, this message translates to:
  /// **'What should we look at? (optional)'**
  String get feedbackNote;

  /// No description provided for @feedbackNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Please don\'t include names, email addresses or other personal details.'**
  String get feedbackNoteHint;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @articleNotInVietnamese.
  ///
  /// In en, this message translates to:
  /// **'This article isn\'t written in Tiếng Việt yet, so you\'re reading the English version.'**
  String get articleNotInVietnamese;

  /// No description provided for @articleNotInLanguage.
  ///
  /// In en, this message translates to:
  /// **'This article isn\'t written in your language yet, so you\'re reading the English version.'**
  String get articleNotInLanguage;

  /// No description provided for @privacyCountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Anonymous counts'**
  String get privacyCountsTitle;

  /// No description provided for @privacyCountsBody.
  ///
  /// In en, this message translates to:
  /// **'To see which articles are read and which searches find nothing, the app sends totals without any account, device or reader details: which articles were opened, how many searches were made, single words that found nothing (kept for 30 days), and whether the app ran on iPhone, Android or the web and in which language. Reports you send with “Report a problem” carry no account details either.'**
  String get privacyCountsBody;

  /// No description provided for @webPayIntro.
  ///
  /// In en, this message translates to:
  /// **'Premium belongs to your family account, so it also works in the app on any phone or tablet where you sign in.'**
  String get webPayIntro;

  /// No description provided for @webPayAnnual.
  ///
  /// In en, this message translates to:
  /// **'Family, yearly'**
  String get webPayAnnual;

  /// No description provided for @webPayMonthly.
  ///
  /// In en, this message translates to:
  /// **'Family, monthly'**
  String get webPayMonthly;

  /// No description provided for @webPayPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price}/year'**
  String webPayPerYear(String price);

  /// No description provided for @webPayPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String webPayPerMonth(String price);

  /// No description provided for @webPayTrialThen.
  ///
  /// In en, this message translates to:
  /// **'{days} days free, then {price}/year'**
  String webPayTrialThen(int days, String price);

  /// No description provided for @webPaySave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String webPaySave(int percent);

  /// No description provided for @webPayTrialBadge.
  ///
  /// In en, this message translates to:
  /// **'{days} days free'**
  String webPayTrialBadge(int days);

  /// No description provided for @webPayAdult.
  ///
  /// In en, this message translates to:
  /// **'I\'m a parent or guardian, 18 or older, and I will pay for this subscription'**
  String get webPayAdult;

  /// No description provided for @webPaySignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create a family account first. Premium is attached to that account.'**
  String get webPaySignInBody;

  /// No description provided for @webPaySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create account'**
  String get webPaySignIn;

  /// No description provided for @webPaySignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String webPaySignedInAs(String email);

  /// No description provided for @webPayBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll confirm the subscription in PayPal, with your PayPal balance, bank account or card.'**
  String get webPayBody;

  /// No description provided for @webPayRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically until you cancel. Cancel any time in PayPal before the next payment. Premium is for one family account and up to 5 readers.'**
  String get webPayRenew;

  /// No description provided for @webPayChecking.
  ///
  /// In en, this message translates to:
  /// **'Confirming with PayPal…'**
  String get webPayChecking;

  /// No description provided for @webPayNotReady.
  ///
  /// In en, this message translates to:
  /// **'Payments are not set up on this site yet.'**
  String get webPayNotReady;

  /// No description provided for @webPayNotReadyDev.
  ///
  /// In en, this message translates to:
  /// **'Missing PayPal settings: {list}. See docs/web-onboarding.md.'**
  String webPayNotReadyDev(String list);

  /// No description provided for @webPayLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'PayPal couldn\'t load. Check your connection and try again.'**
  String get webPayLoadFailed;

  /// No description provided for @webPayDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium is on!'**
  String get webPayDoneTitle;

  /// No description provided for @webPayDoneBody.
  ///
  /// In en, this message translates to:
  /// **'On your child\'s phone or tablet, open Pocket Encyclopedia, tap the account button and sign in with {email}.'**
  String webPayDoneBody(String email);

  /// No description provided for @webPayDoneTrial.
  ///
  /// In en, this message translates to:
  /// **'Your free trial ends in {days} days. PayPal will email you before the first payment.'**
  String webPayDoneTrial(int days);

  /// No description provided for @webPayErrPayment.
  ///
  /// In en, this message translates to:
  /// **'The payment didn\'t go through. You haven\'t been charged.'**
  String get webPayErrPayment;

  /// No description provided for @webPayErrVerify.
  ///
  /// In en, this message translates to:
  /// **'PayPal approved it, but we couldn\'t confirm yet. Premium will turn on by itself within a few minutes; you won\'t be charged twice.'**
  String get webPayErrVerify;

  /// No description provided for @webPayErrOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'That subscription belongs to another account.'**
  String get webPayErrOtherAccount;

  /// No description provided for @webPayManage.
  ///
  /// In en, this message translates to:
  /// **'Manage or cancel any time in your PayPal account under Automatic payments.'**
  String get webPayManage;

  /// No description provided for @webSiteDescription.
  ///
  /// In en, this message translates to:
  /// **'Illustrated, carefully reviewed articles for curious kids and the grown-ups who read with them. In English and Vietnamese.'**
  String get webSiteDescription;

  /// No description provided for @categoryPartOf.
  ///
  /// In en, this message translates to:
  /// **'Part of {subject}'**
  String categoryPartOf(String subject);

  /// No description provided for @searchShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more ({count} more)'**
  String searchShowMore(int count);

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// No description provided for @timelineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Events and lives in order'**
  String get timelineSubtitle;

  /// No description provided for @timelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the timeline yet. Articles appear here once an editor adds a date.'**
  String get timelineEmpty;

  /// No description provided for @timelineBce.
  ///
  /// In en, this message translates to:
  /// **'BCE'**
  String get timelineBce;

  /// No description provided for @timelineBefore.
  ///
  /// In en, this message translates to:
  /// **'Before {year}'**
  String timelineBefore(String year);

  /// No description provided for @timelineSince.
  ///
  /// In en, this message translates to:
  /// **'{year} to today'**
  String timelineSince(String year);

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapTitle;

  /// No description provided for @mapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Places around the world'**
  String get mapSubtitle;

  /// No description provided for @mapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No places on the map yet. Articles appear here once an editor adds where they are.'**
  String get mapEmpty;

  /// No description provided for @mapShowList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get mapShowList;

  /// No description provided for @mapShowMap.
  ///
  /// In en, this message translates to:
  /// **'Show the map'**
  String get mapShowMap;

  /// No description provided for @mapSemantics.
  ///
  /// In en, this message translates to:
  /// **'World map with {count} places. Use the list for each place.'**
  String mapSemantics(int count);

  /// No description provided for @mapHere.
  ///
  /// In en, this message translates to:
  /// **'{count} articles here'**
  String mapHere(int count);

  /// No description provided for @mapRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get mapRead;

  /// No description provided for @mapZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch or scroll to zoom. Tap a dot.'**
  String get mapZoomHint;

  /// No description provided for @mapCredit.
  ///
  /// In en, this message translates to:
  /// **'Map outline: Natural Earth (public domain)'**
  String get mapCredit;

  /// No description provided for @articleSeeOnTimeline.
  ///
  /// In en, this message translates to:
  /// **'On the timeline'**
  String get articleSeeOnTimeline;

  /// No description provided for @articleSeeOnMap.
  ///
  /// In en, this message translates to:
  /// **'On the map'**
  String get articleSeeOnMap;

  /// No description provided for @articleWhen.
  ///
  /// In en, this message translates to:
  /// **'When: {value}'**
  String articleWhen(String value);

  /// No description provided for @articleWhere.
  ///
  /// In en, this message translates to:
  /// **'Where: {value}'**
  String articleWhere(String value);

  /// No description provided for @offlineSave.
  ///
  /// In en, this message translates to:
  /// **'Read offline'**
  String get offlineSave;

  /// No description provided for @offlineSaved.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get offlineSaved;

  /// No description provided for @offlineSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get offlineSaving;

  /// No description provided for @offlineRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from this device'**
  String get offlineRemove;

  /// No description provided for @offlineFull.
  ///
  /// In en, this message translates to:
  /// **'You can keep up to {count} articles on this device. Remove one first.'**
  String offlineFull(int count);

  /// No description provided for @offlineFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save it. Check your connection and try again.'**
  String get offlineFailed;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get offlineTitle;

  /// No description provided for @offlineHint.
  ///
  /// In en, this message translates to:
  /// **'Read these without a connection. No account needed.'**
  String get offlineHint;

  /// No description provided for @becauseYouRead.
  ///
  /// In en, this message translates to:
  /// **'Because you read {title}'**
  String becauseYouRead(String title);

  /// No description provided for @connectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'How it connects'**
  String get connectionsTitle;

  /// No description provided for @connectionsExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore connections'**
  String get connectionsExplore;

  /// No description provided for @connectionsMapLabel.
  ///
  /// In en, this message translates to:
  /// **'Connections of {title}: {count} articles. The list below names each one.'**
  String connectionsMapLabel(String title, int count);

  /// No description provided for @connPartOf.
  ///
  /// In en, this message translates to:
  /// **'Part of'**
  String get connPartOf;

  /// No description provided for @connIncludes.
  ///
  /// In en, this message translates to:
  /// **'Includes'**
  String get connIncludes;

  /// No description provided for @connCauses.
  ///
  /// In en, this message translates to:
  /// **'Led to'**
  String get connCauses;

  /// No description provided for @connCausedBy.
  ///
  /// In en, this message translates to:
  /// **'Caused by'**
  String get connCausedBy;

  /// No description provided for @connInfluenced.
  ///
  /// In en, this message translates to:
  /// **'Influenced'**
  String get connInfluenced;

  /// No description provided for @connInfluencedBy.
  ///
  /// In en, this message translates to:
  /// **'Influenced by'**
  String get connInfluencedBy;

  /// No description provided for @connCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Made by'**
  String get connCreatedBy;

  /// No description provided for @connCreated.
  ///
  /// In en, this message translates to:
  /// **'Made'**
  String get connCreated;

  /// No description provided for @connLocatedIn.
  ///
  /// In en, this message translates to:
  /// **'Found in'**
  String get connLocatedIn;

  /// No description provided for @connLocationOf.
  ///
  /// In en, this message translates to:
  /// **'Home to'**
  String get connLocationOf;

  /// No description provided for @connRelatedTo.
  ///
  /// In en, this message translates to:
  /// **'Linked to'**
  String get connRelatedTo;

  /// No description provided for @connectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No links for this topic yet. Open the article to read it on its own.'**
  String get connectionsEmpty;

  /// No description provided for @connectionsOpenArticle.
  ///
  /// In en, this message translates to:
  /// **'Open the article'**
  String get connectionsOpenArticle;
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
