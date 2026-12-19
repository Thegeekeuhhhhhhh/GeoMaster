// Theme saved by SettingsService (shared_preferences stores it as JSON).
// Not inline: the Content-Security-Policy only allows script files.
const savedTheme = localStorage.getItem('flutter.theme');
if (savedTheme === '"light"' || savedTheme === '"dark"') {
  document.documentElement.style.colorScheme = JSON.parse(savedTheme);
}
