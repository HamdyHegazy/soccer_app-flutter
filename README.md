# The Final Whistle ⚽

**The Final Whistle** is a real-time football companion mobile application built with **Flutter**. It delivers live scores, daily fixtures across top European and international competitions, full league standings with qualification/relegation zones, and in-depth match details including goal timelines, head-to-head team statistics, and interactive tactical pitch lineups.

---

## 📱 Screenshots

| Fixtures | Standings | Match Overview |
| :---: | :---: | :---: |
| <img src="screenshots/fixtures.jpg" width="250" alt="Fixtures Screen" /> | <img src="screenshots/standings.jpg" width="250" alt="Standings Screen" /> | <img src="screenshots/match_overview.jpg" width="250" alt="Match Overview Tab" /> |

| Match Statistics | Tactical Lineups |
| :---: | :---: |
| <img src="screenshots/match_stats.jpg" width="250" alt="Match Statistics Tab" /> | <img src="screenshots/match_lineups.jpg" width="250" alt="Match Lineups Tab" /> |

---

## ✨ Features

### Core Features
* **Onboarding & Form Validation:** First-time users enter their display name (validated with `Form`, `TextFormField`, and `GlobalKey<FormState>`) and optionally pick their favorite leagues.
* **Declarative Navigation & Route Guard (`go_router`):** Multi-screen navigation using `StatefulShellRoute.indexedStack` for persistent bottom tabs, data passing via route parameters and `extra`, and a `redirect` route guard ensuring users complete onboarding before accessing the main app.
* **Daily Fixtures & Live Scores:** Browse matches by date (`Yesterday`, `Today`, `Tomorrow`, or any custom date), grouped by competition with favorite leagues pinned at the top and automatic background live-score polling every 2 minutes.
* **League Standings & Qualification Zones:** Switch seamlessly between major leagues (Premier League, La Liga, Serie A, Bundesliga, Ligue 1, Champions League, Europa League) with color-coded qualification/relegation indicators and a dynamic zone legend.
* **Match Details (`Overview`, `Statistics`, `Lineups`):**
  * **Overview:** Centered vertical match timeline with goal scorers, assists, penalties, and half-time score dividers.
  * **Statistics:** Split comparison bars for possession, total shots, shots on target, corners, fouls, passes, and more.
  * **Lineups:** Custom-painted football pitch (`CustomPainter` + `Stack`) rendering starting XIs by tactical formation alongside full substitute lists.
* **Persistent Local Storage (`shared_preferences`):** Persists the user's name, onboarding completion status, starred favorite leagues, last viewed standings table, and selected theme mode across app restarts.
* **Robust Networking & Error Handling (`dio`):** Typed `ApiException` mapping `DioException` types (timeouts, no internet connection, HTTP status codes, rate limits) to clear user-friendly messages with **Retry** buttons, loading spinners, and empty states.

### Bonus Features Implemented
* **Dark & Light Theme Switching:** Centralized `AppTheme` and custom `ThemeExtension` (`AppPalette`) with instant theme toggling persisted locally.
* **Pull-to-Refresh:** Supported on both Fixtures and Standings screens via `RefreshIndicator`.
* **Custom Typography:** Styled with `google_fonts` (`Inter`).

---

## 🧠 State Management (`flutter_bloc` / `Cubit`)

### Package Used
* **`flutter_bloc` (`^8.1.6`)** & **`bloc` (`^8.1.4`)** — specifically using **`Cubit`**.

### Why `Cubit` Was Chosen
1. **Existing Architecture Continuity & Incremental Expansion:** The initial foundation of this application was built around `Cubit`. As the project evolved—adding new screens, richer GOAL API endpoints (match timelines, statistics, tactical pitch formations), local persistence, route guards, and a complete UI redesign—retaining and extending the existing `Cubit` architecture allowed clean, bug-free feature expansion without rewriting working business logic.
2. **Clean Separation of Concerns Without Boilerplate:** Unlike raw `Bloc` (which requires defining event classes for every action), `Cubit` exposes straightforward async methods (`loadDay()`, `select()`, `toggleFavorite()`, `loadStats()`) that emit immutable state objects. All networking, caching, timers, and storage calls live strictly inside Cubits and Services—keeping widgets purely declarative.
3. **Predictable Scoped Lifecycles:** Global app states (`SettingsCubit`, `FixturesCubit`, `StandingsCubit`) live at the root via `MultiBlocProvider`, while screen-specific state (`MatchDetailsCubit`) is created on demand inside the `go_router` route builder and automatically disposed (canceling live timers) when the user navigates back.

