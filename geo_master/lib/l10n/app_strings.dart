import '../enums/app_language.dart';
import '../enums/continent.dart';
import '../services/settings_service.dart';

class AppStrings {
  // Common
  final String tagline;
  final String welcomeTitle;
  final String welcomeSubtitle;

  // Home
  final String topicsHeader;
  final String flagsTitle;
  final String flagsDesc;
  final String capitalsTitle;
  final String capitalsDesc;
  final String neighboursTitle;
  final String neighboursDesc;
  final String continentsTitle;
  final String continentsDesc;
  final String usTitle;
  final String usDescription;
  final String usCapitalsTitle;
  final String usCapitalsDesc;
  final String mapGuessTitle;
  final String mapGuessDescription;
  final String phoneCodesTitle;
  final String phoneCodesDesc;

  // Quiz
  final String quizTitle;
  final String quizQuestion;
  final String capitalsQuestion;
  final String neighboursQuestion;
  final String usCapitalsQuestion;
  final String phoneCodesQuestion;
  final String score;
  final String next;
  final String seeResults;
  final String retry;
  final String doneTitle;
  final String scored;
  final String outOf;
  final String backHome;
  final String playAgain;
  final String yourMistakes;
  final String practiceMistakes;
  final String yourAnswer;
  final String correctAnswer;
  final String time;
  final String hideTimer;
  final String showTimer;

  // Accessibility
  final String language;
  final String lightTheme;
  final String profile;
  final String correct;
  final String incorrect;

  // End of a quiz
  final String perfectScore;
  final String continueButton;
  final String saveScoreTitle;
  final String skipForNow;
  final String scoreNotSaved;

  // Map quizzes
  final String giveUp;
  final String giveUpQuestion;
  final String giveUpWarning;
  final String leaveQuestion;
  final String leaveWarning;
  final String leave;
  final String keepPlaying;
  final String missed;
  final String smallCountry;
  final String zoomIn;
  final String zoomOut;
  final String resetMap;
  final String close;
  final String guessed;
  final String guessedAll;
  final String worldMap;
  final String countriesMissed;
  final String countryHint;
  final String countryName;
  final String countryExample;
  final String unknownCountry;
  final String submitAnswer;
  final String usMap;
  final String statesMissed;
  final String stateHint;
  final String stateName;
  final String stateExample;

  // Choice of a game
  final String continent;
  final String wholeWorld;
  final String questionCount;
  final String allQuestions;
  final String standardGame;
  final String practiceGame;
  final String play;
  final Map<Continent, String> continents;
  final String gameMode;
  final String modeChoose;
  final String modeType;
  final String modeMap;
  final String findCountry;
  final String findState;
  final String capitalName;
  final String unknownCapital;
  final String dontKnow;
  final String connectedAccounts;
  final String connectedAccountsHelp;
  final String connect;
  final String disconnect;
  final String disconnectQuestion;
  final String disconnectWarning;
  final String onlySignIn;
  final String accountConnected;
  final String linkUsed;
  final String linkEmailMismatch;
  final String linkFailed;
  final String signInAgain;
  final String verifyEmail;
  final String verifyEmailHelp;
  final String verificationCode;
  final String wrongCode;
  final String higherTitle;
  final String higherDesc;
  final String morePeople;
  final String moreLand;
  final String journeyTitle;
  final String journeyDesc;
  final String journeyGoal;
  final String journeyHelp;
  final String notNeighbours;
  final String goBack;
  final String steps;
  final String shortestRoute;
  final String mysteryTitle;
  final String mysteryDesc;
  final String nextClue;
  final String triesTitle;
  final String triesDesc;
  final String triesLeft;
  final String alreadyTried;
  final String population;
  final String area;
  final String languages;
  final String currency;
  final String neighbours;
  final String noNeighbours;
  final String capital;
  final String flag;
  final String distance;
  final String sharesBorder;
  final String yes;
  final String no;
  final String matchExact;
  final String matchPartial;
  final String matchNone;
  final String matchHigher;
  final String matchLower;
  final String directions;
  final String modeRandom;
  final String modeDaily;
  final String cardsTitle;
  final String cardsDesc;
  final String deckMap;
  final String showAnswer;
  final String knewIt;
  final String notYet;
  final String cardsDone;
  final String cardsFirstTry;
  final String cardsLater;
  final String notThisOne;

  // Sign-in
  final String signIn;
  final String signUp;
  final String signInTitle;
  final String signInSubtitle;
  final String signUpTitle;
  final String signUpSubtitle;
  final String email;
  final String password;
  final String signingIn;
  final String or;
  final String continueWith;
  final String noAccount;
  final String hasAccount;
  final String continueAsGuest;

  // Errors
  final String genericError;
  final String signInFailed;
  final String wrongCredentials;
  final String accountExists;
  final String passwordTooShort;
  final String invalidEmail;
  final String confirmEmail;
  final String webOnly;

  // Profile
  final String myProfile;
  final String signOut;
  final String explorer;
  final String bestScores;
  final String noScores;
  final String recentAttempts;
  final String noAttempts;

  // Leaderboard
  final String leaderboard;
  final String leaderboardEmpty;
  final String notOnLeaderboard;
  final String appearingAs;
  final String signInToJoin;
  final String joinLeaderboard;
  final String leaveLeaderboard;
  final String leaveLeaderboardWarning;
  final String publicName;
  final String publicNameHelp;
  final String nameTaken;
  final String nameRefused;
  final String rank;
  final String you;

  // Account
  final String showPassword;
  final String hidePassword;
  final String forgotPassword;
  final String resetSubtitle;
  final String sendLink;
  final String linkSent;
  final String linkExpired;
  final String newPassword;
  final String passwordChanged;
  final String save;
  final String cancel;
  final String playerName;
  final String changeName;
  final String nameEmpty;
  final String deleteAccount;
  final String deleteAccountWarning;
  final String accountDeleted;
  final String privacy;
  final String privacyAccountTitle;
  final String privacyAccount;
  final String privacyScoresTitle;
  final String privacyScores;
  final String privacyLeaderboardTitle;
  final String privacyLeaderboard;
  final String privacyDeviceTitle;
  final String privacyDevice;
  final String privacyServicesTitle;
  final String privacyServices;
  final String privacyDeleteTitle;
  final String privacyDelete;

  const AppStrings({
    required this.tagline,
    required this.welcomeTitle,
    required this.welcomeSubtitle,

    required this.topicsHeader,
    required this.flagsTitle,
    required this.flagsDesc,
    required this.capitalsTitle,
    required this.capitalsDesc,
    required this.neighboursTitle,
    required this.neighboursDesc,
    required this.continentsTitle,
    required this.continentsDesc,
    required this.usTitle,
    required this.usDescription,
    required this.usCapitalsTitle,
    required this.usCapitalsDesc,
    required this.mapGuessTitle,
    required this.mapGuessDescription,
    required this.phoneCodesTitle,
    required this.phoneCodesDesc,

    required this.quizTitle,
    required this.quizQuestion,
    required this.capitalsQuestion,
    required this.neighboursQuestion,
    required this.usCapitalsQuestion,
    required this.phoneCodesQuestion,
    required this.score,
    required this.next,
    required this.seeResults,
    required this.retry,
    required this.doneTitle,
    required this.scored,
    required this.outOf,
    required this.backHome,
    required this.playAgain,
    required this.yourMistakes,
    required this.practiceMistakes,
    required this.yourAnswer,
    required this.correctAnswer,
    required this.time,
    required this.hideTimer,
    required this.showTimer,

    required this.language,
    required this.lightTheme,
    required this.profile,
    required this.correct,
    required this.incorrect,

    required this.perfectScore,
    required this.continueButton,
    required this.saveScoreTitle,
    required this.skipForNow,
    required this.scoreNotSaved,

    required this.giveUp,
    required this.giveUpQuestion,
    required this.giveUpWarning,
    required this.leaveQuestion,
    required this.leaveWarning,
    required this.leave,
    required this.keepPlaying,
    required this.missed,
    required this.smallCountry,
    required this.zoomIn,
    required this.zoomOut,
    required this.resetMap,
    required this.close,
    required this.guessed,
    required this.guessedAll,
    required this.worldMap,
    required this.countriesMissed,
    required this.countryHint,
    required this.countryName,
    required this.countryExample,
    required this.unknownCountry,
    required this.submitAnswer,
    required this.usMap,
    required this.statesMissed,
    required this.stateHint,
    required this.stateName,
    required this.stateExample,
    required this.continent,
    required this.wholeWorld,
    required this.questionCount,
    required this.allQuestions,
    required this.standardGame,
    required this.practiceGame,
    required this.play,
    required this.continents,
    required this.gameMode,
    required this.modeChoose,
    required this.modeType,
    required this.modeMap,
    required this.findCountry,
    required this.findState,
    required this.capitalName,
    required this.unknownCapital,
    required this.dontKnow,
    required this.connectedAccounts,
    required this.connectedAccountsHelp,
    required this.connect,
    required this.disconnect,
    required this.disconnectQuestion,
    required this.disconnectWarning,
    required this.onlySignIn,
    required this.accountConnected,
    required this.linkUsed,
    required this.linkEmailMismatch,
    required this.linkFailed,
    required this.signInAgain,
    required this.verifyEmail,
    required this.verifyEmailHelp,
    required this.verificationCode,
    required this.wrongCode,
    required this.higherTitle,
    required this.higherDesc,
    required this.morePeople,
    required this.moreLand,
    required this.journeyTitle,
    required this.journeyDesc,
    required this.journeyGoal,
    required this.journeyHelp,
    required this.notNeighbours,
    required this.goBack,
    required this.steps,
    required this.shortestRoute,
    required this.mysteryTitle,
    required this.mysteryDesc,
    required this.nextClue,
    required this.triesTitle,
    required this.triesDesc,
    required this.triesLeft,
    required this.alreadyTried,
    required this.population,
    required this.area,
    required this.languages,
    required this.currency,
    required this.neighbours,
    required this.noNeighbours,
    required this.capital,
    required this.flag,
    required this.distance,
    required this.sharesBorder,
    required this.yes,
    required this.no,
    required this.matchExact,
    required this.matchPartial,
    required this.matchNone,
    required this.matchHigher,
    required this.matchLower,
    required this.directions,
    required this.modeRandom,
    required this.modeDaily,
    required this.cardsTitle,
    required this.cardsDesc,
    required this.deckMap,
    required this.showAnswer,
    required this.knewIt,
    required this.notYet,
    required this.cardsDone,
    required this.cardsFirstTry,
    required this.cardsLater,
    required this.notThisOne,

    required this.signIn,
    required this.signUp,
    required this.signInTitle,
    required this.signInSubtitle,
    required this.signUpTitle,
    required this.signUpSubtitle,
    required this.email,
    required this.password,
    required this.signingIn,
    required this.or,
    required this.continueWith,
    required this.noAccount,
    required this.hasAccount,
    required this.continueAsGuest,

    required this.genericError,
    required this.signInFailed,
    required this.wrongCredentials,
    required this.accountExists,
    required this.passwordTooShort,
    required this.invalidEmail,
    required this.confirmEmail,
    required this.webOnly,

    required this.myProfile,
    required this.signOut,
    required this.explorer,
    required this.bestScores,
    required this.noScores,
    required this.recentAttempts,
    required this.noAttempts,

    required this.leaderboard,
    required this.leaderboardEmpty,
    required this.notOnLeaderboard,
    required this.appearingAs,
    required this.signInToJoin,
    required this.joinLeaderboard,
    required this.leaveLeaderboard,
    required this.leaveLeaderboardWarning,
    required this.publicName,
    required this.publicNameHelp,
    required this.nameTaken,
    required this.nameRefused,
    required this.rank,
    required this.you,

    required this.showPassword,
    required this.hidePassword,
    required this.forgotPassword,
    required this.resetSubtitle,
    required this.sendLink,
    required this.linkSent,
    required this.linkExpired,
    required this.newPassword,
    required this.passwordChanged,
    required this.save,
    required this.cancel,
    required this.playerName,
    required this.changeName,
    required this.nameEmpty,
    required this.deleteAccount,
    required this.deleteAccountWarning,
    required this.accountDeleted,
    required this.privacy,
    required this.privacyAccountTitle,
    required this.privacyAccount,
    required this.privacyScoresTitle,
    required this.privacyScores,
    required this.privacyLeaderboardTitle,
    required this.privacyLeaderboard,
    required this.privacyDeviceTitle,
    required this.privacyDevice,
    required this.privacyServicesTitle,
    required this.privacyServices,
    required this.privacyDeleteTitle,
    required this.privacyDelete,
  });

  /// For the code that is not given a language.
  static AppStrings get current => AppStrings.of(SettingsService.language);

