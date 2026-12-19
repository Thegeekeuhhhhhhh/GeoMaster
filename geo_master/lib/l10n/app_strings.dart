import '../enums/app_language.dart';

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
  });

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
    usDescription: 'Find every states of the USA',
    mapGuessTitle: 'Countries',
    mapGuessDescription: 'Find every countries on the map',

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
    usTitle: 'Etats des Etats-Unis',
    usDescription: 'Apprendre le nom des états des Etats-Unis',
    mapGuessTitle: 'Pays du monde',
    mapGuessDescription: 'Apprendre à restituer tous les pays du monde',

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
    usTitle: 'TODO',
    usDescription: 'TODO',
    mapGuessTitle: 'TODO',
    mapGuessDescription: 'TODO',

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
    usTitle: 'TODO',
    usDescription: 'TODO',
    mapGuessTitle: 'TODO',
    mapGuessDescription: 'TODO',

    quizTitle: 'Flaggen der Welt',
    quizQuestion: 'Zu welchem Land gehört diese Flagge?',
    capitalsQuestion: 'Was ist die Hauptstadt dieses Landes?',
    score: 'Punkte',
    next: 'Nächste →',
    seeResults: 'Ergebnisse',
    loading: 'Länder werden geladen…',
    retry: 'Erneut versuchen',
    doneTitle: 'Quiz abgeschlossen!',
    scored: 'Du hast',
    outOf: 'von',
    backHome: 'Zur Startseite',
    playAgain: 'Nochmal spielen',

    language: 'Sprache',
    lightTheme: 'Helles Design',
    profile: 'Profil',
    correct: 'Richtig!',
    incorrect: 'Falsch. Die richtige Antwort ist:',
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
    usTitle: 'TODO',
    usDescription: 'TODO',
    mapGuessTitle: 'TODO',
    mapGuessDescription: 'TODO',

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
  );
}
