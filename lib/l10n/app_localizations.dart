import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('tr'),
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Lie Detector'**
  String get appTitle;

  /// Subtitle shown on splash screen
  ///
  /// In en, this message translates to:
  /// **'AI Driven Mystery'**
  String get aiDrivenMystery;

  /// Subtitle on character selection screen
  ///
  /// In en, this message translates to:
  /// **'Select a suspect to begin!'**
  String get selectSuspect;

  /// Label above the stress bar
  ///
  /// In en, this message translates to:
  /// **'STRESS LEVEL'**
  String get stressLevel;

  /// No description provided for @stressCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get stressCalm;

  /// No description provided for @stressNervous.
  ///
  /// In en, this message translates to:
  /// **'Nervous'**
  String get stressNervous;

  /// No description provided for @stressStressed.
  ///
  /// In en, this message translates to:
  /// **'Stressed'**
  String get stressStressed;

  /// No description provided for @stressPanic.
  ///
  /// In en, this message translates to:
  /// **'Panic!'**
  String get stressPanic;

  /// No description provided for @stressConfession.
  ///
  /// In en, this message translates to:
  /// **'💥 CONFESSION!'**
  String get stressConfession;

  /// Button text to accuse suspect of lying
  ///
  /// In en, this message translates to:
  /// **'Accuse!'**
  String get accuseButton;

  /// Hint button tooltip
  ///
  /// In en, this message translates to:
  /// **'Get Hint'**
  String get hintButton;

  /// Confession overlay title
  ///
  /// In en, this message translates to:
  /// **'🚨 I CONFESS! 🚨'**
  String get confessionTitle;

  /// No description provided for @confessionBody.
  ///
  /// In en, this message translates to:
  /// **'The suspect couldn\'t take it and confessed!\n\n\"Okay, okay... I\'ll tell everything.\nYes, I did it. I can\'t lie anymore...\"'**
  String get confessionBody;

  /// No description provided for @caseSolved.
  ///
  /// In en, this message translates to:
  /// **'CASE SOLVED!'**
  String get caseSolved;

  /// No description provided for @newInterrogation.
  ///
  /// In en, this message translates to:
  /// **'New Interrogation'**
  String get newInterrogation;

  /// No description provided for @startInterrogation.
  ///
  /// In en, this message translates to:
  /// **'Start the interrogation!\nAsk the suspect your first question...'**
  String get startInterrogation;

  /// No description provided for @suspectThinking.
  ///
  /// In en, this message translates to:
  /// **'Suspect is thinking...'**
  String get suspectThinking;

  /// No description provided for @typeYourQuestion.
  ///
  /// In en, this message translates to:
  /// **'Type your question...'**
  String get typeYourQuestion;

  /// No description provided for @lieCaught.
  ///
  /// In en, this message translates to:
  /// **'You Caught the Lie!'**
  String get lieCaught;

  /// No description provided for @lieCaughtBody.
  ///
  /// In en, this message translates to:
  /// **'🎯 Correct guess! That was a lie!\nThe suspect\'s stress level increases by +20...\nThey will start to panic even more!'**
  String get lieCaughtBody;

  /// No description provided for @wrongAccusation.
  ///
  /// In en, this message translates to:
  /// **'Wrong Accusation!'**
  String get wrongAccusation;

  /// No description provided for @wrongAccusationBody.
  ///
  /// In en, this message translates to:
  /// **'❌ Wrong! The suspect was telling the truth this time.\nThe suspect gained confidence, stress -10.\nListen carefully!'**
  String get wrongAccusationBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @useHint.
  ///
  /// In en, this message translates to:
  /// **'Use Hint'**
  String get useHint;

  /// No description provided for @useHintBody.
  ///
  /// In en, this message translates to:
  /// **'💡 One hint credit will be used.\n\nYou will learn the suspect\'s biggest weakness.\nRemaining credits: {count}'**
  String useHintBody(int count);

  /// No description provided for @giveUp.
  ///
  /// In en, this message translates to:
  /// **'Never mind'**
  String get giveUp;

  /// No description provided for @useHintAction.
  ///
  /// In en, this message translates to:
  /// **'Use Hint'**
  String get useHintAction;

  /// No description provided for @secretHint.
  ///
  /// In en, this message translates to:
  /// **'SECRET HINT'**
  String get secretHint;

  /// No description provided for @gotItContinue.
  ///
  /// In en, this message translates to:
  /// **'Got it, continue'**
  String get gotItContinue;

  /// No description provided for @hintOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of Hints!'**
  String get hintOutTitle;

  /// No description provided for @hintOutBody.
  ///
  /// In en, this message translates to:
  /// **'💡 Would you like to watch a short ad to get a hint?\n\nYou will earn 1 hint credit after watching.'**
  String get hintOutBody;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get noThanks;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch Ad'**
  String get watchAd;

  /// No description provided for @hintEarned.
  ///
  /// In en, this message translates to:
  /// **'🎁 You earned 1 hint credit!'**
  String get hintEarned;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'⏳ Ad is not ready yet. Try again in a minute.'**
  String get adNotReady;

  /// No description provided for @presentEvidence.
  ///
  /// In en, this message translates to:
  /// **'Present Evidence: {name}'**
  String presentEvidence(String name);

  /// No description provided for @evidencePresented.
  ///
  /// In en, this message translates to:
  /// **'EVIDENCE PRESENTED'**
  String get evidencePresented;

  /// No description provided for @presentEvidenceAction.
  ///
  /// In en, this message translates to:
  /// **'Present Evidence!'**
  String get presentEvidenceAction;

  /// No description provided for @expressionNervous.
  ///
  /// In en, this message translates to:
  /// **'Nervous'**
  String get expressionNervous;

  /// No description provided for @expressionAngry.
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get expressionAngry;

  /// No description provided for @expressionCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get expressionCalm;

  /// No description provided for @expressionScared.
  ///
  /// In en, this message translates to:
  /// **'Scared'**
  String get expressionScared;

  /// No description provided for @expressionConfident.
  ///
  /// In en, this message translates to:
  /// **'Confident'**
  String get expressionConfident;

  /// No description provided for @expressionSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get expressionSad;

  /// No description provided for @expressionSurprised.
  ///
  /// In en, this message translates to:
  /// **'Surprised'**
  String get expressionSurprised;

  /// No description provided for @expressionThoughtful.
  ///
  /// In en, this message translates to:
  /// **'Thoughtful'**
  String get expressionThoughtful;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyEasyMedium.
  ///
  /// In en, this message translates to:
  /// **'Easy-Medium'**
  String get difficultyEasyMedium;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyVeryHard.
  ///
  /// In en, this message translates to:
  /// **'Very Hard'**
  String get difficultyVeryHard;

  /// No description provided for @evidenceSubmitted.
  ///
  /// In en, this message translates to:
  /// **'📎 Evidence presented: {name}'**
  String evidenceSubmitted(String name);

  /// No description provided for @presented.
  ///
  /// In en, this message translates to:
  /// **'✓ Presented'**
  String get presented;

  /// No description provided for @initSound.
  ///
  /// In en, this message translates to:
  /// **'Preparing sound system...'**
  String get initSound;

  /// No description provided for @initAds.
  ///
  /// In en, this message translates to:
  /// **'Starting ad service...'**
  String get initAds;

  /// No description provided for @initGemini.
  ///
  /// In en, this message translates to:
  /// **'Checking Gemini AI connection...'**
  String get initGemini;

  /// No description provided for @initGeminiConnected.
  ///
  /// In en, this message translates to:
  /// **'Gemini AI connected ✓'**
  String get initGeminiConnected;

  /// No description provided for @initDemoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode active (Mock AI) ✓'**
  String get initDemoMode;

  /// No description provided for @initReady.
  ///
  /// In en, this message translates to:
  /// **'Ready!'**
  String get initReady;

  /// No description provided for @initializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing...'**
  String get initializing;

  /// Title of the case file briefing screen
  ///
  /// In en, this message translates to:
  /// **'CASE FILE'**
  String get caseFileTitle;

  /// No description provided for @caseFileSuspect.
  ///
  /// In en, this message translates to:
  /// **'SUSPECT'**
  String get caseFileSuspect;

  /// No description provided for @caseFileIncidentDate.
  ///
  /// In en, this message translates to:
  /// **'Incident Date'**
  String get caseFileIncidentDate;

  /// No description provided for @caseFileLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get caseFileLocation;

  /// No description provided for @caseFileVictim.
  ///
  /// In en, this message translates to:
  /// **'Victim / Complainant'**
  String get caseFileVictim;

  /// No description provided for @caseFileSummary.
  ///
  /// In en, this message translates to:
  /// **'INVESTIGATION SUMMARY'**
  String get caseFileSummary;

  /// No description provided for @caseFileEvidenceNotes.
  ///
  /// In en, this message translates to:
  /// **'EVIDENCE NOTES'**
  String get caseFileEvidenceNotes;

  /// No description provided for @caseFileClassified.
  ///
  /// In en, this message translates to:
  /// **'CLASSIFIED'**
  String get caseFileClassified;

  /// No description provided for @caseFileStartInterrogation.
  ///
  /// In en, this message translates to:
  /// **'START INTERROGATION'**
  String get caseFileStartInterrogation;

  /// No description provided for @caseFileDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get caseFileDifficulty;

  /// Title for the report bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Report Content'**
  String get reportContent;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate or offensive content'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonOffTopic.
  ///
  /// In en, this message translates to:
  /// **'Off-topic / irrelevant response'**
  String get reportReasonOffTopic;

  /// No description provided for @reportReasonHarmful.
  ///
  /// In en, this message translates to:
  /// **'Harmful or dangerous content'**
  String get reportReasonHarmful;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your report. We will review it.'**
  String get reportThankYou;

  /// No description provided for @reportDescription.
  ///
  /// In en, this message translates to:
  /// **'If this AI-generated content is inappropriate, you can report it below.'**
  String get reportDescription;

  /// No description provided for @detective.
  ///
  /// In en, this message translates to:
  /// **'🕵️ Detective'**
  String get detective;

  /// No description provided for @suspect.
  ///
  /// In en, this message translates to:
  /// **'😰 Suspect'**
  String get suspect;

  /// No description provided for @evidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'EVIDENCE'**
  String get evidenceLabel;

  /// No description provided for @evidenceRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String evidenceRemaining(int count);

  /// No description provided for @alreadyChecked.
  ///
  /// In en, this message translates to:
  /// **'Already Checked'**
  String get alreadyChecked;

  /// No description provided for @alreadyCheckedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already checked this message.'**
  String get alreadyCheckedBody;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again.'**
  String get errorOccurred;

  /// No description provided for @generateNewCase.
  ///
  /// In en, this message translates to:
  /// **'Generate New Case'**
  String get generateNewCase;

  /// No description provided for @generatingCase.
  ///
  /// In en, this message translates to:
  /// **'Creating a new case...'**
  String get generatingCase;

  /// No description provided for @generateCaseError.
  ///
  /// In en, this message translates to:
  /// **'Could not create a case. Check your connection.'**
  String get generateCaseError;

  /// No description provided for @classicCases.
  ///
  /// In en, this message translates to:
  /// **'CLASSIC CASES'**
  String get classicCases;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @keyEvidence.
  ///
  /// In en, this message translates to:
  /// **'Key Evidence'**
  String get keyEvidence;

  /// No description provided for @evidenceOneTimeWarning.
  ///
  /// In en, this message translates to:
  /// **'Evidence can only be presented once!'**
  String get evidenceOneTimeWarning;

  /// No description provided for @exitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Interrogation?'**
  String get exitConfirmTitle;

  /// No description provided for @exitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your current progress will be lost.'**
  String get exitConfirmBody;

  /// No description provided for @exitConfirmLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get exitConfirmLeave;

  /// No description provided for @exitConfirmStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get exitConfirmStay;

  /// No description provided for @catchLieTutorial.
  ///
  /// In en, this message translates to:
  /// **'Long press a suspect message to check for lies!'**
  String get catchLieTutorial;

  /// No description provided for @liesCaught.
  ///
  /// In en, this message translates to:
  /// **'Lies caught'**
  String get liesCaught;

  /// No description provided for @wrongAccusations.
  ///
  /// In en, this message translates to:
  /// **'Wrong accusations'**
  String get wrongAccusations;

  /// No description provided for @evidenceUsed.
  ///
  /// In en, this message translates to:
  /// **'Evidence used'**
  String get evidenceUsed;

  /// No description provided for @interrogationRoom.
  ///
  /// In en, this message translates to:
  /// **'Interrogation Room'**
  String get interrogationRoom;

  /// No description provided for @turnsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String turnsRemaining(int count);

  /// No description provided for @gameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'SUSPECT ESCAPED'**
  String get gameOverTitle;

  /// No description provided for @gameOverBody.
  ///
  /// In en, this message translates to:
  /// **'You ran out of questions.\nThe suspect walked free this time...'**
  String get gameOverBody;

  /// No description provided for @truthRevealedTitle.
  ///
  /// In en, this message translates to:
  /// **'THE TRUTH'**
  String get truthRevealedTitle;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get scoreLabel;

  /// No description provided for @rankLabel.
  ///
  /// In en, this message translates to:
  /// **'DETECTIVE RANK'**
  String get rankLabel;

  /// No description provided for @rankRookie.
  ///
  /// In en, this message translates to:
  /// **'Rookie'**
  String get rankRookie;

  /// No description provided for @rankDetective.
  ///
  /// In en, this message translates to:
  /// **'Detective'**
  String get rankDetective;

  /// No description provided for @rankSenior.
  ///
  /// In en, this message translates to:
  /// **'Senior Detective'**
  String get rankSenior;

  /// No description provided for @rankChief.
  ///
  /// In en, this message translates to:
  /// **'Chief Inspector'**
  String get rankChief;

  /// No description provided for @rankLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get rankLegend;

  /// No description provided for @tutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get tutorialTitle;

  /// No description provided for @tutorialGoalText.
  ///
  /// In en, this message translates to:
  /// **'Raise the suspect\'s stress to make them confess.'**
  String get tutorialGoalText;

  /// No description provided for @tutorialLieText.
  ///
  /// In en, this message translates to:
  /// **'Long-press a suspect\'s message to check for lies. Catching lies increases stress!'**
  String get tutorialLieText;

  /// No description provided for @tutorialEvidenceText.
  ///
  /// In en, this message translates to:
  /// **'Present evidence to corner the suspect. Key evidence has bigger impact.'**
  String get tutorialEvidenceText;

  /// No description provided for @tutorialHintText.
  ///
  /// In en, this message translates to:
  /// **'Use hints to discover the suspect\'s weaknesses.'**
  String get tutorialHintText;

  /// No description provided for @tutorialWarningText.
  ///
  /// In en, this message translates to:
  /// **'Wrong accusations lower stress — be careful!'**
  String get tutorialWarningText;

  /// No description provided for @tutorialGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it, let\'s go!'**
  String get tutorialGotIt;

  /// No description provided for @lieMarker.
  ///
  /// In en, this message translates to:
  /// **'LIE'**
  String get lieMarker;

  /// No description provided for @truthMarker.
  ///
  /// In en, this message translates to:
  /// **'TRUTH'**
  String get truthMarker;

  /// No description provided for @caseCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get caseCompleted;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to Menu'**
  String get backToMenu;

  /// No description provided for @turnsLabel.
  ///
  /// In en, this message translates to:
  /// **'Turns'**
  String get turnsLabel;

  /// No description provided for @duoCases.
  ///
  /// In en, this message translates to:
  /// **'DUO INTERROGATION CASES'**
  String get duoCases;

  /// No description provided for @duoModeTitle.
  ///
  /// In en, this message translates to:
  /// **'DUO INTERROGATION'**
  String get duoModeTitle;

  /// No description provided for @duoModeTag.
  ///
  /// In en, this message translates to:
  /// **'Duo Mode • 2 Suspects + Witness'**
  String get duoModeTag;

  /// No description provided for @duoSuspects.
  ///
  /// In en, this message translates to:
  /// **'SUSPECTS'**
  String get duoSuspects;

  /// No description provided for @duoWitness.
  ///
  /// In en, this message translates to:
  /// **'Witness'**
  String get duoWitness;

  /// No description provided for @duoWitnessQuestions.
  ///
  /// In en, this message translates to:
  /// **'questions'**
  String get duoWitnessQuestions;

  /// No description provided for @duoWitnessQuestionsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} witness questions remaining'**
  String duoWitnessQuestionsLeft(int count);

  /// No description provided for @duoWitnessPrompt.
  ///
  /// In en, this message translates to:
  /// **'Ask the witness questions.\nLearn what they observed.'**
  String get duoWitnessPrompt;

  /// No description provided for @duoWitnessExhausted.
  ///
  /// In en, this message translates to:
  /// **'No more witness questions.'**
  String get duoWitnessExhausted;

  /// No description provided for @duoStartInvestigation.
  ///
  /// In en, this message translates to:
  /// **'START INVESTIGATION'**
  String get duoStartInvestigation;

  /// No description provided for @duoAccuseButton.
  ///
  /// In en, this message translates to:
  /// **'Accuse'**
  String get duoAccuseButton;

  /// No description provided for @duoAccuseTitle.
  ///
  /// In en, this message translates to:
  /// **'MAKE ACCUSATION'**
  String get duoAccuseTitle;

  /// No description provided for @duoAccuseBody.
  ///
  /// In en, this message translates to:
  /// **'Who do you think is the real culprit?\nBe careful, a wrong accusation loses the case!'**
  String get duoAccuseBody;

  /// No description provided for @duoCorrectAccusation.
  ///
  /// In en, this message translates to:
  /// **'CORRECT ACCUSATION!'**
  String get duoCorrectAccusation;

  /// No description provided for @duoWrongAccusation.
  ///
  /// In en, this message translates to:
  /// **'WRONG ACCUSATION!'**
  String get duoWrongAccusation;

  /// No description provided for @duoCorrectBody.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You found the real culprit.\nThe evidence and interrogations pointed to the right person.'**
  String get duoCorrectBody;

  /// No description provided for @duoWrongBody.
  ///
  /// In en, this message translates to:
  /// **'Unfortunately, you accused the wrong person.\nThe real culprit walked free...'**
  String get duoWrongBody;

  /// No description provided for @duoRealCulprit.
  ///
  /// In en, this message translates to:
  /// **'REAL CULPRIT'**
  String get duoRealCulprit;

  /// No description provided for @generateDuoCase.
  ///
  /// In en, this message translates to:
  /// **'Generate Duo Case'**
  String get generateDuoCase;

  /// No description provided for @generatingDuoCase.
  ///
  /// In en, this message translates to:
  /// **'AI is creating duo scenario...'**
  String get generatingDuoCase;

  /// No description provided for @aiDrivenDuoMystery.
  ///
  /// In en, this message translates to:
  /// **'AI-powered 2 suspects + witness'**
  String get aiDrivenDuoMystery;

  /// No description provided for @continueSoloGame.
  ///
  /// In en, this message translates to:
  /// **'Continue Interrogation'**
  String get continueSoloGame;

  /// No description provided for @continueSoloSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Resume where you left off'**
  String get continueSoloSubtitle;

  /// No description provided for @continueDuoGame.
  ///
  /// In en, this message translates to:
  /// **'Continue Duo Interrogation'**
  String get continueDuoGame;

  /// No description provided for @continueDuoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Resume your investigation'**
  String get continueDuoSubtitle;

  /// No description provided for @exitSaveOrAbandon.
  ///
  /// In en, this message translates to:
  /// **'Save your progress or abandon the game?'**
  String get exitSaveOrAbandon;

  /// No description provided for @exitSaveAndLeave.
  ///
  /// In en, this message translates to:
  /// **'Save & Exit'**
  String get exitSaveAndLeave;

  /// No description provided for @exitAbandon.
  ///
  /// In en, this message translates to:
  /// **'Abandon'**
  String get exitAbandon;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get settingsSound;

  /// No description provided for @settingsSoundOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsSoundOn;

  /// No description provided for @settingsSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsSoundOff;

  /// No description provided for @settingsLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegal;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get settingsVersion;

  /// No description provided for @settingsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get settingsContact;

  /// No description provided for @settingsContactSub.
  ///
  /// In en, this message translates to:
  /// **'Feedback and support'**
  String get settingsContactSub;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsOfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfServiceTitle;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Ad Preferences'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In en, this message translates to:
  /// **'We\'d like to show personalized ads for a better experience. Your data will only be used for ad personalization.'**
  String get consentBody;

  /// No description provided for @consentAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get consentAccept;

  /// No description provided for @consentDecline.
  ///
  /// In en, this message translates to:
  /// **'Continue Without Personalization'**
  String get consentDecline;

  /// No description provided for @shareResult.
  ///
  /// In en, this message translates to:
  /// **'Share Result'**
  String get shareResult;

  /// No description provided for @noInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'No Connection'**
  String get noInternetTitle;

  /// No description provided for @noInternetBody.
  ///
  /// In en, this message translates to:
  /// **'No internet connection found. AI-powered features require a connection.\n\nClassic cases can be played offline.'**
  String get noInternetBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Interrogate the Suspect'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Ask questions to raise the suspect\'s stress. When stress hits 100%, they confess!'**
  String get onboardingStep1Body;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Catch the Lies'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Long-press suspect messages to check for lies. Correct guesses increase stress!'**
  String get onboardingStep2Body;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Present Evidence'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Key evidence corners the suspect. But be careful: evidence can only be presented once!'**
  String get onboardingStep3Body;

  /// No description provided for @onboardingStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Use Hints'**
  String get onboardingStep4Title;

  /// No description provided for @onboardingStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Discover weak points. Watch a short ad for extra hints.'**
  String get onboardingStep4Body;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Go!'**
  String get onboardingStart;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @watchAdToPlay.
  ///
  /// In en, this message translates to:
  /// **'Watch Ad to Play'**
  String get watchAdToPlay;

  /// No description provided for @watchAdToPlayBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your free daily play.\n\nWatch an ad to earn a new game credit!'**
  String get watchAdToPlayBody;

  /// No description provided for @watchAdButton.
  ///
  /// In en, this message translates to:
  /// **'Watch Ad & Play'**
  String get watchAdButton;

  /// No description provided for @watchAdLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get watchAdLater;

  /// No description provided for @creditEarned.
  ///
  /// In en, this message translates to:
  /// **'You earned a play credit!'**
  String get creditEarned;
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