  factory AppStrings.of(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.french:
        return _fr;
      case AppLanguage.spanish:
        return _es;
      case AppLanguage.german:
        return _de;
      case AppLanguage.portuguese:
        return _pt;
      case AppLanguage.russian:
        return _ru;
      case AppLanguage.japanese:
        return _ja;
      case AppLanguage.english:
        return _en;
    }
  }

  static const _en = AppStrings(
    tagline: 'Explore the world, one quiz at a time.',
    welcomeTitle: 'Welcome, Explorer!',
    welcomeSubtitle: 'Start a topic below to begin your journey.',

    topicsHeader: 'Topics',
    flagsTitle: 'Flags of the World',
    flagsDesc: 'Can you match the flag to its country?',
    capitalsTitle: 'World Capitals',
    capitalsDesc: 'Test your knowledge of capital cities.',
    neighboursTitle: 'Neighbours',
    neighboursDesc: 'Find the country next door.',
    continentsTitle: 'Continents & Oceans',
    continentsDesc: 'Learn the major landmasses and seas.',
    usTitle: 'US States',
    usDescription: 'Find every state of the USA',
    usCapitalsTitle: 'US State Capitals',
    usCapitalsDesc: 'Match each state to its capital.',
    mapGuessTitle: 'Countries',
    mapGuessDescription: 'Find every country on the map',
    phoneCodesTitle: 'Phone Codes',
    phoneCodesDesc: 'Find the country behind each calling code.',

    quizTitle: 'Flags of the World',
    quizQuestion: 'Which country does this flag belong to?',
    capitalsQuestion: 'What is the capital of this country?',
    neighboursQuestion: 'Which of these countries shares a border with it?',
    usCapitalsQuestion: 'What is the capital of this state?',
    phoneCodesQuestion:
        'Click a country with this calling code, or type its name.',
    score: 'Score',
    next: 'Next →',
    seeResults: 'See Results',
    retry: 'Retry',
    doneTitle: 'Quiz Complete!',
    scored: 'You scored',
    outOf: 'out of',
    backHome: 'Back to Home',
    playAgain: 'Play Again',
    yourMistakes: 'Your mistakes',
    practiceMistakes: 'Practice my mistakes',
    yourAnswer: 'Your answer:',
    correctAnswer: 'Correct answer:',
    time: 'Time',
    hideTimer: 'Hide the timer',
    showTimer: 'Show the timer',

    language: 'Language',
    lightTheme: 'Light theme',
    profile: 'Profile',
    correct: 'Correct!',
    incorrect: 'Wrong. The answer was:',

    perfectScore: 'Perfect score!',
    continueButton: 'Continue',
    saveScoreTitle: 'Save your score?',
    skipForNow: 'Skip for now',
    scoreNotSaved:
        'Your score is not saved yet. It is kept on this device: try again now or later.',

    giveUp: 'Give Up',
    giveUpQuestion: 'Give up?',
    giveUpWarning:
        'The game will end and the map will show the answers you missed.',
    leaveQuestion: 'Leave the game?',
    leaveWarning: 'Your progress in this game will be lost.',
    leave: 'Leave',
    keepPlaying: 'Keep playing',
    missed: 'Missed',
    smallCountry: 'Small country',
    zoomIn: 'Zoom in',
    zoomOut: 'Zoom out',
    resetMap: 'Show the whole map',
    close: 'Close',
    guessed: 'Guessed',
    guessedAll: 'You guessed them all!',
    worldMap: 'World map',
    countriesMissed: 'Countries you missed',
    countryHint: 'Type the name of any country',
    countryName: 'Country name',
    countryExample: 'e.g. France',
    unknownCountry: 'No country found with this name.',
    submitAnswer: 'Submit the answer',
    usMap: 'Map of the US states',
    statesMissed: 'States you missed',
    stateHint: 'Type the name of any US state',
    stateName: 'State name',
    stateExample: 'e.g. California',

    continent: 'Continent',
    wholeWorld: 'Whole world',
    questionCount: 'Number of questions',
    allQuestions: 'All ({count})',
    standardGame: 'Standard game: you can save your score.',
    practiceGame: 'Practice game: your score is not saved.',
    play: 'Play',
    continents: {
      Continent.africa: 'Africa',
      Continent.antarctica: 'Antarctica',
      Continent.asia: 'Asia',
      Continent.europe: 'Europe',
      Continent.northAmerica: 'North America',
      Continent.oceania: 'Oceania',
      Continent.southAmerica: 'South America',
    },
    gameMode: 'Mode',
    modeChoose: 'Choose the answer',
    modeType: 'Type the name',
    modeMap: 'Click on the map',
    findCountry: 'Click this country on the map.',
    findState: 'Click this state on the map.',
    capitalName: 'Capital name',
    unknownCapital: 'No capital found with this name. Check the spelling.',
    dontKnow: 'I don\'t know',
    connectedAccounts: 'Connected accounts',
    connectedAccountsHelp:
        'Connect an account to sign in with it too. You keep the same profile and scores.',
    connect: 'Connect',
    disconnect: 'Disconnect',
    disconnectQuestion: 'Disconnect {name}?',
    disconnectWarning:
        'You will no longer be able to sign in with {name}. Your profile and scores stay.',
    onlySignIn: 'Your only way to sign in',
    accountConnected: '{name} is now connected.',
    linkUsed:
        'This {name} account already belongs to another GeoMaster account.',
    linkEmailMismatch:
        '{name} was not connected: it must use the same email as your GeoMaster account.',
    linkFailed: '{name} was not connected. Please try again.',
    signInAgain: 'For your security, sign out, sign in again, then retry.',
    verifyEmail: 'Confirm your email',
    verifyEmailHelp:
        'Before you connect another account, enter the code sent to {email}.',
    verificationCode: 'Code',
    wrongCode:
        'This code is wrong or too old. Close this window to get a new one.',
    higherTitle: 'Higher or Lower',
    higherDesc:
        'Which country has more people, or more land? One mistake ends the game.',
    morePeople: 'Which country has more people?',
    moreLand: 'Which country is larger?',
    journeyTitle: 'Border Journey',
    journeyDesc: 'Go from one country to another, one neighbour at a time.',
    journeyGoal: 'From {a} to {b}',
    journeyHelp: 'Name a country that borders {name}.',
    notNeighbours: '{a} and {b} have no common border.',
    goBack: 'Go back one country',
    steps: 'Steps: {n}',
    shortestRoute: 'A shortest route:',
    mysteryTitle: 'Mystery Country',
    mysteryDesc: 'Guess the country with as few clues as possible.',
    nextClue: 'Next clue',
    triesTitle: 'Country in 7 Tries',
    triesDesc:
        'Guess a country and see what it has in common with the secret one.',
    triesLeft: 'Tries left: {n}',
    alreadyTried: 'You already tried this country.',
    population: 'Population',
    area: 'Area',
    languages: 'Languages',
    currency: 'Currency',
    neighbours: 'Neighbours',
    noNeighbours: 'None',
    capital: 'Capital',
    flag: 'Flag',
    distance: 'Distance',
    sharesBorder: 'Common border',
    yes: 'Yes',
    no: 'No',
    matchExact: 'the same',
    matchPartial: 'partly the same',
    matchNone: 'different',
    matchHigher: 'the secret country has more',
    matchLower: 'the secret country has less',
    directions:
        'north,north-east,east,south-east,south,south-west,west,north-west',
    modeRandom: 'Random countries',
    modeDaily: 'Country of the day',
    cardsTitle: 'Flashcards',
    cardsDesc: 'Learn at your own pace: the cards you miss come back sooner.',
    deckMap: 'Place on the map',
    showAnswer: 'Show the answer',
    knewIt: 'I knew it',
    notYet: 'Not yet',
    cardsDone: 'Well done! You know all these cards.',
    cardsFirstTry: 'Known the first time: {n} of {total}',
    cardsLater:
        'The cards you missed come back tomorrow, the others later. Your progress stays on this device.',
    notThisOne: 'It is not {name}.',

    signIn: 'Sign In',
    signUp: 'Sign Up',
    signInTitle: 'Welcome back',
    signInSubtitle: 'Sign in to save your scores.',
    signUpTitle: 'Create account',
    signUpSubtitle: 'Sign up to track your progress.',
    email: 'Email',
    password: 'Password',
    signingIn: 'Signing in',
    or: 'or',
    continueWith: 'Continue with {name}',
    noAccount: 'Don\'t have an account?',
    hasAccount: 'Already have one?',
    continueAsGuest: 'Continue as guest',

    genericError: 'Something went wrong. Check your connection and try again.',
    signInFailed: 'Sign-in failed. Please try again.',
    wrongCredentials: 'Wrong email or password.',
    accountExists:
        'An account with this email already exists. Sign in instead.',
    passwordTooShort: 'This password is too short. Choose a longer one.',
    invalidEmail: 'This email address is not valid.',
    confirmEmail: 'Check your email to confirm your account, then sign in.',
    webOnly:
        'This sign-in method is only available in the web version for now.',

    myProfile: 'My Profile',
    signOut: 'Sign out',
    explorer: 'Explorer',
    bestScores: 'Best Scores',
    noScores: 'No scores yet. Complete a quiz first!',
    recentAttempts: 'Recent Attempts',
    noAttempts: 'No attempts yet.',

    leaderboard: 'Leaderboard',
    leaderboardEmpty: 'No one is on this leaderboard yet.',
    notOnLeaderboard: 'You are not on the leaderboard.',
    appearingAs: 'Your public name: {name}',
    signInToJoin: 'Sign in if you want to appear on the leaderboard.',
    joinLeaderboard: 'Join the leaderboard',
    leaveLeaderboard: 'Leave the leaderboard',
    leaveLeaderboardWarning:
        'Your name and your scores will disappear from the leaderboard right away. Your scores stay on your profile.',
    publicName: 'Public name',
    publicNameHelp:
        'Everyone will see this name, with your best score of each quiz, its time and its date. Do not use your full name. You can leave at any time.',
    nameTaken: 'This name is already taken. Choose another one.',
    nameRefused:
        'This name can\'t be used. Choose 1 to 30 characters, without @ or invisible characters.',
    rank: 'Rank',
    you: 'You',

    showPassword: 'Show the password',
    hidePassword: 'Hide the password',
    forgotPassword: 'Forgot password?',
    resetSubtitle: 'Enter your email to get a link and choose a new password.',
    sendLink: 'Send the link',
    linkSent:
        'If an account uses this email, a link is on its way. It works once, for one hour.',
    linkExpired: 'This link no longer works. Ask for a new one.',
    newPassword: 'New password',
    passwordChanged:
        'Your password has been changed. You can now sign in with it.',
    save: 'Save',
    cancel: 'Cancel',
    playerName: 'Player name',
    changeName: 'Change your name',
    nameEmpty: 'Enter a name.',
    deleteAccount: 'Delete my account',
    deleteAccountWarning:
        'Your account, your name and all your scores will be deleted for good. You can\'t undo this.',
    accountDeleted: 'Your account has been deleted.',
    privacy: 'Privacy',
    privacyAccountTitle: 'Your account',
    privacyAccount:
        'You can play without an account. If you create one, GeoMaster stores your email, your player name and a protected (hashed) version of your password. Your first player name is the start of your email, and you can change it on your profile.\n\nIf you sign in with Google, GitHub or Discord, GeoMaster stores the name, the email, the link to the picture and the access keys that they send, and no password.\n\nEach time you sign in, the date, your IP address and your browser are stored too. All this is only used to sign you in and protect your account.',
    privacyScoresTitle: 'Your scores',
    privacyScores:
        'When you finish a quiz while signed in, the quiz, your score, your time and the date are stored to show them on your profile. Scores of guests are not stored.',
    privacyLeaderboardTitle: 'The leaderboard',
    privacyLeaderboard:
        'You are not on the leaderboard unless you join it and choose a public name. Then everyone, even without an account, can see that name with your best score of each quiz, its time and its date. Your email and your player name are never shown there.\n\nTo leave, open the leaderboard and choose "Leave the leaderboard". Your public name is deleted and you disappear from it right away.',
    privacyDeviceTitle: 'On your device',
    privacyDevice:
        'Your browser keeps your sign-in, your language, your theme, whether you hide the timer, a copy of the quiz data, your progress in the flashcards and the scores that are not saved yet. GeoMaster has no ads and no tracking tools.',
    privacyServicesTitle: 'Where the data is',
    privacyServices:
        'Accounts and scores are in a Neon database in Frankfurt, Germany. Neon also sends the password emails. Vercel hosts the site, flagcdn.com provides the flags, and Google provides the fonts and a part of the app. Like any site, these services see your IP address.',
    privacyDeleteTitle: 'Delete your data',
    privacyDelete:
        'Sign in, open your profile and choose "Delete my account". Your account, your sign-ins, your scores and your public name are deleted right away. A copy can stay in the database backups for a limited time.',
  );

  static const _fr = AppStrings(
    tagline: 'Explore le monde, un quiz à la fois.',
    welcomeTitle: 'Bienvenue, Explorateur !',
    welcomeSubtitle: 'Commence un sujet ci-dessous pour partir à l\'aventure.',

    topicsHeader: 'Sujets',
    flagsTitle: 'Drapeaux du Monde',
    flagsDesc: 'Sauras-tu associer le drapeau à son pays ?',
    capitalsTitle: 'Capitales du Monde',
    capitalsDesc: 'Teste tes connaissances sur les capitales.',
    neighboursTitle: 'Pays voisins',
    neighboursDesc: 'Retrouve les pays qui ont une frontière commune.',
    continentsTitle: 'Continents & Océans',
    continentsDesc: 'Apprends les grandes terres et les mers.',
    usTitle: 'États des États-Unis',
    usDescription: 'Trouve tous les États des États-Unis',
    usCapitalsTitle: 'Capitales des États américains',
    usCapitalsDesc: 'Associe chaque État à sa capitale.',
    mapGuessTitle: 'Pays du monde',
    mapGuessDescription: 'Trouve tous les pays sur la carte',
    phoneCodesTitle: 'Indicatifs téléphoniques',
    phoneCodesDesc: 'Trouve le pays qui se cache derrière chaque indicatif.',

    quizTitle: 'Drapeaux du Monde',
    quizQuestion: 'À quel pays appartient ce drapeau ?',
    capitalsQuestion: 'Quelle est la capitale de ce pays ?',
    neighboursQuestion: 'Lequel de ces pays a une frontière commune avec lui ?',
    usCapitalsQuestion: 'Quelle est la capitale de cet État ?',
    phoneCodesQuestion:
        'Clique sur un pays qui a cet indicatif, ou écris son nom.',
    score: 'Score',
    next: 'Suivant →',
    seeResults: 'Voir les résultats',
    retry: 'Réessayer',
    doneTitle: 'Quiz terminé !',
    scored: 'Tu as obtenu',
    outOf: 'sur',
    backHome: 'Retour à l\'accueil',
    playAgain: 'Rejouer',
    yourMistakes: 'Tes erreurs',
    practiceMistakes: 'Réviser mes erreurs',
    yourAnswer: 'Ta réponse :',
    correctAnswer: 'Bonne réponse :',
    time: 'Temps',
    hideTimer: 'Masquer le chronomètre',
    showTimer: 'Afficher le chronomètre',

    language: 'Langue',
    lightTheme: 'Thème clair',
    profile: 'Profil',
    correct: 'Bonne réponse !',
    incorrect: 'Mauvaise réponse. Il fallait choisir :',

    perfectScore: 'Score parfait !',
    continueButton: 'Continuer',
    saveScoreTitle: 'Enregistrer ton score ?',
    skipForNow: 'Plus tard',
    scoreNotSaved:
        'Ton score n\'est pas encore enregistré. Il est gardé sur cet appareil : réessaie maintenant ou plus tard.',

    giveUp: 'Abandonner',
    giveUpQuestion: 'Abandonner la partie ?',
    giveUpWarning:
        'La partie s\'arrêtera et la carte montrera les réponses manquées.',
    leaveQuestion: 'Quitter la partie ?',
    leaveWarning: 'Ta progression dans cette partie sera perdue.',
    leave: 'Quitter',
    keepPlaying: 'Continuer à jouer',
    missed: 'Manqués',
    smallCountry: 'Petit pays',
    zoomIn: 'Zoom avant',
    zoomOut: 'Zoom arrière',
    resetMap: 'Afficher toute la carte',
    close: 'Fermer',
    guessed: 'Trouvés',
    guessedAll: 'Tu les as tous trouvés !',
    worldMap: 'Carte du monde',
    countriesMissed: 'Pays manqués',
    countryHint: 'Écris le nom de n\'importe quel pays',
    countryName: 'Nom du pays',
    countryExample: 'par ex. France',
    unknownCountry: 'Aucun pays trouvé avec ce nom.',
    submitAnswer: 'Valider la réponse',
    usMap: 'Carte des États des États-Unis',
    statesMissed: 'États manqués',
    stateHint: 'Écris en anglais le nom de n\'importe quel État américain',
    stateName: 'Nom de l\'État',
    stateExample: 'par ex. California',

    continent: 'Continent',
    wholeWorld: 'Monde entier',
    questionCount: 'Nombre de questions',
    allQuestions: 'Toutes ({count})',
    standardGame: 'Partie classique : tu peux enregistrer ton score.',
    practiceGame: 'Partie d\'entraînement : ton score n\'est pas enregistré.',
    play: 'Jouer',
    continents: {
      Continent.africa: 'Afrique',
      Continent.antarctica: 'Antarctique',
      Continent.asia: 'Asie',
      Continent.europe: 'Europe',
      Continent.northAmerica: 'Amérique du Nord',
      Continent.oceania: 'Océanie',
      Continent.southAmerica: 'Amérique du Sud',
    },
    gameMode: 'Mode',
    modeChoose: 'Choisir la réponse',
    modeType: 'Écrire le nom',
    modeMap: 'Cliquer sur la carte',
    findCountry: 'Clique sur ce pays sur la carte.',
    findState: 'Clique sur cet État sur la carte.',
    capitalName: 'Nom de la capitale',
    unknownCapital:
        'Aucune capitale trouvée avec ce nom. Vérifie l\'orthographe.',
    dontKnow: 'Je ne sais pas',
    connectedAccounts: 'Comptes connectés',
    connectedAccountsHelp:
        'Connecte un compte pour pouvoir aussi te connecter avec lui. Tu gardes le même profil et les mêmes scores.',
    connect: 'Connecter',
    disconnect: 'Déconnecter',
    disconnectQuestion: 'Déconnecter {name} ?',
    disconnectWarning:
        'Tu ne pourras plus te connecter avec {name}. Ton profil et tes scores restent.',
    onlySignIn: 'Ton seul moyen de connexion',
    accountConnected: '{name} est maintenant connecté.',
    linkUsed: 'Ce compte {name} appartient déjà à un autre compte GeoMaster.',
    linkEmailMismatch:
        '{name} n\'a pas été connecté : il doit utiliser le même e-mail que ton compte GeoMaster.',
    linkFailed: '{name} n\'a pas été connecté. Réessaie.',
    signInAgain:
        'Pour ta sécurité, déconnecte-toi, reconnecte-toi, puis réessaie.',
    verifyEmail: 'Confirme ton e-mail',
    verifyEmailHelp:
        'Avant de connecter un autre compte, saisis le code envoyé à {email}.',
    verificationCode: 'Code',
    wrongCode:
        'Ce code est incorrect ou trop ancien. Ferme cette fenêtre pour en recevoir un nouveau.',
    higherTitle: 'Plus ou moins',
    higherDesc:
        'Quel pays est le plus peuplé, ou le plus grand ? Une erreur et c\'est fini.',
    morePeople: 'Quel pays a le plus d\'habitants ?',
    moreLand: 'Quel pays est le plus grand ?',
    journeyTitle: 'Voyage aux frontières',
    journeyDesc: 'Va d\'un pays à un autre, de voisin en voisin.',
    journeyGoal: '{a} → {b}',
    journeyHelp: 'Tu es ici : {name}. Nomme un pays voisin.',
    notNeighbours: '{a} et {b} n\'ont pas de frontière commune.',
    goBack: 'Revenir au pays précédent',
    steps: 'Étapes : {n}',
    shortestRoute: 'Un chemin le plus court :',
    mysteryTitle: 'Pays mystère',
    mysteryDesc: 'Devine le pays avec le moins d\'indices possible.',
    nextClue: 'Indice suivant',
    triesTitle: 'Un pays en 7 essais',
    triesDesc:
        'Propose un pays et découvre ce qu\'il a en commun avec le pays secret.',
    triesLeft: 'Essais restants : {n}',
    alreadyTried: 'Tu as déjà essayé ce pays.',
    population: 'Population',
    area: 'Superficie',
    languages: 'Langues',
    currency: 'Monnaie',
    neighbours: 'Voisins',
    noNeighbours: 'Aucun',
    capital: 'Capitale',
    flag: 'Drapeau',
    distance: 'Distance',
    sharesBorder: 'Frontière commune',
    yes: 'Oui',
    no: 'Non',
    matchExact: 'identique',
    matchPartial: 'en partie identique',
    matchNone: 'différent',
    matchHigher: 'le pays secret a plus',
    matchLower: 'le pays secret a moins',
    directions: 'nord,nord-est,est,sud-est,sud,sud-ouest,ouest,nord-ouest',
    modeRandom: 'Pays au hasard',
    modeDaily: 'Pays du jour',
    cardsTitle: 'Cartes mémoire',
    cardsDesc:
        'Apprends à ton rythme : les cartes ratées reviennent plus vite.',
    deckMap: 'Place sur la carte',
    showAnswer: 'Voir la réponse',
    knewIt: 'Je le savais',
    notYet: 'Pas encore',
    cardsDone: 'Bravo ! Tu connais toutes ces cartes.',
    cardsFirstTry: 'Connues du premier coup : {n} sur {total}',
    cardsLater:
        'Les cartes ratées reviennent demain, les autres plus tard. Ta progression reste sur cet appareil.',
    notThisOne: 'Ce n\'est pas {name}.',

    signIn: 'Se connecter',
    signUp: 'S\'inscrire',
    signInTitle: 'Bon retour !',
    signInSubtitle: 'Connecte-toi pour enregistrer tes scores.',
    signUpTitle: 'Créer un compte',
    signUpSubtitle: 'Inscris-toi pour suivre ta progression.',
    email: 'E-mail',
    password: 'Mot de passe',
    signingIn: 'Connexion en cours',
    or: 'ou',
    continueWith: 'Continuer avec {name}',
    noAccount: 'Pas encore de compte ?',
    hasAccount: 'Déjà un compte ?',
    continueAsGuest: 'Continuer en tant qu\'invité',

    genericError: 'Un problème est survenu. Vérifie ta connexion et réessaie.',
    signInFailed: 'La connexion a échoué. Réessaie.',
    wrongCredentials: 'E-mail ou mot de passe incorrect.',
    accountExists:
        'Un compte existe déjà avec cet e-mail. Connecte-toi plutôt.',
    passwordTooShort:
        'Ce mot de passe est trop court. Choisis-en un plus long.',
    invalidEmail: 'Cette adresse e-mail n\'est pas valide.',
    confirmEmail:
        'Consulte tes e-mails pour confirmer ton compte, puis connecte-toi.',
    webOnly:
        'Ce mode de connexion n\'est disponible que dans la version web pour le moment.',

    myProfile: 'Mon profil',
    signOut: 'Se déconnecter',
    explorer: 'Explorateur',
    bestScores: 'Meilleurs scores',
    noScores: 'Pas encore de score. Termine d\'abord un quiz !',
    recentAttempts: 'Tentatives récentes',
    noAttempts: 'Aucune tentative pour l\'instant.',

    leaderboard: 'Classement',
    leaderboardEmpty: 'Personne n\'est encore dans ce classement.',
    notOnLeaderboard: 'Tu n\'es pas dans le classement.',
    appearingAs: 'Ton nom public : {name}',
    signInToJoin: 'Connecte-toi si tu veux apparaître dans le classement.',
    joinLeaderboard: 'Rejoindre le classement',
    leaveLeaderboard: 'Quitter le classement',
    leaveLeaderboardWarning:
        'Ton nom et tes scores disparaîtront tout de suite du classement. Tes scores restent sur ton profil.',
    publicName: 'Nom public',
    publicNameHelp:
        'Tout le monde verra ce nom, avec ton meilleur score à chaque quiz, son temps et sa date. N\'utilise pas ton nom complet. Tu peux quitter le classement à tout moment.',
    nameTaken: 'Ce nom est déjà pris. Choisis-en un autre.',
    nameRefused:
        'Ce nom ne peut pas être utilisé. Choisis de 1 à 30 caractères, sans @ ni caractères invisibles.',
    rank: 'Rang',
    you: 'Toi',

    showPassword: 'Afficher le mot de passe',
    hidePassword: 'Masquer le mot de passe',
    forgotPassword: 'Mot de passe oublié ?',
    resetSubtitle:
        'Entre ton e-mail pour recevoir un lien et choisir un nouveau mot de passe.',
    sendLink: 'Envoyer le lien',
    linkSent:
        'Si un compte utilise cet e-mail, un lien est en route. Il marche une seule fois, pendant une heure.',
    linkExpired: 'Ce lien ne marche plus. Demandes-en un nouveau.',
    newPassword: 'Nouveau mot de passe',
    passwordChanged:
        'Ton mot de passe a été changé. Tu peux maintenant te connecter avec.',
    save: 'Enregistrer',
    cancel: 'Annuler',
    playerName: 'Nom de joueur',
    changeName: 'Changer ton nom',
    nameEmpty: 'Entre un nom.',
    deleteAccount: 'Supprimer mon compte',
    deleteAccountWarning:
        'Ton compte, ton nom et tous tes scores seront supprimés pour toujours. Tu ne pourras pas revenir en arrière.',
    accountDeleted: 'Ton compte a été supprimé.',
    privacy: 'Confidentialité',
    privacyAccountTitle: 'Ton compte',
    privacyAccount:
        'Tu peux jouer sans compte. Si tu en crées un, GeoMaster enregistre ton e-mail, ton nom de joueur et une version protégée (hachée) de ton mot de passe. Ton premier nom de joueur est le début de ton e-mail, et tu peux le changer sur ton profil.\n\nSi tu te connectes avec Google, GitHub ou Discord, GeoMaster enregistre le nom, l\'e-mail, le lien de la photo et les clés d\'accès qu\'ils envoient, et aucun mot de passe.\n\nÀ chaque connexion, la date, ton adresse IP et ton navigateur sont aussi enregistrés. Tout cela sert seulement à te connecter et à protéger ton compte.',
    privacyScoresTitle: 'Tes scores',
    privacyScores:
        'Quand tu finis un quiz en étant connecté, le quiz, ton score, ton temps et la date sont enregistrés pour les afficher sur ton profil. Les scores des invités ne sont pas enregistrés.',
    privacyLeaderboardTitle: 'Le classement',
    privacyLeaderboard:
        'Tu n\'es pas dans le classement, sauf si tu le rejoins et choisis un nom public. Tout le monde, même sans compte, peut alors voir ce nom avec ton meilleur score à chaque quiz, son temps et sa date. Ton e-mail et ton nom de joueur n\'y sont jamais affichés.\n\nPour le quitter, ouvre le classement et choisis « Quitter le classement ». Ton nom public est supprimé et tu disparais tout de suite du classement.',
    privacyDeviceTitle: 'Sur ton appareil',
    privacyDevice:
        'Ton navigateur garde ta connexion, ta langue, ton thème, ton choix d\'afficher ou non le chronomètre, une copie des données des quiz, ta progression dans les cartes mémoire et les scores pas encore enregistrés. GeoMaster n\'a ni publicité ni outil de suivi.',
    privacyServicesTitle: 'Où sont les données',
    privacyServices:
        'Les comptes et les scores sont dans une base de données Neon à Francfort, en Allemagne. Neon envoie aussi les e-mails de mot de passe. Vercel héberge le site, flagcdn.com fournit les drapeaux, et Google fournit les polices et une partie de l\'application. Comme pour tout site, ces services voient ton adresse IP.',
    privacyDeleteTitle: 'Supprimer tes données',
    privacyDelete:
        'Connecte-toi, ouvre ton profil et choisis « Supprimer mon compte ». Ton compte, tes connexions, tes scores et ton nom public sont supprimés tout de suite. Une copie peut rester dans les sauvegardes de la base de données pendant un temps limité.',
  );

  static const _es = AppStrings(
    tagline: 'Explora el mundo, un quiz a la vez.',
    welcomeTitle: '¡Bienvenido, Explorador!',
    welcomeSubtitle: 'Empieza un tema abajo para comenzar tu viaje.',

    topicsHeader: 'Temas',
    flagsTitle: 'Banderas del Mundo',
    flagsDesc: '¿Puedes asociar la bandera con su país?',
    capitalsTitle: 'Capitales del Mundo',
    capitalsDesc: 'Pon a prueba tu conocimiento de capitales.',
    neighboursTitle: 'Países vecinos',
    neighboursDesc: 'Encuentra los países que comparten frontera.',
    continentsTitle: 'Continentes y Océanos',
    continentsDesc: 'Aprende las grandes masas terrestres y mares.',
    usTitle: 'Estados de EE. UU.',
    usDescription: 'Encuentra todos los estados de EE. UU.',
    usCapitalsTitle: 'Capitales de los estados de EE. UU.',
    usCapitalsDesc: 'Asocia cada estado con su capital.',
    mapGuessTitle: 'Países',
    mapGuessDescription: 'Encuentra todos los países en el mapa',
    phoneCodesTitle: 'Prefijos telefónicos',
    phoneCodesDesc: 'Encuentra el país de cada prefijo.',

    quizTitle: 'Banderas del Mundo',
    quizQuestion: '¿A qué país pertenece esta bandera?',
    capitalsQuestion: '¿Cuál es la capital de este país?',
    neighboursQuestion: '¿Cuál de estos países comparte frontera con él?',
    usCapitalsQuestion: '¿Cuál es la capital de este estado?',
    phoneCodesQuestion:
        'Haz clic en un país con este prefijo o escribe su nombre.',
    score: 'Puntuación',
    next: 'Siguiente →',
    seeResults: 'Ver resultados',
    retry: 'Reintentar',
    doneTitle: '¡Quiz completo!',
    scored: 'Obtuviste',
    outOf: 'de',
    backHome: 'Volver al inicio',
    playAgain: 'Jugar de nuevo',
    yourMistakes: 'Tus errores',
    practiceMistakes: 'Practicar mis errores',
    yourAnswer: 'Tu respuesta:',
    correctAnswer: 'Respuesta correcta:',
    time: 'Tiempo',
    hideTimer: 'Ocultar el cronómetro',
    showTimer: 'Mostrar el cronómetro',

    language: 'Idioma',
    lightTheme: 'Tema claro',
    profile: 'Perfil',
    correct: '¡Correcto!',
    incorrect: 'Incorrecto. La respuesta era:',

    perfectScore: '¡Puntuación perfecta!',
    continueButton: 'Continuar',
    saveScoreTitle: '¿Guardar tu puntuación?',
    skipForNow: 'Ahora no',
    scoreNotSaved:
        'Tu puntuación aún no está guardada. Se conserva en este dispositivo: inténtalo de nuevo ahora o más tarde.',

    giveUp: 'Rendirse',
    giveUpQuestion: '¿Rendirte?',
    giveUpWarning:
        'La partida terminará y el mapa mostrará las respuestas que te faltaron.',
    leaveQuestion: '¿Salir de la partida?',
    leaveWarning: 'Perderás tu progreso en esta partida.',
    leave: 'Salir',
    keepPlaying: 'Seguir jugando',
    missed: 'Sin acertar',
    smallCountry: 'País pequeño',
    zoomIn: 'Acercar',
    zoomOut: 'Alejar',
    resetMap: 'Ver todo el mapa',
    close: 'Cerrar',
    guessed: 'Acertados',
    guessedAll: '¡Los acertaste todos!',
    worldMap: 'Mapa del mundo',
    countriesMissed: 'Países que te faltaron',
    countryHint: 'Escribe el nombre de cualquier país',
    countryName: 'Nombre del país',
    countryExample: 'p. ej. Francia',
    unknownCountry: 'No se encontró ningún país con ese nombre.',
    submitAnswer: 'Enviar la respuesta',
    usMap: 'Mapa de los estados de EE. UU.',
    statesMissed: 'Estados que te faltaron',
    stateHint: 'Escribe en inglés el nombre de cualquier estado de EE. UU.',
    stateName: 'Nombre del estado',
    stateExample: 'p. ej. California',

    continent: 'Continente',
    wholeWorld: 'Todo el mundo',
    questionCount: 'Número de preguntas',
    allQuestions: 'Todas ({count})',
    standardGame: 'Partida clásica: puedes guardar tu puntuación.',
    practiceGame: 'Partida de práctica: tu puntuación no se guarda.',
    play: 'Jugar',
    continents: {
      Continent.africa: 'África',
      Continent.antarctica: 'Antártida',
      Continent.asia: 'Asia',
      Continent.europe: 'Europa',
      Continent.northAmerica: 'América del Norte',
      Continent.oceania: 'Oceanía',
      Continent.southAmerica: 'América del Sur',
    },
    gameMode: 'Modo',
    modeChoose: 'Elegir la respuesta',
    modeType: 'Escribir el nombre',
    modeMap: 'Hacer clic en el mapa',
    findCountry: 'Haz clic en este país en el mapa.',
    findState: 'Haz clic en este estado en el mapa.',
    capitalName: 'Nombre de la capital',
    unknownCapital:
        'No hay ninguna capital con este nombre. Revisa la ortografía.',
    dontKnow: 'No lo sé',
    connectedAccounts: 'Cuentas conectadas',
    connectedAccountsHelp:
        'Conecta una cuenta para iniciar sesión también con ella. Conservas el mismo perfil y las mismas puntuaciones.',
    connect: 'Conectar',
    disconnect: 'Desconectar',
    disconnectQuestion: '¿Desconectar {name}?',
    disconnectWarning:
        'Ya no podrás iniciar sesión con {name}. Tu perfil y tus puntuaciones se conservan.',
    onlySignIn: 'Tu única forma de iniciar sesión',
    accountConnected: '{name} ya está conectado.',
    linkUsed: 'Esta cuenta de {name} ya pertenece a otra cuenta de GeoMaster.',
    linkEmailMismatch:
        '{name} no se ha conectado: debe usar el mismo correo que tu cuenta de GeoMaster.',
    linkFailed: '{name} no se ha conectado. Inténtalo de nuevo.',
    signInAgain:
        'Por tu seguridad, cierra sesión, vuelve a iniciarla e inténtalo de nuevo.',
    verifyEmail: 'Confirma tu correo',
    verifyEmailHelp:
        'Antes de conectar otra cuenta, introduce el código enviado a {email}.',
    verificationCode: 'Código',
    wrongCode:
        'Este código es incorrecto o ha caducado. Cierra esta ventana para recibir otro.',
    higherTitle: 'Más o menos',
    higherDesc:
        '¿Qué país tiene más habitantes, o más superficie? Un error y se acabó.',
    morePeople: '¿Qué país tiene más habitantes?',
    moreLand: '¿Qué país es más grande?',
    journeyTitle: 'Viaje por las fronteras',
    journeyDesc: 'Ve de un país a otro, de vecino en vecino.',
    journeyGoal: '{a} → {b}',
    journeyHelp: 'Estás aquí: {name}. Nombra un país vecino.',
    notNeighbours: '{a} y {b} no tienen frontera común.',
    goBack: 'Volver al país anterior',
    steps: 'Pasos: {n}',
    shortestRoute: 'Una ruta más corta:',
    mysteryTitle: 'País misterioso',
    mysteryDesc: 'Adivina el país con el menor número de pistas.',
    nextClue: 'Siguiente pista',
    triesTitle: 'Un país en 7 intentos',
    triesDesc:
        'Propón un país y descubre qué tiene en común con el país secreto.',
    triesLeft: 'Intentos restantes: {n}',
    alreadyTried: 'Ya has probado este país.',
    population: 'Población',
    area: 'Superficie',
    languages: 'Idiomas',
    currency: 'Moneda',
    neighbours: 'Vecinos',
    noNeighbours: 'Ninguno',
    capital: 'Capital',
    flag: 'Bandera',
    distance: 'Distancia',
    sharesBorder: 'Frontera común',
    yes: 'Sí',
    no: 'No',
    matchExact: 'igual',
    matchPartial: 'igual en parte',
    matchNone: 'diferente',
    matchHigher: 'el país secreto tiene más',
    matchLower: 'el país secreto tiene menos',
    directions: 'norte,noreste,este,sureste,sur,suroeste,oeste,noroeste',
    modeRandom: 'Países al azar',
    modeDaily: 'País del día',
    cardsTitle: 'Tarjetas de memoria',
    cardsDesc: 'Aprende a tu ritmo: las tarjetas falladas vuelven antes.',
    deckMap: 'Lugar en el mapa',
    showAnswer: 'Ver la respuesta',
    knewIt: 'Lo sabía',
    notYet: 'Todavía no',
    cardsDone: '¡Muy bien! Conoces todas estas tarjetas.',
    cardsFirstTry: 'Sabidas a la primera: {n} de {total}',
    cardsLater:
        'Las tarjetas falladas vuelven mañana, las demás más tarde. Tu progreso se queda en este dispositivo.',
    notThisOne: 'No es {name}.',

    signIn: 'Iniciar sesión',
    signUp: 'Registrarse',
    signInTitle: '¡Hola de nuevo!',
    signInSubtitle: 'Inicia sesión para guardar tus puntuaciones.',
    signUpTitle: 'Crear una cuenta',
    signUpSubtitle: 'Regístrate para seguir tu progreso.',
    email: 'Correo electrónico',
    password: 'Contraseña',
    signingIn: 'Iniciando sesión',
    or: 'o',
    continueWith: 'Continuar con {name}',
    noAccount: '¿No tienes cuenta?',
    hasAccount: '¿Ya tienes cuenta?',
    continueAsGuest: 'Continuar como invitado',

    genericError: 'Algo salió mal. Comprueba tu conexión e inténtalo de nuevo.',
    signInFailed: 'No se pudo iniciar sesión. Inténtalo de nuevo.',
    wrongCredentials: 'Correo o contraseña incorrectos.',
    accountExists: 'Ya existe una cuenta con este correo. Inicia sesión.',
    passwordTooShort:
        'Esta contraseña es demasiado corta. Elige una más larga.',
    invalidEmail: 'Esta dirección de correo no es válida.',
    confirmEmail:
        'Revisa tu correo para confirmar tu cuenta y luego inicia sesión.',
    webOnly:
        'Este método de inicio de sesión solo está disponible en la versión web por ahora.',

    myProfile: 'Mi perfil',
    signOut: 'Cerrar sesión',
    explorer: 'Explorador',
    bestScores: 'Mejores puntuaciones',
    noScores: 'Aún no hay puntuaciones. ¡Completa un quiz primero!',
    recentAttempts: 'Intentos recientes',
    noAttempts: 'Aún no hay intentos.',

    leaderboard: 'Clasificación',
    leaderboardEmpty: 'Todavía no hay nadie en esta clasificación.',
    notOnLeaderboard: 'No estás en la clasificación.',
    appearingAs: 'Tu nombre público: {name}',
    signInToJoin: 'Inicia sesión si quieres aparecer en la clasificación.',
    joinLeaderboard: 'Unirme a la clasificación',
    leaveLeaderboard: 'Salir de la clasificación',
    leaveLeaderboardWarning:
        'Tu nombre y tus puntuaciones desaparecerán de la clasificación al momento. Tus puntuaciones siguen en tu perfil.',
    publicName: 'Nombre público',
    publicNameHelp:
        'Todo el mundo verá este nombre, con tu mejor puntuación en cada quiz, su tiempo y su fecha. No uses tu nombre completo. Puedes salir en cualquier momento.',
    nameTaken: 'Este nombre ya está en uso. Elige otro.',
    nameRefused:
        'Este nombre no se puede usar. Elige de 1 a 30 caracteres, sin @ ni caracteres invisibles.',
    rank: 'Puesto',
    you: 'Tú',

    showPassword: 'Mostrar la contraseña',
    hidePassword: 'Ocultar la contraseña',
    forgotPassword: '¿Olvidaste tu contraseña?',
    resetSubtitle:
        'Escribe tu correo para recibir un enlace y elegir una contraseña nueva.',
    sendLink: 'Enviar el enlace',
    linkSent:
        'Si una cuenta usa este correo, el enlace está en camino. Funciona una sola vez, durante una hora.',
    linkExpired: 'Este enlace ya no funciona. Pide uno nuevo.',
    newPassword: 'Contraseña nueva',
    passwordChanged:
        'Tu contraseña se ha cambiado. Ya puedes iniciar sesión con ella.',
    save: 'Guardar',
    cancel: 'Cancelar',
    playerName: 'Nombre de jugador',
    changeName: 'Cambiar tu nombre',
    nameEmpty: 'Escribe un nombre.',
    deleteAccount: 'Eliminar mi cuenta',
    deleteAccountWarning:
        'Tu cuenta, tu nombre y todas tus puntuaciones se eliminarán para siempre. No podrás deshacerlo.',
    accountDeleted: 'Tu cuenta se ha eliminado.',
    privacy: 'Privacidad',
    privacyAccountTitle: 'Tu cuenta',
    privacyAccount:
        'Puedes jugar sin cuenta. Si creas una, GeoMaster guarda tu correo, tu nombre de jugador y una versión protegida (con hash) de tu contraseña. Tu primer nombre de jugador es el principio de tu correo, y puedes cambiarlo en tu perfil.\n\nSi inicias sesión con Google, GitHub o Discord, GeoMaster guarda el nombre, el correo, el enlace de la foto y las claves de acceso que envían, y ninguna contraseña.\n\nCada vez que inicias sesión, también se guardan la fecha, tu dirección IP y tu navegador. Todo esto solo sirve para iniciar tu sesión y proteger tu cuenta.',
    privacyScoresTitle: 'Tus puntuaciones',
    privacyScores:
        'Cuando terminas un quiz con la sesión iniciada, se guardan el quiz, tu puntuación, tu tiempo y la fecha para mostrarlos en tu perfil. Las puntuaciones de los invitados no se guardan.',
    privacyLeaderboardTitle: 'La clasificación',
    privacyLeaderboard:
        'No estás en la clasificación, salvo si te unes y eliges un nombre público. Entonces todo el mundo, incluso sin cuenta, puede ver ese nombre con tu mejor puntuación en cada quiz, su tiempo y su fecha. Tu correo y tu nombre de jugador nunca aparecen ahí.\n\nPara salir, abre la clasificación y elige «Salir de la clasificación». Tu nombre público se elimina y desapareces al momento.',
    privacyDeviceTitle: 'En tu dispositivo',
    privacyDevice:
        'Tu navegador guarda tu sesión, tu idioma, tu tema, si ocultas el cronómetro, una copia de los datos de los quiz, tu progreso en las tarjetas de memoria y las puntuaciones que aún no se han guardado. GeoMaster no tiene anuncios ni herramientas de seguimiento.',
    privacyServicesTitle: 'Dónde están los datos',
    privacyServices:
        'Las cuentas y las puntuaciones están en una base de datos de Neon en Fráncfort, Alemania. Neon también envía los correos de contraseña. Vercel aloja el sitio, flagcdn.com ofrece las banderas, y Google ofrece las fuentes y una parte de la aplicación. Como en cualquier sitio, estos servicios ven tu dirección IP.',
    privacyDeleteTitle: 'Eliminar tus datos',
    privacyDelete:
        'Inicia sesión, abre tu perfil y elige «Eliminar mi cuenta». Tu cuenta, tus sesiones, tus puntuaciones y tu nombre público se eliminan al momento. Una copia puede quedar en las copias de seguridad de la base de datos durante un tiempo limitado.',
  );

  static const _de = AppStrings(
    tagline: 'Erkunde die Welt, ein Quiz nach dem anderen.',
    welcomeTitle: 'Willkommen, Entdecker!',
    welcomeSubtitle: 'Wähle unten ein Thema, um deine Reise zu beginnen.',

    topicsHeader: 'Themen',
    flagsTitle: 'Flaggen der Welt',
    flagsDesc: 'Kannst du die Flagge dem Land zuordnen?',
    capitalsTitle: 'Hauptstädte der Welt',
    capitalsDesc: 'Teste dein Wissen über Hauptstädte.',
    neighboursTitle: 'Nachbarländer',
    neighboursDesc: 'Finde Länder mit einer gemeinsamen Grenze.',
    continentsTitle: 'Kontinente & Ozeane',
    continentsDesc: 'Lerne die großen Landmassen und Meere.',
    usTitle: 'US-Bundesstaaten',
    usDescription: 'Finde alle Bundesstaaten der USA',
    usCapitalsTitle: 'Hauptstädte der US-Bundesstaaten',
    usCapitalsDesc: 'Ordne jedem Bundesstaat seine Hauptstadt zu.',
    mapGuessTitle: 'Länder',
    mapGuessDescription: 'Finde alle Länder auf der Karte',
    phoneCodesTitle: 'Telefonvorwahlen',
    phoneCodesDesc: 'Finde das Land zu jeder Vorwahl.',

    quizTitle: 'Flaggen der Welt',
    quizQuestion: 'Zu welchem Land gehört diese Flagge?',
    capitalsQuestion: 'Was ist die Hauptstadt dieses Landes?',
    neighboursQuestion: 'Welches dieser Länder grenzt daran?',
    usCapitalsQuestion: 'Was ist die Hauptstadt dieses Bundesstaates?',
    phoneCodesQuestion:
        'Klicke auf ein Land mit dieser Vorwahl oder gib seinen Namen ein.',
    score: 'Punkte',
    next: 'Nächste →',
    seeResults: 'Ergebnisse',
    retry: 'Erneut versuchen',
    doneTitle: 'Quiz abgeschlossen!',
    scored: 'Du hast erreicht:',
    outOf: 'von',
    backHome: 'Zur Startseite',
    playAgain: 'Nochmal spielen',
    yourMistakes: 'Deine Fehler',
    practiceMistakes: 'Meine Fehler üben',
    yourAnswer: 'Deine Antwort:',
    correctAnswer: 'Richtige Antwort:',
    time: 'Zeit',
    hideTimer: 'Stoppuhr ausblenden',
    showTimer: 'Stoppuhr einblenden',

    language: 'Sprache',
    lightTheme: 'Helles Design',
    profile: 'Profil',
    correct: 'Richtig!',
    incorrect: 'Falsch. Die richtige Antwort ist:',

    perfectScore: 'Volle Punktzahl!',
    continueButton: 'Weiter',
    saveScoreTitle: 'Deine Punkte speichern?',
    skipForNow: 'Jetzt nicht',
    scoreNotSaved:
        'Deine Punkte sind noch nicht gespeichert. Sie bleiben auf diesem Gerät: Versuche es jetzt oder später noch einmal.',

    giveUp: 'Aufgeben',
    giveUpQuestion: 'Wirklich aufgeben?',
    giveUpWarning:
        'Das Spiel endet und die Karte zeigt dir die fehlenden Antworten.',
    leaveQuestion: 'Spiel verlassen?',
    leaveWarning: 'Dein Fortschritt in diesem Spiel geht verloren.',
    leave: 'Verlassen',
    keepPlaying: 'Weiterspielen',
    missed: 'Verpasst',
    smallCountry: 'Kleines Land',
    zoomIn: 'Vergrößern',
    zoomOut: 'Verkleinern',
    resetMap: 'Ganze Karte anzeigen',
    close: 'Schließen',
    guessed: 'Gefunden',
    guessedAll: 'Du hast alle gefunden!',
    worldMap: 'Weltkarte',
    countriesMissed: 'Fehlende Länder',
    countryHint: 'Gib den Namen eines beliebigen Landes ein',
    countryName: 'Name des Landes',
    countryExample: 'z. B. Frankreich',
    unknownCountry: 'Kein Land mit diesem Namen gefunden.',
    submitAnswer: 'Antwort abschicken',
    usMap: 'Karte der US-Bundesstaaten',
    statesMissed: 'Fehlende Bundesstaaten',
    stateHint: 'Gib den englischen Namen eines beliebigen US-Bundesstaates ein',
    stateName: 'Name des Bundesstaates',
    stateExample: 'z. B. California',

    continent: 'Kontinent',
    wholeWorld: 'Ganze Welt',
    questionCount: 'Anzahl der Fragen',
    allQuestions: 'Alle ({count})',
    standardGame: 'Standardspiel: Du kannst dein Ergebnis speichern.',
    practiceGame: 'Übungsspiel: Dein Ergebnis wird nicht gespeichert.',
    play: 'Spielen',
    continents: {
      Continent.africa: 'Afrika',
      Continent.antarctica: 'Antarktis',
      Continent.asia: 'Asien',
      Continent.europe: 'Europa',
      Continent.northAmerica: 'Nordamerika',
      Continent.oceania: 'Ozeanien',
      Continent.southAmerica: 'Südamerika',
    },
    gameMode: 'Modus',
    modeChoose: 'Antwort auswählen',
    modeType: 'Namen eintippen',
    modeMap: 'Auf die Karte klicken',
    findCountry: 'Klicke dieses Land auf der Karte an.',
    findState: 'Klicke diesen Staat auf der Karte an.',
    capitalName: 'Name der Hauptstadt',
    unknownCapital:
        'Keine Hauptstadt mit diesem Namen gefunden. Prüfe die Schreibweise.',
    dontKnow: 'Ich weiß es nicht',
    connectedAccounts: 'Verknüpfte Konten',
    connectedAccountsHelp:
        'Verknüpfe ein Konto, um dich auch damit anzumelden. Dein Profil und deine Ergebnisse bleiben gleich.',
    connect: 'Verknüpfen',
    disconnect: 'Trennen',
    disconnectQuestion: '{name} trennen?',
    disconnectWarning:
        'Du kannst dich dann nicht mehr mit {name} anmelden. Dein Profil und deine Ergebnisse bleiben.',
    onlySignIn: 'Deine einzige Anmeldemöglichkeit',
    accountConnected: '{name} ist jetzt verknüpft.',
    linkUsed:
        'Dieses {name}-Konto gehört schon zu einem anderen GeoMaster-Konto.',
    linkEmailMismatch:
        '{name} wurde nicht verknüpft: Es muss dieselbe E-Mail wie dein GeoMaster-Konto verwenden.',
    linkFailed: '{name} wurde nicht verknüpft. Versuche es erneut.',
    signInAgain:
        'Melde dich zu deiner Sicherheit ab und wieder an und versuche es dann erneut.',
    verifyEmail: 'Bestätige deine E-Mail',
    verifyEmailHelp:
        'Gib den Code ein, der an {email} gesendet wurde, bevor du ein anderes Konto verknüpfst.',
    verificationCode: 'Code',
    wrongCode:
        'Dieser Code ist falsch oder abgelaufen. Schließe dieses Fenster, um einen neuen zu erhalten.',
    higherTitle: 'Mehr oder weniger',
    higherDesc:
        'Welches Land hat mehr Einwohner oder mehr Fläche? Ein Fehler beendet das Spiel.',
    morePeople: 'Welches Land hat mehr Einwohner?',
    moreLand: 'Welches Land ist größer?',
    journeyTitle: 'Reise über Grenzen',
    journeyDesc: 'Reise von einem Land zum anderen, von Nachbar zu Nachbar.',
    journeyGoal: '{a} → {b}',
    journeyHelp: 'Du bist hier: {name}. Nenne ein Nachbarland.',
    notNeighbours: '{a} und {b} haben keine gemeinsame Grenze.',
    goBack: 'Ein Land zurück',
    steps: 'Schritte: {n}',
    shortestRoute: 'Ein kürzester Weg:',
    mysteryTitle: 'Geheimnisvolles Land',
    mysteryDesc: 'Errate das Land mit möglichst wenigen Hinweisen.',
    nextClue: 'Nächster Hinweis',
    triesTitle: 'Ein Land in 7 Versuchen',
    triesDesc:
        'Nenne ein Land und sieh, was es mit dem geheimen Land gemeinsam hat.',
    triesLeft: 'Verbleibende Versuche: {n}',
    alreadyTried: 'Dieses Land hast du schon versucht.',
    population: 'Einwohner',
    area: 'Fläche',
    languages: 'Sprachen',
    currency: 'Währung',
    neighbours: 'Nachbarn',
    noNeighbours: 'Keine',
    capital: 'Hauptstadt',
    flag: 'Flagge',
    distance: 'Entfernung',
    sharesBorder: 'Gemeinsame Grenze',
    yes: 'Ja',
    no: 'Nein',
    matchExact: 'gleich',
    matchPartial: 'teilweise gleich',
    matchNone: 'anders',
    matchHigher: 'das geheime Land hat mehr',
    matchLower: 'das geheime Land hat weniger',
    directions:
        'Norden,Nordosten,Osten,Südosten,Süden,Südwesten,Westen,Nordwesten',
    modeRandom: 'Zufällige Länder',
    modeDaily: 'Land des Tages',
    cardsTitle: 'Lernkarten',
    cardsDesc:
        'Lerne in deinem Tempo: Karten, die du nicht weißt, kommen früher zurück.',
    deckMap: 'Lage auf der Karte',
    showAnswer: 'Antwort zeigen',
    knewIt: 'Wusste ich',
    notYet: 'Noch nicht',
    cardsDone: 'Gut gemacht! Du kennst alle diese Karten.',
    cardsFirstTry: 'Auf Anhieb gewusst: {n} von {total}',
    cardsLater:
        'Die nicht gewussten Karten kommen morgen zurück, die anderen später. Dein Fortschritt bleibt auf diesem Gerät.',
    notThisOne: 'Es ist nicht {name}.',

    signIn: 'Anmelden',
    signUp: 'Registrieren',
    signInTitle: 'Willkommen zurück',
    signInSubtitle: 'Melde dich an, um deine Punkte zu speichern.',
    signUpTitle: 'Konto erstellen',
    signUpSubtitle: 'Registriere dich, um deinen Fortschritt zu verfolgen.',
    email: 'E-Mail',
    password: 'Passwort',
    signingIn: 'Anmeldung läuft',
    or: 'oder',
    continueWith: 'Weiter mit {name}',
    noAccount: 'Noch kein Konto?',
    hasAccount: 'Schon ein Konto?',
    continueAsGuest: 'Als Gast fortfahren',

    genericError:
        'Etwas ist schiefgelaufen. Prüfe deine Verbindung und versuche es erneut.',
    signInFailed: 'Anmeldung fehlgeschlagen. Versuche es erneut.',
    wrongCredentials: 'E-Mail oder Passwort falsch.',
    accountExists: 'Mit dieser E-Mail gibt es schon ein Konto. Melde dich an.',
    passwordTooShort: 'Dieses Passwort ist zu kurz. Wähle ein längeres.',
    invalidEmail: 'Diese E-Mail-Adresse ist ungültig.',
    confirmEmail:
        'Bestätige dein Konto über die E-Mail, die du erhalten hast, und melde dich dann an.',
    webOnly: 'Diese Anmeldemethode gibt es vorerst nur in der Webversion.',

    myProfile: 'Mein Profil',
    signOut: 'Abmelden',
    explorer: 'Entdecker',
    bestScores: 'Beste Ergebnisse',
    noScores: 'Noch keine Ergebnisse. Schließe zuerst ein Quiz ab!',
    recentAttempts: 'Letzte Versuche',
    noAttempts: 'Noch keine Versuche.',

    leaderboard: 'Rangliste',
    leaderboardEmpty: 'Noch ist niemand auf dieser Rangliste.',
    notOnLeaderboard: 'Du bist nicht auf der Rangliste.',
    appearingAs: 'Dein öffentlicher Name: {name}',
    signInToJoin:
        'Melde dich an, wenn du auf der Rangliste erscheinen möchtest.',
    joinLeaderboard: 'Der Rangliste beitreten',
    leaveLeaderboard: 'Die Rangliste verlassen',
    leaveLeaderboardWarning:
        'Dein Name und deine Ergebnisse verschwinden sofort von der Rangliste. Deine Ergebnisse bleiben in deinem Profil.',
    publicName: 'Öffentlicher Name',
    publicNameHelp:
        'Alle sehen diesen Namen, mit deinem besten Ergebnis in jedem Quiz, der Zeit und dem Datum. Verwende nicht deinen vollen Namen. Du kannst die Rangliste jederzeit verlassen.',
    nameTaken: 'Dieser Name ist schon vergeben. Wähle einen anderen.',
    nameRefused:
        'Dieser Name kann nicht verwendet werden. Wähle 1 bis 30 Zeichen, ohne @ und ohne unsichtbare Zeichen.',
    rank: 'Rang',
    you: 'Du',

    showPassword: 'Passwort anzeigen',
    hidePassword: 'Passwort verbergen',
    forgotPassword: 'Passwort vergessen?',
    resetSubtitle:
        'Gib deine E-Mail ein, um einen Link zu erhalten und ein neues Passwort zu wählen.',
    sendLink: 'Link senden',
    linkSent:
        'Wenn ein Konto diese E-Mail nutzt, ist ein Link unterwegs. Er funktioniert einmal, eine Stunde lang.',
    linkExpired: 'Dieser Link funktioniert nicht mehr. Fordere einen neuen an.',
    newPassword: 'Neues Passwort',
    passwordChanged:
        'Dein Passwort wurde geändert. Du kannst dich jetzt damit anmelden.',
    save: 'Speichern',
    cancel: 'Abbrechen',
    playerName: 'Spielername',
    changeName: 'Deinen Namen ändern',
    nameEmpty: 'Gib einen Namen ein.',
    deleteAccount: 'Mein Konto löschen',
    deleteAccountWarning:
        'Dein Konto, dein Name und alle deine Ergebnisse werden endgültig gelöscht. Du kannst das nicht rückgängig machen.',
    accountDeleted: 'Dein Konto wurde gelöscht.',
    privacy: 'Datenschutz',
    privacyAccountTitle: 'Dein Konto',
    privacyAccount:
        'Du kannst ohne Konto spielen. Wenn du eines erstellst, speichert GeoMaster deine E-Mail, deinen Spielernamen und eine geschützte (gehashte) Version deines Passworts. Dein erster Spielername ist der Anfang deiner E-Mail, und du kannst ihn in deinem Profil ändern.\n\nWenn du dich mit Google, GitHub oder Discord anmeldest, speichert GeoMaster den Namen, die E-Mail, den Link zum Bild und die Zugriffsschlüssel, die sie senden, und kein Passwort.\n\nBei jeder Anmeldung werden auch das Datum, deine IP-Adresse und dein Browser gespeichert. All das dient nur dazu, dich anzumelden und dein Konto zu schützen.',
    privacyScoresTitle: 'Deine Ergebnisse',
    privacyScores:
        'Wenn du angemeldet ein Quiz beendest, werden das Quiz, dein Ergebnis, deine Zeit und das Datum gespeichert, um sie in deinem Profil zu zeigen. Ergebnisse von Gästen werden nicht gespeichert.',
    privacyLeaderboardTitle: 'Die Rangliste',
    privacyLeaderboard:
        'Du bist nicht auf der Rangliste, außer du trittst ihr bei und wählst einen öffentlichen Namen. Dann können alle, auch ohne Konto, diesen Namen mit deinem besten Ergebnis in jedem Quiz, der Zeit und dem Datum sehen. Deine E-Mail und dein Spielername werden dort nie angezeigt.\n\nUm sie zu verlassen, öffne die Rangliste und wähle „Die Rangliste verlassen“. Dein öffentlicher Name wird gelöscht und du verschwindest sofort von der Rangliste.',
    privacyDeviceTitle: 'Auf deinem Gerät',
    privacyDevice:
        'Dein Browser behält deine Anmeldung, deine Sprache, dein Design, ob du die Stoppuhr ausblendest, eine Kopie der Quizdaten, deinen Fortschritt bei den Lernkarten und die noch nicht gespeicherten Ergebnisse. GeoMaster hat keine Werbung und keine Tracking-Werkzeuge.',
    privacyServicesTitle: 'Wo die Daten sind',
    privacyServices:
        'Konten und Ergebnisse liegen in einer Neon-Datenbank in Frankfurt, Deutschland. Neon sendet auch die Passwort-E-Mails. Vercel hostet die Seite, flagcdn.com liefert die Flaggen, und Google liefert die Schriften und einen Teil der App. Wie bei jeder Website sehen diese Dienste deine IP-Adresse.',
    privacyDeleteTitle: 'Deine Daten löschen',
    privacyDelete:
        'Melde dich an, öffne dein Profil und wähle „Mein Konto löschen“. Dein Konto, deine Anmeldungen, deine Ergebnisse und dein öffentlicher Name werden sofort gelöscht. Eine Kopie kann für begrenzte Zeit in den Sicherungen der Datenbank bleiben.',
  );

  static const _pt = AppStrings(
    tagline: 'Explora o mundo, um quiz de cada vez.',
    welcomeTitle: 'Bem-vindo, Explorador!',
    welcomeSubtitle: 'Começa um tema abaixo para iniciar a tua jornada.',

    topicsHeader: 'Tópicos',
    flagsTitle: 'Bandeiras do Mundo',
    flagsDesc: 'Consegues associar a bandeira ao seu país?',
    capitalsTitle: 'Capitais do Mundo',
    capitalsDesc: 'Testa os teus conhecimentos sobre capitais.',
    neighboursTitle: 'Países vizinhos',
    neighboursDesc: 'Encontra os países que partilham uma fronteira.',
    continentsTitle: 'Continentes e Oceanos',
    continentsDesc: 'Aprende as grandes massas terrestres e mares.',
    usTitle: 'Estados dos EUA',
    usDescription: 'Encontra todos os estados dos EUA',
    usCapitalsTitle: 'Capitais dos estados dos EUA',
    usCapitalsDesc: 'Associa cada estado à sua capital.',
    mapGuessTitle: 'Países',
    mapGuessDescription: 'Encontra todos os países no mapa',
    phoneCodesTitle: 'Códigos telefónicos',
    phoneCodesDesc: 'Encontra o país de cada código.',

    quizTitle: 'Bandeiras do Mundo',
    quizQuestion: 'A que país pertence esta bandeira?',
    capitalsQuestion: 'Qual é a capital deste país?',
    neighboursQuestion: 'Qual destes países faz fronteira com ele?',
    usCapitalsQuestion: 'Qual é a capital deste estado?',
    phoneCodesQuestion:
        'Clica num país com este código ou escreve o nome dele.',
    score: 'Pontuação',
    next: 'Próxima →',
    seeResults: 'Ver resultados',
    retry: 'Tentar novamente',
    doneTitle: 'Quiz concluído!',
    scored: 'Obtiveste',
    outOf: 'de',
    backHome: 'Voltar ao início',
    playAgain: 'Jogar novamente',
    yourMistakes: 'Os teus erros',
    practiceMistakes: 'Praticar os meus erros',
    yourAnswer: 'A tua resposta:',
    correctAnswer: 'Resposta certa:',
    time: 'Tempo',
    hideTimer: 'Ocultar o cronómetro',
    showTimer: 'Mostrar o cronómetro',

    language: 'Idioma',
    lightTheme: 'Tema claro',
    profile: 'Perfil',
    correct: 'Correto!',
    incorrect: 'Errado. A resposta era:',

    perfectScore: 'Pontuação perfeita!',
    continueButton: 'Continuar',
    saveScoreTitle: 'Guardar a tua pontuação?',
    skipForNow: 'Agora não',
    scoreNotSaved:
        'A tua pontuação ainda não foi guardada. Fica neste dispositivo: tenta novamente agora ou mais tarde.',

    giveUp: 'Desistir',
    giveUpQuestion: 'Queres desistir?',
    giveUpWarning:
        'O jogo vai terminar e o mapa vai mostrar as respostas que te faltaram.',
    leaveQuestion: 'Sair do jogo?',
    leaveWarning: 'Vais perder o teu progresso neste jogo.',
    leave: 'Sair',
    keepPlaying: 'Continuar a jogar',
    missed: 'Em falta',
    smallCountry: 'País pequeno',
    zoomIn: 'Aproximar',
    zoomOut: 'Afastar',
    resetMap: 'Ver o mapa todo',
    close: 'Fechar',
    guessed: 'Acertados',
    guessedAll: 'Acertaste em todos!',
    worldMap: 'Mapa do mundo',
    countriesMissed: 'Países que te faltaram',
    countryHint: 'Escreve o nome de qualquer país',
    countryName: 'Nome do país',
    countryExample: 'por ex. França',
    unknownCountry: 'Nenhum país encontrado com esse nome.',
    submitAnswer: 'Enviar a resposta',
    usMap: 'Mapa dos estados dos EUA',
    statesMissed: 'Estados que te faltaram',
    stateHint: 'Escreve em inglês o nome de qualquer estado dos EUA',
    stateName: 'Nome do estado',
    stateExample: 'por ex. California',

    continent: 'Continente',
    wholeWorld: 'Mundo inteiro',
    questionCount: 'Número de perguntas',
    allQuestions: 'Todas ({count})',
    standardGame: 'Jogo padrão: podes guardar a tua pontuação.',
    practiceGame: 'Jogo de treino: a tua pontuação não é guardada.',
    play: 'Jogar',
    continents: {
      Continent.africa: 'África',
      Continent.antarctica: 'Antártida',
      Continent.asia: 'Ásia',
      Continent.europe: 'Europa',
      Continent.northAmerica: 'América do Norte',
      Continent.oceania: 'Oceânia',
      Continent.southAmerica: 'América do Sul',
    },
    gameMode: 'Modo',
    modeChoose: 'Escolher a resposta',
    modeType: 'Escrever o nome',
    modeMap: 'Clicar no mapa',
    findCountry: 'Clica neste país no mapa.',
    findState: 'Clica neste estado no mapa.',
    capitalName: 'Nome da capital',
    unknownCapital:
        'Nenhuma capital encontrada com este nome. Verifica a ortografia.',
    dontKnow: 'Não sei',
    connectedAccounts: 'Contas ligadas',
    connectedAccountsHelp:
        'Liga uma conta para também poderes entrar com ela. Manténs o mesmo perfil e as mesmas pontuações.',
    connect: 'Ligar',
    disconnect: 'Desligar',
    disconnectQuestion: 'Desligar {name}?',
    disconnectWarning:
        'Deixarás de poder entrar com {name}. O teu perfil e as tuas pontuações mantêm-se.',
    onlySignIn: 'A tua única forma de entrar',
    accountConnected: '{name} já está ligado.',
    linkUsed: 'Esta conta {name} já pertence a outra conta GeoMaster.',
    linkEmailMismatch:
        '{name} não foi ligado: tem de usar o mesmo e-mail que a tua conta GeoMaster.',
    linkFailed: '{name} não foi ligado. Tenta novamente.',
    signInAgain:
        'Para tua segurança, sai da conta, entra de novo e tenta outra vez.',
    verifyEmail: 'Confirma o teu e-mail',
    verifyEmailHelp:
        'Antes de ligares outra conta, introduz o código enviado para {email}.',
    verificationCode: 'Código',
    wrongCode:
        'Este código está errado ou expirou. Fecha esta janela para receberes outro.',
    higherTitle: 'Mais ou menos',
    higherDesc:
        'Que país tem mais habitantes, ou mais território? Um erro e o jogo acaba.',
    morePeople: 'Que país tem mais habitantes?',
    moreLand: 'Que país é maior?',
    journeyTitle: 'Viagem pelas fronteiras',
    journeyDesc: 'Vai de um país a outro, de vizinho em vizinho.',
    journeyGoal: '{a} → {b}',
    journeyHelp: 'Estás aqui: {name}. Diz um país vizinho.',
    notNeighbours: '{a} e {b} não têm fronteira comum.',
    goBack: 'Voltar ao país anterior',
    steps: 'Passos: {n}',
    shortestRoute: 'Um caminho mais curto:',
    mysteryTitle: 'País mistério',
    mysteryDesc: 'Adivinha o país com o mínimo de pistas.',
    nextClue: 'Próxima pista',
    triesTitle: 'Um país em 7 tentativas',
    triesDesc: 'Propõe um país e vê o que tem em comum com o país secreto.',
    triesLeft: 'Tentativas restantes: {n}',
    alreadyTried: 'Já tentaste este país.',
    population: 'População',
    area: 'Área',
    languages: 'Línguas',
    currency: 'Moeda',
    neighbours: 'Vizinhos',
    noNeighbours: 'Nenhum',
    capital: 'Capital',
    flag: 'Bandeira',
    distance: 'Distância',
    sharesBorder: 'Fronteira comum',
    yes: 'Sim',
    no: 'Não',
    matchExact: 'igual',
    matchPartial: 'igual em parte',
    matchNone: 'diferente',
    matchHigher: 'o país secreto tem mais',
    matchLower: 'o país secreto tem menos',
    directions: 'norte,nordeste,este,sudeste,sul,sudoeste,oeste,noroeste',
    modeRandom: 'Países ao acaso',
    modeDaily: 'País do dia',
    cardsTitle: 'Cartões de memória',
    cardsDesc: 'Aprende ao teu ritmo: os cartões que falhas voltam mais cedo.',
    deckMap: 'Lugar no mapa',
    showAnswer: 'Ver a resposta',
    knewIt: 'Eu sabia',
    notYet: 'Ainda não',
    cardsDone: 'Muito bem! Conheces todos estes cartões.',
    cardsFirstTry: 'Sabidos à primeira: {n} de {total}',
    cardsLater:
        'Os cartões falhados voltam amanhã, os outros mais tarde. O teu progresso fica neste dispositivo.',
    notThisOne: 'Não é {name}.',

    signIn: 'Iniciar sessão',
    signUp: 'Registar',
    signInTitle: 'Bem-vindo de volta',
    signInSubtitle: 'Inicia sessão para guardar as tuas pontuações.',
    signUpTitle: 'Criar conta',
    signUpSubtitle: 'Regista-te para acompanhar o teu progresso.',
    email: 'E-mail',
    password: 'Palavra-passe',
    signingIn: 'A iniciar sessão',
    or: 'ou',
    continueWith: 'Continuar com {name}',
    noAccount: 'Ainda não tens conta?',
    hasAccount: 'Já tens conta?',
    continueAsGuest: 'Continuar como convidado',

    genericError: 'Algo correu mal. Verifica a tua ligação e tenta novamente.',
    signInFailed: 'Não foi possível iniciar sessão. Tenta novamente.',
    wrongCredentials: 'E-mail ou palavra-passe incorretos.',
    accountExists: 'Já existe uma conta com este e-mail. Inicia sessão.',
    passwordTooShort:
        'Esta palavra-passe é demasiado curta. Escolhe uma mais longa.',
    invalidEmail: 'Este endereço de e-mail não é válido.',
    confirmEmail:
        'Consulta o teu e-mail para confirmar a tua conta e depois inicia sessão.',
    webOnly:
        'Este método de início de sessão só está disponível na versão web por agora.',

    myProfile: 'O meu perfil',
    signOut: 'Terminar sessão',
    explorer: 'Explorador',
    bestScores: 'Melhores pontuações',
    noScores: 'Ainda não há pontuações. Completa primeiro um quiz!',
    recentAttempts: 'Tentativas recentes',
    noAttempts: 'Ainda não há tentativas.',

    leaderboard: 'Classificação',
    leaderboardEmpty: 'Ainda não há ninguém nesta classificação.',
    notOnLeaderboard: 'Não estás na classificação.',
    appearingAs: 'O teu nome público: {name}',
    signInToJoin: 'Inicia sessão se quiseres aparecer na classificação.',
    joinLeaderboard: 'Entrar na classificação',
    leaveLeaderboard: 'Sair da classificação',
    leaveLeaderboardWarning:
        'O teu nome e as tuas pontuações desaparecem de imediato da classificação. As tuas pontuações ficam no teu perfil.',
    publicName: 'Nome público',
    publicNameHelp:
        'Toda a gente verá este nome, com a tua melhor pontuação em cada quiz, o seu tempo e a sua data. Não uses o teu nome completo. Podes sair a qualquer momento.',
    nameTaken: 'Este nome já está a ser usado. Escolhe outro.',
    nameRefused:
        'Este nome não pode ser usado. Escolhe de 1 a 30 caracteres, sem @ nem caracteres invisíveis.',
    rank: 'Posição',
    you: 'Tu',

    showPassword: 'Mostrar a palavra-passe',
    hidePassword: 'Ocultar a palavra-passe',
    forgotPassword: 'Esqueceste-te da palavra-passe?',
    resetSubtitle:
        'Escreve o teu e-mail para receberes um link e escolheres uma nova palavra-passe.',
    sendLink: 'Enviar o link',
    linkSent:
        'Se uma conta usar este e-mail, o link vai a caminho. Funciona uma única vez, durante uma hora.',
    linkExpired: 'Este link já não funciona. Pede um novo.',
    newPassword: 'Nova palavra-passe',
    passwordChanged:
        'A tua palavra-passe foi alterada. Já podes iniciar sessão com ela.',
    save: 'Guardar',
    cancel: 'Cancelar',
    playerName: 'Nome de jogador',
    changeName: 'Mudar o teu nome',
    nameEmpty: 'Escreve um nome.',
    deleteAccount: 'Eliminar a minha conta',
    deleteAccountWarning:
        'A tua conta, o teu nome e todas as tuas pontuações serão eliminados para sempre. Não podes voltar atrás.',
    accountDeleted: 'A tua conta foi eliminada.',
    privacy: 'Privacidade',
    privacyAccountTitle: 'A tua conta',
    privacyAccount:
        'Podes jogar sem conta. Se criares uma, o GeoMaster guarda o teu e-mail, o teu nome de jogador e uma versão protegida (com hash) da tua palavra-passe. O teu primeiro nome de jogador é o início do teu e-mail, e podes mudá-lo no teu perfil.\n\nSe iniciares sessão com Google, GitHub ou Discord, o GeoMaster guarda o nome, o e-mail, o link da fotografia e as chaves de acesso que estes enviam, e nenhuma palavra-passe.\n\nSempre que inicias sessão, também são guardados a data, o teu endereço IP e o teu navegador. Tudo isto serve apenas para iniciares sessão e para proteger a tua conta.',
    privacyScoresTitle: 'As tuas pontuações',
    privacyScores:
        'Quando terminas um quiz com a sessão iniciada, o quiz, a tua pontuação, o teu tempo e a data são guardados para os mostrar no teu perfil. As pontuações dos convidados não são guardadas.',
    privacyLeaderboardTitle: 'A classificação',
    privacyLeaderboard:
        'Não estás na classificação, a não ser que entres e escolhas um nome público. Nesse caso, toda a gente, mesmo sem conta, pode ver esse nome com a tua melhor pontuação em cada quiz, o seu tempo e a sua data. O teu e-mail e o teu nome de jogador nunca aparecem lá.\n\nPara sair, abre a classificação e escolhe «Sair da classificação». O teu nome público é eliminado e desapareces de imediato.',
    privacyDeviceTitle: 'No teu dispositivo',
    privacyDevice:
        'O teu navegador guarda a tua sessão, o teu idioma, o teu tema, se ocultas o cronómetro, uma cópia dos dados dos quizzes, o teu progresso nos cartões de memória e as pontuações ainda não guardadas. O GeoMaster não tem publicidade nem ferramentas de rastreio.',
    privacyServicesTitle: 'Onde estão os dados',
    privacyServices:
        'As contas e as pontuações estão numa base de dados Neon em Frankfurt, na Alemanha. A Neon também envia os e-mails de palavra-passe. A Vercel aloja o site, o flagcdn.com fornece as bandeiras, e a Google fornece os tipos de letra e uma parte da aplicação. Como em qualquer site, estes serviços veem o teu endereço IP.',
    privacyDeleteTitle: 'Eliminar os teus dados',
    privacyDelete:
        'Inicia sessão, abre o teu perfil e escolhe «Eliminar a minha conta». A tua conta, as tuas sessões, as tuas pontuações e o teu nome público são eliminados de imediato. Uma cópia pode ficar nas cópias de segurança da base de dados durante um tempo limitado.',
  );

  static const _ru = AppStrings(
    tagline: 'Исследуй мир, викторина за викториной.',
    welcomeTitle: 'Добро пожаловать, путешественник!',
    welcomeSubtitle: 'Выбери тему ниже, чтобы начать путешествие.',

    topicsHeader: 'Темы',
    flagsTitle: 'Флаги мира',
    flagsDesc: 'Сможешь узнать страну по флагу?',
    capitalsTitle: 'Столицы мира',
    capitalsDesc: 'Проверь, как хорошо ты знаешь столицы.',
    neighboursTitle: 'Страны-соседи',
    neighboursDesc: 'Найди страны с общей границей.',
    continentsTitle: 'Континенты и океаны',
    continentsDesc: 'Изучи основные части суши и моря.',
    usTitle: 'Штаты США',
    usDescription: 'Найди все штаты США',
    usCapitalsTitle: 'Столицы штатов США',
    usCapitalsDesc: 'Найди столицу каждого штата.',
    mapGuessTitle: 'Страны',
    mapGuessDescription: 'Найди все страны на карте',
    phoneCodesTitle: 'Телефонные коды',
    phoneCodesDesc: 'Найди страну по её телефонному коду.',

    quizTitle: 'Флаги мира',
    quizQuestion: 'Какой стране принадлежит этот флаг?',
    capitalsQuestion: 'Какая столица у этой страны?',
    neighboursQuestion: 'Какая из этих стран граничит с ней?',
    usCapitalsQuestion: 'Какая столица у этого штата?',
    phoneCodesQuestion: 'Нажми на страну с этим кодом или введи её название.',
    score: 'Счёт',
    next: 'Далее →',
    seeResults: 'Результаты',
    retry: 'Повторить',
    doneTitle: 'Викторина завершена!',
    scored: 'Твой результат:',
    outOf: 'из',
    backHome: 'На главную',
    playAgain: 'Играть снова',
    yourMistakes: 'Твои ошибки',
    practiceMistakes: 'Повторить мои ошибки',
    yourAnswer: 'Твой ответ:',
    correctAnswer: 'Правильный ответ:',
    time: 'Время',
    hideTimer: 'Скрыть секундомер',
    showTimer: 'Показать секундомер',

    language: 'Язык',
    lightTheme: 'Светлая тема',
    profile: 'Профиль',
    correct: 'Правильно!',
    incorrect: 'Неправильно. Верный ответ:',

    perfectScore: 'Идеальный результат!',
    continueButton: 'Продолжить',
    saveScoreTitle: 'Сохранить результат?',
    skipForNow: 'Не сейчас',
    scoreNotSaved:
        'Результат ещё не сохранён. Он остаётся на этом устройстве: попробуй ещё раз сейчас или позже.',

    giveUp: 'Сдаться',
    giveUpQuestion: 'Сдаться?',
    giveUpWarning: 'Игра закончится, и карта покажет пропущенные ответы.',
    leaveQuestion: 'Выйти из игры?',
    leaveWarning: 'Твой прогресс в этой игре будет потерян.',
    leave: 'Выйти',
    keepPlaying: 'Продолжить игру',
    missed: 'Пропущенные',
    smallCountry: 'Маленькая страна',
    zoomIn: 'Приблизить',
    zoomOut: 'Отдалить',
    resetMap: 'Показать всю карту',
    close: 'Закрыть',
    guessed: 'Угаданные',
    guessedAll: 'Всё угадано!',
    worldMap: 'Карта мира',
    countriesMissed: 'Пропущенные страны',
    countryHint: 'Введи название любой страны',
    countryName: 'Название страны',
    countryExample: 'например, Франция',
    unknownCountry: 'Страна с таким названием не найдена.',
    submitAnswer: 'Отправить ответ',
    usMap: 'Карта штатов США',
    statesMissed: 'Пропущенные штаты',
    stateHint: 'Введи название любого штата США на английском',
    stateName: 'Название штата',
    stateExample: 'например, California',

    continent: 'Континент',
    wholeWorld: 'Весь мир',
    questionCount: 'Количество вопросов',
    allQuestions: 'Все ({count})',
    standardGame: 'Обычная игра: результат можно сохранить.',
    practiceGame: 'Тренировка: результат не сохраняется.',
    play: 'Играть',
    continents: {
      Continent.africa: 'Африка',
      Continent.antarctica: 'Антарктида',
      Continent.asia: 'Азия',
      Continent.europe: 'Европа',
      Continent.northAmerica: 'Северная Америка',
      Continent.oceania: 'Океания',
      Continent.southAmerica: 'Южная Америка',
    },
    gameMode: 'Режим',
    modeChoose: 'Выбрать ответ',
    modeType: 'Ввести название',
    modeMap: 'Нажать на карте',
    findCountry: 'Нажми на эту страну на карте.',
    findState: 'Нажми на этот штат на карте.',
    capitalName: 'Название столицы',
    unknownCapital: 'Столица с таким названием не найдена. Проверь написание.',
    dontKnow: 'Не знаю',
    connectedAccounts: 'Связанные аккаунты',
    connectedAccountsHelp:
        'Свяжи аккаунт, чтобы входить и через него. Профиль и результаты останутся прежними.',
    connect: 'Связать',
    disconnect: 'Отвязать',
    disconnectQuestion: 'Отвязать {name}?',
    disconnectWarning:
        'Ты больше не сможешь входить через {name}. Профиль и результаты сохранятся.',
    onlySignIn: 'Единственный способ входа',
    accountConnected: '{name} теперь связан.',
    linkUsed: 'Этот аккаунт {name} уже связан с другим аккаунтом GeoMaster.',
    linkEmailMismatch:
        '{name} не связан: у него должен быть тот же email, что и у аккаунта GeoMaster.',
    linkFailed: '{name} не связан. Попробуй ещё раз.',
    signInAgain:
        'Для безопасности выйди из аккаунта, войди снова и повтори попытку.',
    verifyEmail: 'Подтверди email',
    verifyEmailHelp:
        'Прежде чем связать другой аккаунт, введи код, отправленный на {email}.',
    verificationCode: 'Код',
    wrongCode:
        'Код неверный или устарел. Закрой это окно, чтобы получить новый.',
    higherTitle: 'Больше или меньше',
    higherDesc:
        'В какой стране больше людей или больше территория? Одна ошибка – и игра окончена.',
    morePeople: 'В какой стране больше жителей?',
    moreLand: 'Какая страна больше по площади?',
    journeyTitle: 'Путешествие по границам',
    journeyDesc: 'Доберись из одной страны в другую через соседей.',
    journeyGoal: '{a} → {b}',
    journeyHelp: 'Ты здесь: {name}. Назови соседнюю страну.',
    notNeighbours: 'У {a} и {b} нет общей границы.',
    goBack: 'Вернуться на одну страну',
    steps: 'Шаги: {n}',
    shortestRoute: 'Один из кратчайших путей:',
    mysteryTitle: 'Загадочная страна',
    mysteryDesc: 'Угадай страну, используя как можно меньше подсказок.',
    nextClue: 'Следующая подсказка',
    triesTitle: 'Страна за 7 попыток',
    triesDesc: 'Назови страну и узнай, что у неё общего с загаданной.',
    triesLeft: 'Осталось попыток: {n}',
    alreadyTried: 'Ты уже называл эту страну.',
    population: 'Население',
    area: 'Площадь',
    languages: 'Языки',
    currency: 'Валюта',
    neighbours: 'Соседи',
    noNeighbours: 'Нет',
    capital: 'Столица',
    flag: 'Флаг',
    distance: 'Расстояние',
    sharesBorder: 'Общая граница',
    yes: 'Да',
    no: 'Нет',
    matchExact: 'совпадает',
    matchPartial: 'частично совпадает',
    matchNone: 'отличается',
    matchHigher: 'у загаданной страны больше',
    matchLower: 'у загаданной страны меньше',
    directions:
        'север,северо-восток,восток,юго-восток,юг,юго-запад,запад,северо-запад',
    modeRandom: 'Случайные страны',
    modeDaily: 'Страна дня',
    cardsTitle: 'Карточки',
    cardsDesc: 'Учись в своём темпе: незнакомые карточки возвращаются чаще.',
    deckMap: 'Место на карте',
    showAnswer: 'Показать ответ',
    knewIt: 'Я знал(а)',
    notYet: 'Ещё нет',
    cardsDone: 'Молодец! Ты знаешь все эти карточки.',
    cardsFirstTry: 'Сразу: {n} из {total}',
    cardsLater:
        'Незнакомые карточки вернутся завтра, остальные позже. Прогресс хранится на этом устройстве.',
    notThisOne: 'Это не {name}.',

    signIn: 'Войти',
    signUp: 'Зарегистрироваться',
    signInTitle: 'С возвращением!',
    signInSubtitle: 'Войди, чтобы сохранять свои результаты.',
    signUpTitle: 'Создать аккаунт',
    signUpSubtitle: 'Зарегистрируйся, чтобы следить за своим прогрессом.',
    email: 'Эл. почта',
    password: 'Пароль',
    signingIn: 'Выполняется вход',
    or: 'или',
    continueWith: 'Продолжить с {name}',
    noAccount: 'Нет аккаунта?',
    hasAccount: 'Уже есть аккаунт?',
    continueAsGuest: 'Продолжить как гость',

    genericError: 'Что-то пошло не так. Проверь соединение и попробуй ещё раз.',
    signInFailed: 'Не удалось войти. Попробуй ещё раз.',
    wrongCredentials: 'Неверная почта или пароль.',
    accountExists: 'Аккаунт с этой почтой уже существует. Войди в него.',
    passwordTooShort: 'Пароль слишком короткий. Придумай подлиннее.',
    invalidEmail: 'Неверный адрес почты.',
    confirmEmail: 'Подтверди аккаунт по ссылке из письма, а затем войди.',
    webOnly: 'Этот способ входа пока доступен только в веб-версии.',

    myProfile: 'Мой профиль',
    signOut: 'Выйти',
    explorer: 'Путешественник',
    bestScores: 'Лучшие результаты',
    noScores: 'Пока нет результатов. Сначала пройди викторину!',
    recentAttempts: 'Последние попытки',
    noAttempts: 'Попыток пока нет.',

    leaderboard: 'Таблица лидеров',
    leaderboardEmpty: 'В этой таблице пока никого нет.',
    notOnLeaderboard: 'Тебя нет в таблице лидеров.',
    appearingAs: 'Твоё публичное имя: {name}',
    signInToJoin: 'Войди, если хочешь появиться в таблице лидеров.',
    joinLeaderboard: 'Вступить в таблицу лидеров',
    leaveLeaderboard: 'Выйти из таблицы лидеров',
    leaveLeaderboardWarning:
        'Твоё имя и результаты сразу исчезнут из таблицы лидеров. Результаты останутся в твоём профиле.',
    publicName: 'Публичное имя',
    publicNameHelp:
        'Это имя увидят все, вместе с твоим лучшим результатом в каждой викторине, его временем и датой. Не указывай своё полное имя. Выйти можно в любой момент.',
    nameTaken: 'Это имя уже занято. Выбери другое.',
    nameRefused:
        'Это имя нельзя использовать. Выбери от 1 до 30 символов, без @ и невидимых символов.',
    rank: 'Место',
    you: 'Ты',

    showPassword: 'Показать пароль',
    hidePassword: 'Скрыть пароль',
    forgotPassword: 'Не помнишь пароль?',
    resetSubtitle: 'Введи почту, чтобы получить ссылку и выбрать новый пароль.',
    sendLink: 'Отправить ссылку',
    linkSent:
        'Если эта почта привязана к аккаунту, ссылка уже в пути. Она сработает один раз в течение часа.',
    linkExpired: 'Эта ссылка больше не работает. Запроси новую.',
    newPassword: 'Новый пароль',
    passwordChanged: 'Пароль изменён. Теперь ты можешь войти с ним.',
    save: 'Сохранить',
    cancel: 'Отмена',
    playerName: 'Имя игрока',
    changeName: 'Изменить имя',
    nameEmpty: 'Введи имя.',
    deleteAccount: 'Удалить мой аккаунт',
    deleteAccountWarning:
        'Твой аккаунт, имя и все результаты будут удалены навсегда. Это нельзя отменить.',
    accountDeleted: 'Твой аккаунт удалён.',
    privacy: 'Конфиденциальность',
    privacyAccountTitle: 'Твой аккаунт',
    privacyAccount:
        'Играть можно без аккаунта. Если ты его создашь, GeoMaster сохранит твою почту, имя игрока и защищённую (хешированную) версию пароля. Первое имя игрока — это начало твоей почты, его можно изменить в профиле.\n\nЕсли ты входишь через Google, GitHub или Discord, GeoMaster сохраняет имя, почту, ссылку на фото и ключи доступа, которые они присылают, но не пароль.\n\nПри каждом входе также сохраняются дата, твой IP-адрес и браузер. Всё это нужно только для входа и защиты аккаунта.',
    privacyScoresTitle: 'Твои результаты',
    privacyScores:
        'Когда ты заканчиваешь викторину, войдя в аккаунт, викторина, результат, время и дата сохраняются, чтобы показать их в профиле. Результаты гостей не сохраняются.',
    privacyLeaderboardTitle: 'Таблица лидеров',
    privacyLeaderboard:
        'Тебя нет в таблице лидеров, пока ты не вступишь в неё и не выберешь публичное имя. Тогда все, даже без аккаунта, увидят это имя с твоим лучшим результатом в каждой викторине, его временем и датой. Твоя почта и имя игрока там никогда не показываются.\n\nЧтобы выйти, открой таблицу лидеров и выбери «Выйти из таблицы лидеров». Публичное имя удаляется, и ты сразу исчезаешь из таблицы.',
    privacyDeviceTitle: 'На твоём устройстве',
    privacyDevice:
        'Браузер хранит твой вход, язык, тему, выбор, показывать ли секундомер, копию данных викторин, прогресс в карточках и ещё не сохранённые результаты. В GeoMaster нет рекламы и средств слежения.',
    privacyServicesTitle: 'Где хранятся данные',
    privacyServices:
        'Аккаунты и результаты хранятся в базе данных Neon во Франкфурте, Германия. Neon также отправляет письма для смены пароля. Сайт размещён на Vercel, флаги предоставляет flagcdn.com, а шрифты и часть приложения — Google. Как и на любом сайте, эти сервисы видят твой IP-адрес.',
    privacyDeleteTitle: 'Удалить данные',
    privacyDelete:
        'Войди, открой профиль и выбери «Удалить мой аккаунт». Аккаунт, данные о входах, результаты и публичное имя удаляются сразу. Копия может ограниченное время оставаться в резервных копиях базы данных.',
  );

  static const _ja = AppStrings(
    tagline: 'クイズで世界を探検しよう。',
    welcomeTitle: 'ようこそ、探検家さん！',
    welcomeSubtitle: '下のトピックを選んで旅を始めましょう。',

    topicsHeader: 'トピック',
    flagsTitle: '世界の国旗',
    flagsDesc: '国旗からどの国か当てられますか？',
    capitalsTitle: '世界の首都',
    capitalsDesc: '首都の知識を試しましょう。',
    neighboursTitle: '隣の国',
    neighboursDesc: '国境を接する国を見つけよう。',
    continentsTitle: '大陸と海洋',
    continentsDesc: '主な大陸と海を学びましょう。',
    usTitle: 'アメリカの州',
    usDescription: 'アメリカのすべての州を見つけよう',
    usCapitalsTitle: 'アメリカの州都',
    usCapitalsDesc: 'それぞれの州の州都を当てよう。',
    mapGuessTitle: '世界の国々',
    mapGuessDescription: '地図上のすべての国を見つけよう',
    phoneCodesTitle: '国番号',
    phoneCodesDesc: '国番号から国を見つけよう。',

    quizTitle: '世界の国旗',
    quizQuestion: 'この国旗はどの国のものですか？',
    capitalsQuestion: 'この国の首都はどこですか？',
    neighboursQuestion: 'この国と国境を接しているのはどの国ですか？',
    usCapitalsQuestion: 'この州の州都はどこですか？',
    phoneCodesQuestion: 'この国番号の国をクリックするか、国名を入力してください。',
    score: 'スコア',
    next: '次へ →',
    seeResults: '結果を見る',
    retry: '再試行',
    doneTitle: 'クイズ終了！',
    scored: 'スコア：',
    outOf: '/',
    backHome: 'ホームに戻る',
    playAgain: 'もう一度プレイ',
    yourMistakes: '間違えた問題',
    practiceMistakes: '間違えた問題を練習',
    yourAnswer: 'あなたの答え：',
    correctAnswer: '正解：',
    time: 'タイム',
    hideTimer: 'タイマーを非表示',
    showTimer: 'タイマーを表示',

    language: '言語',
    lightTheme: 'ライトテーマ',
    profile: 'プロフィール',
    correct: '正解！',
    incorrect: '不正解。正解は：',

    perfectScore: '満点です！',
    continueButton: '続ける',
    saveScoreTitle: 'スコアを保存しますか？',
    skipForNow: '今はしない',
    scoreNotSaved: 'スコアはまだ保存されていません。この端末に残っているので、今すぐ、または後でもう一度お試しください。',

    giveUp: 'あきらめる',
    giveUpQuestion: 'あきらめますか？',
    giveUpWarning: 'ゲームが終了し、答えられなかった場所が地図に表示されます。',
    leaveQuestion: 'ゲームをやめますか？',
    leaveWarning: 'このゲームの進行状況は失われます。',
    leave: 'やめる',
    keepPlaying: '続ける',
    missed: '未正解',
    smallCountry: '小さな国',
    zoomIn: '拡大',
    zoomOut: '縮小',
    resetMap: '地図全体を表示',
    close: '閉じる',
    guessed: '正解済み',
    guessedAll: 'すべて正解しました！',
    worldMap: '世界地図',
    countriesMissed: '答えられなかった国',
    countryHint: '好きな国の名前を入力しよう',
    countryName: '国名',
    countryExample: '例：フランス',
    unknownCountry: 'この名前の国は見つかりません。',
    submitAnswer: '回答する',
    usMap: 'アメリカの州の地図',
    statesMissed: '答えられなかった州',
    stateHint: '好きなアメリカの州の名前を英語で入力しよう',
    stateName: '州名',
    stateExample: '例：California',

    continent: '大陸',
    wholeWorld: '全世界',
    questionCount: '問題数',
    allQuestions: 'すべて（{count}問）',
    standardGame: '通常のゲーム：スコアを保存できます。',
    practiceGame: '練習ゲーム：スコアは保存されません。',
    play: 'プレイ',
    continents: {
      Continent.africa: 'アフリカ',
      Continent.antarctica: '南極大陸',
      Continent.asia: 'アジア',
      Continent.europe: 'ヨーロッパ',
      Continent.northAmerica: '北アメリカ',
      Continent.oceania: 'オセアニア',
      Continent.southAmerica: '南アメリカ',
    },
    gameMode: 'モード',
    modeChoose: '選んで答える',
    modeType: '名前を入力する',
    modeMap: '地図をクリックする',
    findCountry: '地図でこの国をクリックしよう。',
    findState: '地図でこの州をクリックしよう。',
    capitalName: '首都の名前',
    unknownCapital: 'この名前の首都は見つかりません。つづりを確認してください。',
    dontKnow: 'わからない',
    connectedAccounts: '連携アカウント',
    connectedAccountsHelp: 'アカウントを連携すると、それでもログインできます。プロフィールとスコアはそのままです。',
    connect: '連携する',
    disconnect: '連携を解除',
    disconnectQuestion: '{name}の連携を解除しますか？',
    disconnectWarning: '{name}ではログインできなくなります。プロフィールとスコアは残ります。',
    onlySignIn: '唯一のログイン方法',
    accountConnected: '{name}と連携しました。',
    linkUsed: 'この{name}アカウントは、すでに別のGeoMasterアカウントで使われています。',
    linkEmailMismatch: '{name}と連携できませんでした。GeoMasterアカウントと同じメールアドレスが必要です。',
    linkFailed: '{name}と連携できませんでした。もう一度お試しください。',
    signInAgain: '安全のため、一度ログアウトしてログインし直してから、もう一度お試しください。',
    verifyEmail: 'メールアドレスの確認',
    verifyEmailHelp: '別のアカウントと連携する前に、{email}に送られたコードを入力してください。',
    verificationCode: 'コード',
    wrongCode: 'コードが間違っているか、期限切れです。この画面を閉じて新しいコードを受け取ってください。',
    higherTitle: '多い？少ない？',
    higherDesc: '人口が多いのは？面積が広いのは？1回間違えたら終了。',
    morePeople: '人口が多いのはどちらの国？',
    moreLand: '面積が広いのはどちらの国？',
    journeyTitle: '国境の旅',
    journeyDesc: '隣の国をたどって、別の国まで旅しよう。',
    journeyGoal: '{a} → {b}',
    journeyHelp: '{name}の隣の国を答えよう。',
    notNeighbours: '{a}と{b}は国境を接していません。',
    goBack: '1つ前の国に戻る',
    steps: 'ステップ：{n}',
    shortestRoute: '最短ルートの例：',
    mysteryTitle: 'ミステリーカントリー',
    mysteryDesc: 'できるだけ少ないヒントで国を当てよう。',
    nextClue: '次のヒント',
    triesTitle: '7回で国当て',
    triesDesc: '国を答えて、正解の国との共通点を見つけよう。',
    triesLeft: '残り回数：{n}',
    alreadyTried: 'この国はもう答えました。',
    population: '人口',
    area: '面積',
    languages: '言語',
    currency: '通貨',
    neighbours: '隣国',
    noNeighbours: 'なし',
    capital: '首都',
    flag: '国旗',
    distance: '距離',
    sharesBorder: '国境を接する',
    yes: 'はい',
    no: 'いいえ',
    matchExact: '同じ',
    matchPartial: '一部同じ',
    matchNone: '違う',
    matchHigher: '正解の国のほうが多い',
    matchLower: '正解の国のほうが少ない',
    directions: '北,北東,東,南東,南,南西,西,北西',
    modeRandom: 'ランダム',
    modeDaily: '今日の国',
    cardsTitle: '暗記カード',
    cardsDesc: '自分のペースで学ぼう。間違えたカードは早くまた出ます。',
    deckMap: '地図上の位置',
    showAnswer: '答えを見る',
    knewIt: '知っていた',
    notYet: 'まだ',
    cardsDone: 'よくできました！全部覚えました。',
    cardsFirstTry: '1回目で正解：{total}枚中{n}枚',
    cardsLater: '間違えたカードは明日、その他はもっと後に出ます。進み具合はこの端末に保存されます。',
    notThisOne: '{name}ではありません。',

    signIn: 'ログイン',
    signUp: '新規登録',
    signInTitle: 'おかえりなさい',
    signInSubtitle: 'ログインしてスコアを保存しましょう。',
    signUpTitle: 'アカウントを作成',
    signUpSubtitle: '登録して進捗を記録しましょう。',
    email: 'メールアドレス',
    password: 'パスワード',
    signingIn: 'ログイン中',
    or: 'または',
    continueWith: '{name}で続ける',
    noAccount: 'アカウントをお持ちでないですか？',
    hasAccount: 'すでにアカウントをお持ちですか？',
    continueAsGuest: 'ゲストとして続ける',

    genericError: '問題が発生しました。接続を確認して、もう一度お試しください。',
    signInFailed: 'ログインできませんでした。もう一度お試しください。',
    wrongCredentials: 'メールアドレスまたはパスワードが違います。',
    accountExists: 'このメールアドレスのアカウントはすでに存在します。ログインしてください。',
    passwordTooShort: 'パスワードが短すぎます。もっと長いものにしてください。',
    invalidEmail: 'このメールアドレスは正しくありません。',
    confirmEmail: 'メールを確認してアカウントを有効にしてから、ログインしてください。',
    webOnly: 'このログイン方法は現在ウェブ版でのみ利用できます。',

    myProfile: 'マイプロフィール',
    signOut: 'ログアウト',
    explorer: '探検家',
    bestScores: 'ベストスコア',
    noScores: 'まだスコアがありません。まずはクイズに挑戦しよう！',
    recentAttempts: '最近の挑戦',
    noAttempts: 'まだ挑戦していません。',

    leaderboard: 'ランキング',
    leaderboardEmpty: 'このランキングにはまだ誰もいません。',
    notOnLeaderboard: 'ランキングに参加していません。',
    appearingAs: '公開名: {name}',
    signInToJoin: 'ランキングに参加するには、ログインしてください。',
    joinLeaderboard: 'ランキングに参加する',
    leaveLeaderboard: 'ランキングから抜ける',
    leaveLeaderboardWarning: 'あなたの名前とスコアはすぐにランキングから消えます。スコアはプロフィールに残ります。',
    publicName: '公開名',
    publicNameHelp:
        'この名前は、各クイズのベストスコア、タイム、日付と一緒に全員に公開されます。本名は使わないでください。いつでも抜けることができます。',
    nameTaken: 'この名前はすでに使われています。別の名前を選んでください。',
    nameRefused: 'この名前は使えません。@や見えない文字を含まない、1〜30文字の名前を選んでください。',
    rank: '順位',
    you: 'あなた',

    showPassword: 'パスワードを表示',
    hidePassword: 'パスワードを隠す',
    forgotPassword: 'パスワードを忘れた場合',
    resetSubtitle: 'メールアドレスを入力すると、新しいパスワードを設定するリンクが届きます。',
    sendLink: 'リンクを送信',
    linkSent: 'このメールアドレスのアカウントがあれば、リンクをお送りします。リンクは1時間以内に1回だけ使えます。',
    linkExpired: 'このリンクは使えなくなりました。もう一度送信してください。',
    newPassword: '新しいパスワード',
    passwordChanged: 'パスワードを変更しました。新しいパスワードでログインできます。',
    save: '保存',
    cancel: 'キャンセル',
    playerName: 'プレイヤー名',
    changeName: '名前を変更',
    nameEmpty: '名前を入力してください。',
    deleteAccount: 'アカウントを削除',
    deleteAccountWarning: 'アカウント、名前、すべてのスコアが完全に削除されます。元に戻すことはできません。',
    accountDeleted: 'アカウントを削除しました。',
    privacy: 'プライバシー',
    privacyAccountTitle: 'アカウント',
    privacyAccount:
        'アカウントがなくても遊べます。アカウントを作成すると、メールアドレス、プレイヤー名、保護（ハッシュ化）されたパスワードが保存されます。最初のプレイヤー名はメールアドレスの先頭部分で、プロフィールで変更できます。\n\nGoogle、GitHub、Discordでログインすると、各サービスから送られる名前、メールアドレス、画像のリンク、アクセスキーが保存されます。パスワードは保存されません。\n\nログインのたびに、日時、IPアドレス、ブラウザの情報も保存されます。これらはログインとアカウントの保護だけに使われます。',
    privacyScoresTitle: 'スコア',
    privacyScores:
        'ログインしてクイズを終えると、プロフィールに表示するために、クイズの種類、スコア、タイム、日付が保存されます。ゲストのスコアは保存されません。',
    privacyLeaderboardTitle: 'ランキング',
    privacyLeaderboard:
        '参加して公開名を選ばない限り、ランキングには表示されません。参加すると、その名前と各クイズのベストスコア、タイム、日付が、アカウントのない人を含む全員に公開されます。メールアドレスとプレイヤー名が表示されることはありません。\n\n抜けるには、ランキングを開いて「ランキングから抜ける」を選んでください。公開名は削除され、すぐにランキングから消えます。',
    privacyDeviceTitle: 'お使いの端末',
    privacyDevice:
        'ブラウザには、ログイン状態、言語、テーマ、タイマーの表示設定、クイズのデータのコピー、暗記カードの進み具合、まだ保存されていないスコアが保存されます。GeoMasterには広告も追跡ツールもありません。',
    privacyServicesTitle: 'データの保存場所',
    privacyServices:
        'アカウントとスコアは、ドイツのフランクフルトにあるNeonのデータベースに保存されます。パスワードのメールもNeonが送信します。サイトはVercelで公開され、国旗はflagcdn.com、フォントとアプリの一部はGoogleから提供されます。ほかのサイトと同じように、これらのサービスにはIPアドレスが伝わります。',
    privacyDeleteTitle: 'データの削除',
    privacyDelete:
        'ログインしてプロフィールを開き、「アカウントを削除」を選んでください。アカウント、ログイン情報、スコア、公開名はすぐに削除されます。データベースのバックアップには、一定期間コピーが残ることがあります。',
  );
}
