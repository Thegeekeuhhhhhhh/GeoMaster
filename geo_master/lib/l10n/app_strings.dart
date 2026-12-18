import '../enums/app_language.dart';
import '../services/settings_service.dart';

class AppStrings {
  // Common
  final String soon;
  final String tagline;
  final String welcomeTitle;
  final String welcomeSubtitle;

  // Home
  final String topicsHeader;
  final String flagsTitle;
  final String flagsDesc;
  final String capitalsTitle;
  final String capitalsDesc;
  final String continentsTitle;
  final String continentsDesc;
  final String usTitle;
  final String usDescription;
  final String mapGuessTitle;
  final String mapGuessDescription;

  // Quiz
  final String quizTitle;
  final String quizQuestion;
  final String capitalsQuestion;
  final String score;
  final String next;
  final String seeResults;
  final String loading;
  final String retry;
  final String doneTitle;
  final String scored;
  final String outOf;
  final String backHome;
  final String playAgain;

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
  final String close;
  final String guessed;
  final String guessedAll;
  final String worldMap;
  final String countriesMissed;
  final String countryHint;
  final String countryName;
  final String countryExample;
  final String usMap;
  final String statesMissed;
  final String stateHint;
  final String stateName;
  final String stateExample;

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

  const AppStrings({
    required this.soon,
    required this.tagline,
    required this.welcomeTitle,
    required this.welcomeSubtitle,

    required this.topicsHeader,
    required this.flagsTitle,
    required this.flagsDesc,
    required this.capitalsTitle,
    required this.capitalsDesc,
    required this.continentsTitle,
    required this.continentsDesc,
    required this.usTitle,
    required this.usDescription,
    required this.mapGuessTitle,
    required this.mapGuessDescription,

    required this.quizTitle,
    required this.quizQuestion,
    required this.capitalsQuestion,
    required this.score,
    required this.next,
    required this.seeResults,
    required this.loading,
    required this.retry,
    required this.doneTitle,
    required this.scored,
    required this.outOf,
    required this.backHome,
    required this.playAgain,

    required this.language,
    required this.lightTheme,
    required this.profile,
    required this.correct,
    required this.incorrect,

    required this.perfectScore,
    required this.continueButton,
    required this.saveScoreTitle,
    required this.skipForNow,

    required this.giveUp,
    required this.giveUpQuestion,
    required this.giveUpWarning,
    required this.leaveQuestion,
    required this.leaveWarning,
    required this.leave,
    required this.keepPlaying,
    required this.missed,
    required this.smallCountry,
    required this.close,
    required this.guessed,
    required this.guessedAll,
    required this.worldMap,
    required this.countriesMissed,
    required this.countryHint,
    required this.countryName,
    required this.countryExample,
    required this.usMap,
    required this.statesMissed,
    required this.stateHint,
    required this.stateName,
    required this.stateExample,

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
    soon: 'Soon',
    tagline: 'Explore the world, one quiz at a time.',
    welcomeTitle: 'Welcome, Explorer!',
    welcomeSubtitle: 'Start a topic below to begin your journey.',

    topicsHeader: 'Topics',
    flagsTitle: 'Flags of the World',
    flagsDesc: 'Can you match the flag to its country?',
    capitalsTitle: 'World Capitals',
    capitalsDesc: 'Test your knowledge of capital cities.',
    continentsTitle: 'Continents & Oceans',
    continentsDesc: 'Learn the major landmasses and seas.',
    usTitle: 'US States',
    usDescription: 'Find every state of the USA',
    mapGuessTitle: 'Countries',
    mapGuessDescription: 'Find every country on the map',

    quizTitle: 'Flags of the World',
    quizQuestion: 'Which country does this flag belong to?',
    capitalsQuestion: 'What is the capital of this country?',
    score: 'Score',
    next: 'Next →',
    seeResults: 'See Results',
    loading: 'Loading countries…',
    retry: 'Retry',
    doneTitle: 'Quiz Complete!',
    scored: 'You scored',
    outOf: 'out of',
    backHome: 'Back to Home',
    playAgain: 'Play Again',

    language: 'Language',
    lightTheme: 'Light theme',
    profile: 'Profile',
    correct: 'Correct!',
    incorrect: 'Wrong. The answer was:',

    perfectScore: 'Perfect score!',
    continueButton: 'Continue',
    saveScoreTitle: 'Save your score?',
    skipForNow: 'Skip for now',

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
    close: 'Close',
    guessed: 'Guessed',
    guessedAll: 'You guessed them all!',
    worldMap: 'World map',
    countriesMissed: 'Countries you missed',
    countryHint: 'Type the name of any country',
    countryName: 'Country name',
    countryExample: 'e.g. France',
    usMap: 'Map of the US states',
    statesMissed: 'States you missed',
    stateHint: 'Type the name of any US state',
    stateName: 'State name',
    stateExample: 'e.g. California',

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
  );

  static const _fr = AppStrings(
    soon: 'Bientôt',
    tagline: 'Explore le monde, un quiz à la fois.',
    welcomeTitle: 'Bienvenue, Explorateur !',
    welcomeSubtitle: 'Commence un sujet ci-dessous pour partir à l\'aventure.',

    topicsHeader: 'Sujets',
    flagsTitle: 'Drapeaux du Monde',
    flagsDesc: 'Sauras-tu associer le drapeau à son pays ?',
    capitalsTitle: 'Capitales du Monde',
    capitalsDesc: 'Teste tes connaissances sur les capitales.',
    continentsTitle: 'Continents & Océans',
    continentsDesc: 'Apprends les grandes terres et les mers.',
    usTitle: 'États des États-Unis',
    usDescription: 'Trouve tous les États des États-Unis',
    mapGuessTitle: 'Pays du monde',
    mapGuessDescription: 'Trouve tous les pays sur la carte',

    quizTitle: 'Drapeaux du Monde',
    quizQuestion: 'À quel pays appartient ce drapeau ?',
    capitalsQuestion: 'Quelle est la capitale de ce pays ?',
    score: 'Score',
    next: 'Suivant →',
    seeResults: 'Voir les résultats',
    loading: 'Chargement des pays…',
    retry: 'Réessayer',
    doneTitle: 'Quiz terminé !',
    scored: 'Tu as obtenu',
    outOf: 'sur',
    backHome: 'Retour à l\'accueil',
    playAgain: 'Rejouer',

    language: 'Langue',
    lightTheme: 'Thème clair',
    profile: 'Profil',
    correct: 'Bonne réponse !',
    incorrect: 'Mauvaise réponse. Il fallait choisir :',

    perfectScore: 'Score parfait !',
    continueButton: 'Continuer',
    saveScoreTitle: 'Enregistrer ton score ?',
    skipForNow: 'Plus tard',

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
    close: 'Fermer',
    guessed: 'Trouvés',
    guessedAll: 'Tu les as tous trouvés !',
    worldMap: 'Carte du monde',
    countriesMissed: 'Pays manqués',
    countryHint: 'Écris le nom de n\'importe quel pays',
    countryName: 'Nom du pays',
    countryExample: 'par ex. France',
    usMap: 'Carte des États des États-Unis',
    statesMissed: 'États manqués',
    stateHint: 'Écris en anglais le nom de n\'importe quel État américain',
    stateName: 'Nom de l\'État',
    stateExample: 'par ex. California',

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
  );

  static const _es = AppStrings(
    soon: 'Próximamente',
    tagline: 'Explora el mundo, un quiz a la vez.',
    welcomeTitle: '¡Bienvenido, Explorador!',
    welcomeSubtitle: 'Empieza un tema abajo para comenzar tu viaje.',

    topicsHeader: 'Temas',
    flagsTitle: 'Banderas del Mundo',
    flagsDesc: '¿Puedes asociar la bandera con su país?',
    capitalsTitle: 'Capitales del Mundo',
    capitalsDesc: 'Pon a prueba tu conocimiento de capitales.',
    continentsTitle: 'Continentes y Océanos',
    continentsDesc: 'Aprende las grandes masas terrestres y mares.',
    usTitle: 'Estados de EE. UU.',
    usDescription: 'Encuentra todos los estados de EE. UU.',
    mapGuessTitle: 'Países',
    mapGuessDescription: 'Encuentra todos los países en el mapa',

    quizTitle: 'Banderas del Mundo',
    quizQuestion: '¿A qué país pertenece esta bandera?',
    capitalsQuestion: '¿Cuál es la capital de este país?',
    score: 'Puntuación',
    next: 'Siguiente →',
    seeResults: 'Ver resultados',
    loading: 'Cargando países…',
    retry: 'Reintentar',
    doneTitle: '¡Quiz completo!',
    scored: 'Obtuviste',
    outOf: 'de',
    backHome: 'Volver al inicio',
    playAgain: 'Jugar de nuevo',

    language: 'Idioma',
    lightTheme: 'Tema claro',
    profile: 'Perfil',
    correct: '¡Correcto!',
    incorrect: 'Incorrecto. La respuesta era:',

    perfectScore: '¡Puntuación perfecta!',
    continueButton: 'Continuar',
    saveScoreTitle: '¿Guardar tu puntuación?',
    skipForNow: 'Ahora no',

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
    close: 'Cerrar',
    guessed: 'Acertados',
    guessedAll: '¡Los acertaste todos!',
    worldMap: 'Mapa del mundo',
    countriesMissed: 'Países que te faltaron',
    countryHint: 'Escribe el nombre de cualquier país',
    countryName: 'Nombre del país',
    countryExample: 'p. ej. Francia',
    usMap: 'Mapa de los estados de EE. UU.',
    statesMissed: 'Estados que te faltaron',
    stateHint: 'Escribe en inglés el nombre de cualquier estado de EE. UU.',
    stateName: 'Nombre del estado',
    stateExample: 'p. ej. California',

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
  );

  static const _de = AppStrings(
    soon: 'Demnächst',
    tagline: 'Erkunde die Welt, ein Quiz nach dem anderen.',
    welcomeTitle: 'Willkommen, Entdecker!',
    welcomeSubtitle: 'Wähle unten ein Thema, um deine Reise zu beginnen.',

    topicsHeader: 'Themen',
    flagsTitle: 'Flaggen der Welt',
    flagsDesc: 'Kannst du die Flagge dem Land zuordnen?',
    capitalsTitle: 'Hauptstädte der Welt',
    capitalsDesc: 'Teste dein Wissen über Hauptstädte.',
    continentsTitle: 'Kontinente & Ozeane',
    continentsDesc: 'Lerne die großen Landmassen und Meere.',
    usTitle: 'US-Bundesstaaten',
    usDescription: 'Finde alle Bundesstaaten der USA',
    mapGuessTitle: 'Länder',
    mapGuessDescription: 'Finde alle Länder auf der Karte',

    quizTitle: 'Flaggen der Welt',
    quizQuestion: 'Zu welchem Land gehört diese Flagge?',
    capitalsQuestion: 'Was ist die Hauptstadt dieses Landes?',
    score: 'Punkte',
    next: 'Nächste →',
    seeResults: 'Ergebnisse',
    loading: 'Länder werden geladen…',
    retry: 'Erneut versuchen',
    doneTitle: 'Quiz abgeschlossen!',
    scored: 'Du hast erreicht:',
    outOf: 'von',
    backHome: 'Zur Startseite',
    playAgain: 'Nochmal spielen',

    language: 'Sprache',
    lightTheme: 'Helles Design',
    profile: 'Profil',
    correct: 'Richtig!',
    incorrect: 'Falsch. Die richtige Antwort ist:',

    perfectScore: 'Volle Punktzahl!',
    continueButton: 'Weiter',
    saveScoreTitle: 'Deine Punkte speichern?',
    skipForNow: 'Jetzt nicht',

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
    close: 'Schließen',
    guessed: 'Gefunden',
    guessedAll: 'Du hast alle gefunden!',
    worldMap: 'Weltkarte',
    countriesMissed: 'Fehlende Länder',
    countryHint: 'Gib den Namen eines beliebigen Landes ein',
    countryName: 'Name des Landes',
    countryExample: 'z. B. Frankreich',
    usMap: 'Karte der US-Bundesstaaten',
    statesMissed: 'Fehlende Bundesstaaten',
    stateHint: 'Gib den englischen Namen eines beliebigen US-Bundesstaates ein',
    stateName: 'Name des Bundesstaates',
    stateExample: 'z. B. California',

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
  );

  static const _pt = AppStrings(
    soon: 'Em breve',
    tagline: 'Explora o mundo, um quiz de cada vez.',
    welcomeTitle: 'Bem-vindo, Explorador!',
    welcomeSubtitle: 'Começa um tema abaixo para iniciar a tua jornada.',

    topicsHeader: 'Tópicos',
    flagsTitle: 'Bandeiras do Mundo',
    flagsDesc: 'Consegues associar a bandeira ao seu país?',
    capitalsTitle: 'Capitais do Mundo',
    capitalsDesc: 'Testa os teus conhecimentos sobre capitais.',
    continentsTitle: 'Continentes e Oceanos',
    continentsDesc: 'Aprende as grandes massas terrestres e mares.',
    usTitle: 'Estados dos EUA',
    usDescription: 'Encontra todos os estados dos EUA',
    mapGuessTitle: 'Países',
    mapGuessDescription: 'Encontra todos os países no mapa',

    quizTitle: 'Bandeiras do Mundo',
    quizQuestion: 'A que país pertence esta bandeira?',
    capitalsQuestion: 'Qual é a capital deste país?',
    score: 'Pontuação',
    next: 'Próxima →',
    seeResults: 'Ver resultados',
    loading: 'A carregar países…',
    retry: 'Tentar novamente',
    doneTitle: 'Quiz concluído!',
    scored: 'Obtiveste',
    outOf: 'de',
    backHome: 'Voltar ao início',
    playAgain: 'Jogar novamente',

    language: 'Idioma',
    lightTheme: 'Tema claro',
    profile: 'Perfil',
    correct: 'Correto!',
    incorrect: 'Errado. A resposta era:',

    perfectScore: 'Pontuação perfeita!',
    continueButton: 'Continuar',
    saveScoreTitle: 'Guardar a tua pontuação?',
    skipForNow: 'Agora não',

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
    close: 'Fechar',
    guessed: 'Acertados',
    guessedAll: 'Acertaste em todos!',
    worldMap: 'Mapa do mundo',
    countriesMissed: 'Países que te faltaram',
    countryHint: 'Escreve o nome de qualquer país',
    countryName: 'Nome do país',
    countryExample: 'por ex. França',
    usMap: 'Mapa dos estados dos EUA',
    statesMissed: 'Estados que te faltaram',
    stateHint: 'Escreve em inglês o nome de qualquer estado dos EUA',
    stateName: 'Nome do estado',
    stateExample: 'por ex. California',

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
  );

  static const _ru = AppStrings(
    soon: 'Скоро',
    tagline: 'Исследуй мир, викторина за викториной.',
    welcomeTitle: 'Добро пожаловать, путешественник!',
    welcomeSubtitle: 'Выбери тему ниже, чтобы начать путешествие.',

    topicsHeader: 'Темы',
    flagsTitle: 'Флаги мира',
    flagsDesc: 'Сможешь узнать страну по флагу?',
    capitalsTitle: 'Столицы мира',
    capitalsDesc: 'Проверь, как хорошо ты знаешь столицы.',
    continentsTitle: 'Континенты и океаны',
    continentsDesc: 'Изучи основные части суши и моря.',
    usTitle: 'Штаты США',
    usDescription: 'Найди все штаты США',
    mapGuessTitle: 'Страны',
    mapGuessDescription: 'Найди все страны на карте',

    quizTitle: 'Флаги мира',
    quizQuestion: 'Какой стране принадлежит этот флаг?',
    capitalsQuestion: 'Какая столица у этой страны?',
    score: 'Счёт',
    next: 'Далее →',
    seeResults: 'Результаты',
    loading: 'Загрузка стран…',
    retry: 'Повторить',
    doneTitle: 'Викторина завершена!',
    scored: 'Твой результат:',
    outOf: 'из',
    backHome: 'На главную',
    playAgain: 'Играть снова',

    language: 'Язык',
    lightTheme: 'Светлая тема',
    profile: 'Профиль',
    correct: 'Правильно!',
    incorrect: 'Неправильно. Верный ответ:',

    perfectScore: 'Идеальный результат!',
    continueButton: 'Продолжить',
    saveScoreTitle: 'Сохранить результат?',
    skipForNow: 'Не сейчас',

    giveUp: 'Сдаться',
    giveUpQuestion: 'Сдаться?',
    giveUpWarning: 'Игра закончится, и карта покажет пропущенные ответы.',
    leaveQuestion: 'Выйти из игры?',
    leaveWarning: 'Твой прогресс в этой игре будет потерян.',
    leave: 'Выйти',
    keepPlaying: 'Продолжить игру',
    missed: 'Пропущенные',
    smallCountry: 'Маленькая страна',
    close: 'Закрыть',
    guessed: 'Угаданные',
    guessedAll: 'Всё угадано!',
    worldMap: 'Карта мира',
    countriesMissed: 'Пропущенные страны',
    countryHint: 'Введи название любой страны',
    countryName: 'Название страны',
    countryExample: 'например, Франция',
    usMap: 'Карта штатов США',
    statesMissed: 'Пропущенные штаты',
    stateHint: 'Введи название любого штата США на английском',
    stateName: 'Название штата',
    stateExample: 'например, California',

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
  );

  static const _ja = AppStrings(
    soon: '近日公開',
    tagline: 'クイズで世界を探検しよう。',
    welcomeTitle: 'ようこそ、探検家さん！',
    welcomeSubtitle: '下のトピックを選んで旅を始めましょう。',

    topicsHeader: 'トピック',
    flagsTitle: '世界の国旗',
    flagsDesc: '国旗からどの国か当てられますか？',
    capitalsTitle: '世界の首都',
    capitalsDesc: '首都の知識を試しましょう。',
    continentsTitle: '大陸と海洋',
    continentsDesc: '主な大陸と海を学びましょう。',
    usTitle: 'アメリカの州',
    usDescription: 'アメリカのすべての州を見つけよう',
    mapGuessTitle: '世界の国々',
    mapGuessDescription: '地図上のすべての国を見つけよう',

    quizTitle: '世界の国旗',
    quizQuestion: 'この国旗はどの国のものですか？',
    capitalsQuestion: 'この国の首都はどこですか？',
    score: 'スコア',
    next: '次へ →',
    seeResults: '結果を見る',
    loading: '国データを読み込み中…',
    retry: '再試行',
    doneTitle: 'クイズ終了！',
    scored: 'スコア：',
    outOf: '/',
    backHome: 'ホームに戻る',
    playAgain: 'もう一度プレイ',

    language: '言語',
    lightTheme: 'ライトテーマ',
    profile: 'プロフィール',
    correct: '正解！',
    incorrect: '不正解。正解は：',

    perfectScore: '満点です！',
    continueButton: '続ける',
    saveScoreTitle: 'スコアを保存しますか？',
    skipForNow: '今はしない',

    giveUp: 'あきらめる',
    giveUpQuestion: 'あきらめますか？',
    giveUpWarning: 'ゲームが終了し、答えられなかった場所が地図に表示されます。',
    leaveQuestion: 'ゲームをやめますか？',
    leaveWarning: 'このゲームの進行状況は失われます。',
    leave: 'やめる',
    keepPlaying: '続ける',
    missed: '未正解',
    smallCountry: '小さな国',
    close: '閉じる',
    guessed: '正解済み',
    guessedAll: 'すべて正解しました！',
    worldMap: '世界地図',
    countriesMissed: '答えられなかった国',
    countryHint: '好きな国の名前を入力しよう',
    countryName: '国名',
    countryExample: '例：フランス',
    usMap: 'アメリカの州の地図',
    statesMissed: '答えられなかった州',
    stateHint: '好きなアメリカの州の名前を英語で入力しよう',
    stateName: '州名',
    stateExample: '例：California',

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
  );
}
