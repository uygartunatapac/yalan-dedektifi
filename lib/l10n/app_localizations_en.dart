// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lie Detector';

  @override
  String get aiDrivenMystery => 'AI Driven Mystery';

  @override
  String get selectSuspect => 'Select a suspect to begin!';

  @override
  String get stressLevel => 'STRESS LEVEL';

  @override
  String get stressCalm => 'Calm';

  @override
  String get stressNervous => 'Nervous';

  @override
  String get stressStressed => 'Stressed';

  @override
  String get stressPanic => 'Panic!';

  @override
  String get stressConfession => '💥 CONFESSION!';

  @override
  String get accuseButton => 'Accuse!';

  @override
  String get hintButton => 'Get Hint';

  @override
  String get confessionTitle => '🚨 I CONFESS! 🚨';

  @override
  String get confessionBody =>
      'The suspect couldn\'t take it and confessed!\n\n\"Okay, okay... I\'ll tell everything.\nYes, I did it. I can\'t lie anymore...\"';

  @override
  String get caseSolved => 'CASE SOLVED!';

  @override
  String get newInterrogation => 'New Interrogation';

  @override
  String get startInterrogation =>
      'Start the interrogation!\nAsk the suspect your first question...';

  @override
  String get suspectThinking => 'Suspect is thinking...';

  @override
  String get typeYourQuestion => 'Type your question...';

  @override
  String get lieCaught => 'You Caught the Lie!';

  @override
  String get lieCaughtBody =>
      '🎯 Correct guess! That was a lie!\nThe suspect\'s stress level increases by +20...\nThey will start to panic even more!';

  @override
  String get wrongAccusation => 'Wrong Accusation!';

  @override
  String get wrongAccusationBody =>
      '❌ Wrong! The suspect was telling the truth this time.\nThe suspect gained confidence, stress -10.\nListen carefully!';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get useHint => 'Use Hint';

  @override
  String useHintBody(int count) {
    return '💡 One hint credit will be used.\n\nYou will learn the suspect\'s biggest weakness.\nRemaining credits: $count';
  }

  @override
  String get giveUp => 'Never mind';

  @override
  String get useHintAction => 'Use Hint';

  @override
  String get secretHint => 'SECRET HINT';

  @override
  String get gotItContinue => 'Got it, continue';

  @override
  String get hintOutTitle => 'Out of Hints!';

  @override
  String get hintOutBody =>
      '💡 Would you like to watch a short ad to get a hint?\n\nYou will earn 1 hint credit after watching.';

  @override
  String get noThanks => 'No, thanks';

  @override
  String get watchAd => 'Watch Ad';

  @override
  String get hintEarned => '🎁 You earned 1 hint credit!';

  @override
  String get adNotReady => '⏳ Ad is not ready yet. Try again in a minute.';

  @override
  String presentEvidence(String name) {
    return 'Present Evidence: $name';
  }

  @override
  String get evidencePresented => 'EVIDENCE PRESENTED';

  @override
  String get presentEvidenceAction => 'Present Evidence!';

  @override
  String get expressionNervous => 'Nervous';

  @override
  String get expressionAngry => 'Angry';

  @override
  String get expressionCalm => 'Calm';

  @override
  String get expressionScared => 'Scared';

  @override
  String get expressionConfident => 'Confident';

  @override
  String get expressionSad => 'Sad';

  @override
  String get expressionSurprised => 'Surprised';

  @override
  String get expressionThoughtful => 'Thoughtful';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyEasyMedium => 'Easy-Medium';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyVeryHard => 'Very Hard';

  @override
  String evidenceSubmitted(String name) {
    return '📎 Evidence presented: $name';
  }

  @override
  String get presented => '✓ Presented';

  @override
  String get initSound => 'Preparing sound system...';

  @override
  String get initAds => 'Starting ad service...';

  @override
  String get initGemini => 'Checking Gemini AI connection...';

  @override
  String get initGeminiConnected => 'Gemini AI connected ✓';

  @override
  String get initDemoMode => 'Demo mode active (Mock AI) ✓';

  @override
  String get initReady => 'Ready!';

  @override
  String get initializing => 'Initializing...';

  @override
  String get caseFileTitle => 'CASE FILE';

  @override
  String get caseFileSuspect => 'SUSPECT';

  @override
  String get caseFileIncidentDate => 'Incident Date';

  @override
  String get caseFileLocation => 'Location';

  @override
  String get caseFileVictim => 'Victim / Complainant';

  @override
  String get caseFileSummary => 'INVESTIGATION SUMMARY';

  @override
  String get caseFileEvidenceNotes => 'EVIDENCE NOTES';

  @override
  String get caseFileClassified => 'CLASSIFIED';

  @override
  String get caseFileStartInterrogation => 'START INTERROGATION';

  @override
  String get caseFileDifficulty => 'Difficulty';

  @override
  String get reportContent => 'Report Content';

  @override
  String get reportReasonInappropriate => 'Inappropriate or offensive content';

  @override
  String get reportReasonOffTopic => 'Off-topic / irrelevant response';

  @override
  String get reportReasonHarmful => 'Harmful or dangerous content';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportThankYou => 'Thank you for your report. We will review it.';

  @override
  String get reportDescription =>
      'If this AI-generated content is inappropriate, you can report it below.';

  @override
  String get detective => '🕵️ Detective';

  @override
  String get suspect => '😰 Suspect';

  @override
  String get evidenceLabel => 'EVIDENCE';

  @override
  String evidenceRemaining(int count) {
    return '$count remaining';
  }

  @override
  String get alreadyChecked => 'Already Checked';

  @override
  String get alreadyCheckedBody => 'You\'ve already checked this message.';

  @override
  String get errorOccurred => 'An error occurred. Please try again.';

  @override
  String get generateNewCase => 'Generate New Case';

  @override
  String get generatingCase => 'Creating a new case...';

  @override
  String get generateCaseError =>
      'Could not create a case. Check your connection.';

  @override
  String get classicCases => 'CLASSIC CASES';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get keyEvidence => 'Key Evidence';

  @override
  String get evidenceOneTimeWarning => 'Evidence can only be presented once!';

  @override
  String get exitConfirmTitle => 'Leave Interrogation?';

  @override
  String get exitConfirmBody => 'Your current progress will be lost.';

  @override
  String get exitConfirmLeave => 'Leave';

  @override
  String get exitConfirmStay => 'Stay';

  @override
  String get catchLieTutorial =>
      'Long press a suspect message to check for lies!';

  @override
  String get liesCaught => 'Lies caught';

  @override
  String get wrongAccusations => 'Wrong accusations';

  @override
  String get evidenceUsed => 'Evidence used';

  @override
  String get interrogationRoom => 'Interrogation Room';

  @override
  String turnsRemaining(int count) {
    return '$count left';
  }

  @override
  String get gameOverTitle => 'SUSPECT ESCAPED';

  @override
  String get gameOverBody =>
      'You ran out of questions.\nThe suspect walked free this time...';

  @override
  String get truthRevealedTitle => 'THE TRUTH';

  @override
  String get scoreLabel => 'SCORE';

  @override
  String get rankLabel => 'DETECTIVE RANK';

  @override
  String get rankRookie => 'Rookie';

  @override
  String get rankDetective => 'Detective';

  @override
  String get rankSenior => 'Senior Detective';

  @override
  String get rankChief => 'Chief Inspector';

  @override
  String get rankLegend => 'Legend';

  @override
  String get tutorialTitle => 'How to Play';

  @override
  String get tutorialGoalText =>
      'Raise the suspect\'s stress to make them confess.';

  @override
  String get tutorialLieText =>
      'Long-press a suspect\'s message to check for lies. Catching lies increases stress!';

  @override
  String get tutorialEvidenceText =>
      'Present evidence to corner the suspect. Key evidence has bigger impact.';

  @override
  String get tutorialHintText =>
      'Use hints to discover the suspect\'s weaknesses.';

  @override
  String get tutorialWarningText =>
      'Wrong accusations lower stress — be careful!';

  @override
  String get tutorialGotIt => 'Got it, let\'s go!';

  @override
  String get lieMarker => 'LIE';

  @override
  String get truthMarker => 'TRUTH';

  @override
  String get caseCompleted => 'Completed';

  @override
  String get newGame => 'New Game';

  @override
  String get backToMenu => 'Back to Menu';

  @override
  String get turnsLabel => 'Turns';

  @override
  String get duoCases => 'DUO INTERROGATION CASES';

  @override
  String get duoModeTitle => 'DUO INTERROGATION';

  @override
  String get duoModeTag => 'Duo Mode • 2 Suspects + Witness';

  @override
  String get duoSuspects => 'SUSPECTS';

  @override
  String get duoWitness => 'Witness';

  @override
  String get duoWitnessQuestions => 'questions';

  @override
  String duoWitnessQuestionsLeft(int count) {
    return '$count witness questions remaining';
  }

  @override
  String get duoWitnessPrompt =>
      'Ask the witness questions.\nLearn what they observed.';

  @override
  String get duoWitnessExhausted => 'No more witness questions.';

  @override
  String get duoStartInvestigation => 'START INVESTIGATION';

  @override
  String get duoAccuseButton => 'Accuse';

  @override
  String get duoAccuseTitle => 'MAKE ACCUSATION';

  @override
  String get duoAccuseBody =>
      'Who do you think is the real culprit?\nBe careful, a wrong accusation loses the case!';

  @override
  String get duoCorrectAccusation => 'CORRECT ACCUSATION!';

  @override
  String get duoWrongAccusation => 'WRONG ACCUSATION!';

  @override
  String get duoCorrectBody =>
      'Congratulations! You found the real culprit.\nThe evidence and interrogations pointed to the right person.';

  @override
  String get duoWrongBody =>
      'Unfortunately, you accused the wrong person.\nThe real culprit walked free...';

  @override
  String get duoRealCulprit => 'REAL CULPRIT';

  @override
  String get generateDuoCase => 'Generate Duo Case';

  @override
  String get generatingDuoCase => 'AI is creating duo scenario...';

  @override
  String get aiDrivenDuoMystery => 'AI-powered 2 suspects + witness';

  @override
  String get continueSoloGame => 'Continue Interrogation';

  @override
  String get continueSoloSubtitle => 'Resume where you left off';

  @override
  String get continueDuoGame => 'Continue Duo Interrogation';

  @override
  String get continueDuoSubtitle => 'Resume your investigation';

  @override
  String get exitSaveOrAbandon => 'Save your progress or abandon the game?';

  @override
  String get exitSaveAndLeave => 'Save & Exit';

  @override
  String get exitAbandon => 'Abandon';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsSound => 'Sound Effects';

  @override
  String get settingsSoundOn => 'On';

  @override
  String get settingsSoundOff => 'Off';

  @override
  String get settingsLegal => 'Legal';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'App Version';

  @override
  String get settingsContact => 'Contact';

  @override
  String get settingsContactSub => 'Feedback and support';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get termsOfServiceTitle => 'Terms of Service';

  @override
  String get consentTitle => 'Ad Preferences';

  @override
  String get consentBody =>
      'We\'d like to show personalized ads for a better experience. Your data will only be used for ad personalization.';

  @override
  String get consentAccept => 'Accept';

  @override
  String get consentDecline => 'Continue Without Personalization';

  @override
  String get shareResult => 'Share Result';

  @override
  String get noInternetTitle => 'No Connection';

  @override
  String get noInternetBody =>
      'No internet connection found. AI-powered features require a connection.\n\nClassic cases can be played offline.';

  @override
  String get retry => 'Retry';

  @override
  String get onboardingStep1Title => 'Interrogate the Suspect';

  @override
  String get onboardingStep1Body =>
      'Ask questions to raise the suspect\'s stress. When stress hits 100%, they confess!';

  @override
  String get onboardingStep2Title => 'Catch the Lies';

  @override
  String get onboardingStep2Body =>
      'Long-press suspect messages to check for lies. Correct guesses increase stress!';

  @override
  String get onboardingStep3Title => 'Present Evidence';

  @override
  String get onboardingStep3Body =>
      'Key evidence corners the suspect. But be careful: evidence can only be presented once!';

  @override
  String get onboardingStep4Title => 'Use Hints';

  @override
  String get onboardingStep4Body =>
      'Discover weak points. Watch a short ad for extra hints.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Let\'s Go!';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get watchAdToPlay => 'Watch Ad to Play';

  @override
  String get watchAdToPlayBody =>
      'You\'ve used your free daily play.\n\nWatch an ad to earn a new game credit!';

  @override
  String get watchAdButton => 'Watch Ad & Play';

  @override
  String get watchAdLater => 'Maybe Later';

  @override
  String get creditEarned => 'You earned a play credit!';
}