### How State Flows in the App

```text
User Action / Timer
       │
       ▼
UI Widget (calls context.read<MyCubit>().action())
       │
       ▼
Cubit (manages in-memory cache, loading/error transitions & timers)
       │
       ├──► GoalApiService ──► DioHelper (GET requests to GOAL API) ──► Model.fromJson()
       │
       └──► LocalStorage (SharedPreferences read/write)
       │
       ▼
Cubit emits new immutable State (e.g., FixturesState / Section<T>)
       │
       ▼
BlocBuilder (with buildWhen optimization) rebuilds only affected UI widgets
```

1. **`SettingsCubit` (`SettingsState`):**
   * **Responsibility:** Reads initial preferences synchronously from `LocalStorage` at startup (`userName`, `onboarded`, `favoriteLeagues`, `themeMode`).
   * **Flow:** When onboarding is submitted or a user stars a league / switches themes, `SettingsCubit` emits an updated `SettingsState` and persists changes to `SharedPreferences`. `MyApp` and `GoRouter` react immediately to update the theme and route guard.
2. **`FixturesCubit` (`FixturesState`):**
   * **Responsibility:** Fetches tracked league fixtures for the selected date in parallel via `GoalApiService`, caches completed days in memory (`_dayCache`) to avoid redundant API calls, and runs a periodic 2-minute `Timer` to merge `/v1/fixtures/live` updates when viewing today's matches.
   * **Flow:** Emits `LoadStatus.loading`, `LoadStatus.loaded`, or `LoadStatus.error` (with a human-readable `ApiException` message). `FixturesScreen` listens via `BlocBuilder` and groups matches by favorite leagues first.
3. **`StandingsCubit` (`StandingsState`):**
   * **Responsibility:** Manages a per-league cache (`Map<String, Section<List<StandingRow>>>`) and remembers the last selected league in `LocalStorage`.
   * **Flow:** Selecting a league pill updates `selected`, persists the league code, and lazy-loads that league's table only if not already cached (unless forced via pull-to-refresh or retry).
4. **`MatchDetailsCubit` (`MatchDetailsState`):**
   * **Responsibility:** Scoped to a single `MatchModel` passed via `go_router`. Holds three independent `Section<T>` wrappers (`goals`, `stats`, `lineups`) so each tab lazy-loads its own endpoint only when opened, saving daily API quota, while refreshing live goal events every minute during active matches.

---

## 📦 Packages Used

| Package | Purpose |
| :--- | :--- |
| `flutter_bloc` / `bloc` | State management using `Cubit` and `BlocBuilder` |
| `go_router` | Declarative routing, bottom shell navigation, data passing, and route guards |
| `dio` | HTTP client for REST API requests, timeouts, and error handling |
| `shared_preferences` | Persistent key-value local storage |
| `cached_network_image` | Caching and placeholder/error handling for team crests, league badges, and player photos |
| `google_fonts` | Custom `Inter` typography integrated with `ThemeData` |
| `intl` | Date/time formatting and UTC-to-local kickoff conversion |

---

## 🗂️ Project Structure

```text
lib/
├── main.dart                  # Entry point, Dio & LocalStorage init, MultiBlocProvider
├── core/
│   ├── network/               # DioHelper & ApiException error mapping
│   ├── router/                # GoRouter configuration & onboarding redirect guard
│   └── theme/                 # AppTheme, AppPalette ThemeExtension, zone colors
├── cubits/                    # SettingsCubit, FixturesCubit, StandingsCubit, MatchDetailsCubit, Section<T>
├── models/                    # Immutable data models with fromJson factories
├── services/                  # GoalApiService (REST calls) & LocalStorage (SharedPreferences)
├── screens/                   # OnboardingScreen, ShellScreen, FixturesScreen, StandingsScreen, MatchDetailsScreen
└── widgets/                   # Small, reusable UI components & details/ tab widgets
```

---

## 🚀 Getting Started

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/](https://github.com/)<your-username>/the-final-whistle.git
   cd the-final-whistle
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```
   *(Optional)* Pass a custom GOAL API key at runtime:
   ```bash
   flutter run --dart-define=GOAL_API_KEY=your_api_key_here
   ```
4. **Build a release APK:**
   ```bash
   flutter build apk --release
   ```

---

## 📥 Download APK

Check the **[Releases](../../releases)** section of this repository to download and install the latest `app-release.apk`.