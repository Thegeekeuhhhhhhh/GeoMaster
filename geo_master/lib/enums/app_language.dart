enum AppLanguage {
  english('English', '🇬🇧', 'eng', 'en'),
  french('Français', '🇫🇷', 'fra', 'fr'),
  spanish('Español', '🇪🇸', 'spa', 'es'),
  german('Deutsch', '🇩🇪', 'deu', 'de'),
  portuguese('Português', '🇵🇹', 'por', 'pt'),
  russian('Русский', '🇷🇺', 'rus', 'ru'),
  japanese('日本語', '🇯🇵', 'jpn', 'ja');

  final String label;
  final String flag;
  final String translationKey;
  final String localeCode;

  const AppLanguage(
    this.label,
    this.flag,
    this.translationKey,
    this.localeCode,
  );
}
