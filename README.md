# GeoMaster

[![CI](https://github.com/Thegeekeuhhhhhhh/GeoMaster/actions/workflows/dart.yml/badge.svg)](https://github.com/Thegeekeuhhhhhhh/GeoMaster/actions/workflows/dart.yml)

Learn geography one quiz at a time. GeoMaster is a Flutter app backed by [Neon](https://neon.com) (Postgres, Auth and Data API).

## Features

- **Flags of the World:** match a flag to its country.
- **World Capitals:** match a country to its capital.
- **Neighbours:** find the country that shares a border with another.
- **US State Capitals:** match a state to its capital.
- **Countries:** type every country you can and watch the map fill in.
- **US States:** type every state on the US map.
- **Phone Codes:** click the country behind each calling code.
- **Country in 7 Tries:** each guess tells you what it has in common with the secret country, how far it is and in which direction.
- **Mystery Country:** seven clues, from the continent to the flag. The fewer you need, the more points you get. There is also a country of the day.
- **Border Journey:** go from one country to another, one neighbour at a time.
- **Higher or Lower:** which country has more people, or more land? One mistake ends the game.
- **Flashcards:** learn flags, capitals or places on the map. Cards you miss come back sooner. The progress stays in your browser.
- **Two modes:** type the names or click on the map (Countries, US States), choose or type the answer (Flags, Capitals, US State Capitals).
- **Game options:** choose the number of questions, and one continent in most games. Only the standard game of each mode saves a score.
- **Scores:** sign in to save your best scores and history.
- **Leaderboard:** join with a public name you choose, compare your best scores in each quiz, and leave at any time. Equal scores are ranked by time.
- **Quiz timer:** every quiz is timed. You can hide the timer.
- **7 languages:** English, French, Spanish, German, Portuguese, Russian and Japanese.

In the Countries quiz, answers count as you type, in any supported language. Shortcuts such as `USA` or `RDC` work too. If a shortcut also starts another country's name (`UK` / `Ukraine`), press Enter to confirm it.

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) (Dart 3.11.5 or later) and a Neon project, [set up as below](#database).

```bash
git clone https://github.com/Thegeekeuhhhhhhh/GeoMaster.git
cd GeoMaster/geo_master
flutter pub get
flutter run -d chrome --web-port 3000 \
  --dart-define=NEON_AUTH_URL=<auth url> \
  --dart-define=NEON_DATA_API_URL=<data api url>
```

| Variable | Where to find it |
| --- | --- |
| `NEON_AUTH_URL` | Neon Console > Auth > Configuration |
| `NEON_DATA_API_URL` | Neon Console > Data API |

The app reads these values at build time only. It does not load a `.env` file.

### Build and test

```bash
flutter test
flutter build web --release \
  --dart-define=NEON_AUTH_URL=<auth url> \
  --dart-define=NEON_DATA_API_URL=<data api url>
```

CI runs on every pull request and push to `main`. To run the same checks before pushing:

```bash
dart format lib test
flutter analyze --no-fatal-infos
flutter test
```

Only the `web` platform folder is in git. For another platform:

1. Run `flutter create . --platforms <platform>` (`android`, `ios`, `macos`, `windows` or `linux`).
2. Delete the `test/widget_test.dart` template it adds, which fails with this app.
3. Run the build command with `apk`, `appbundle`, `ios`, `macos`, `windows` or `linux` instead of `web`, and the same `--dart-define` values.

Google, GitHub and Discord sign-in only work on the web for now.

## Database

1. Create a Neon project with a database named `geomaster`.
2. Enable Neon Auth on the branch and the Data API on the database.
3. Run [`neon/schema.sql`](neon/schema.sql) to create the tables and access rules.
4. Load the reference data from [`data/`](data). From the repository root, with `psql`:

```sql
\set countries `cat data/countries_data.json`
INSERT INTO countries_data SELECT * FROM jsonb_populate_recordset(NULL::countries_data, :'countries');
\set states `cat data/us_states_data.json`
INSERT INTO us_states_data SELECT * FROM jsonb_populate_recordset(NULL::us_states_data, :'states');
```

| Table | Content | Export |
| --- | --- | --- |
| `countries_data` | Countries and territories, with translations, capitals and aliases | [`countries_data.json`](data/countries_data.json) |
| `us_states_data` | US states and their capitals | [`us_states_data.json`](data/us_states_data.json) |
| `best_scores`, `score_history` | Player scores, readable only by their owner | Not exported |
| `public_names` | Names of the players who joined the leaderboard. Everyone reads the leaderboard through the `leaderboard()` function | Not exported |

### Migrations

`neon/schema.sql` and the exports are for new databases, and already include every change. On an existing database, run the files in [`neon/migrations/`](neon/migrations) that you have not run yet, in order.

### Updating the data

The exports are snapshots: update them when the database changes. The app caches countries for two days, so data changes can take that long to reach players.

`geo_master/assets/facts.json` has the names of languages and currencies, from [Unicode CLDR](https://cldr.unicode.org), and the coordinates of the countries, from [mledoze/countries](https://github.com/mledoze/countries) (ODbL).

### Sign-in providers

Players can sign in with email, Google, GitHub or Discord. GitHub and Discord each need their own OAuth app:

1. Create the app:
   - **GitHub:** go to Settings > Developer settings > OAuth Apps > New OAuth App. Set the homepage to your site, and the authorization callback URL to `<NEON_AUTH_URL>/callback/github`.
   - **Discord:** create an application in the [Developer Portal](https://discord.com/developers/applications). Under OAuth2, add the redirect `<NEON_AUTH_URL>/callback/discord`.
2. In the Neon Console, go to Settings > Auth > OAuth providers, add the provider, and paste the client ID and secret. Never put the secret in this repository.
3. On the same page, add your site (for example `https://example.com`) to the trusted domains. Without it, Neon Auth rejects sign-ins and password reset links from that site.

Google works out of the box with Neon's shared keys, which are for development only. Add your own Google client before going live.

### Adding a language

1. Add it to `lib/enums/app_language.dart`, with its three-letter translation key.
2. Add its interface text to `lib/l10n/app_strings.dart`.
3. Add that key to `translations` and `capitalTranslations` for every country, then update the export.

`flutter test` checks that every country in the export is translated.

## Project structure

```
data/         Exports of the reference tables
neon/         Database schema and migrations
geo_master/   Flutter app
  lib/pages/      Screens
  lib/widgets/    Screen logic and shared widgets
  lib/services/   Auth, database, scores, cache
  lib/models/     Country and USState
  lib/l10n/       Interface text
  test/           Tests
```

## License

[MIT](LICENSE)
