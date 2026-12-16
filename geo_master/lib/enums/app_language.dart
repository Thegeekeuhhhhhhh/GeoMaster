enum AppLanguage {
  english('English', '🇬🇧', 'eng'),
  french('Français', '🇫🇷', 'fra'),
  spanish('Español', '🇪🇸', 'spa'),
  german('Deutsch', '🇩🇪', 'deu'),
  portuguese('Português', '🇵🇹', 'por'),
  russian('Русский', '🇷🇺', 'rus'),
  japanese('日本語', '🇯🇵', 'jpn');

  final String label;
  final String flag;
  final String translationKey;

  const AppLanguage(this.label, this.flag, this.translationKey);
}
