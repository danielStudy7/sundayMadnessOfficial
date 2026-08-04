# Sunday Madness Official

Offizielle Flutter-App für Sunday Madness — deploybar auf Android, iOS, Web, Windows, macOS und Linux.

## Voraussetzungen

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable, >= 3.44)
- Git
- Plattform-spezifische Toolchains je nach Ziel (siehe `flutter doctor`)

## Erste Schritte

```bash
git clone <repository-url>
cd sundayMadnessOfficial
flutter pub get
make run-dev
```

## Architektur

Feature-first mit klarer Trennung der Schichten:

```
lib/
├── main.dart                         # Einstiegspunkt
├── app/                              # App-Shell (Bootstrap, Router, MaterialApp)
│   ├── app.dart
│   ├── bootstrap.dart
│   └── router/
├── core/                             # App-weite Bausteine (kein Feature-Code)
│   ├── config/                       # Umgebung & App-Konfiguration
│   ├── constants/
│   ├── theme/
│   └── widgets/                      # Wiederverwendbare UI-Komponenten
└── features/                         # Feature-Module
    └── <feature>/
        ├── presentation/             # Pages, Widgets, State
        │   ├── pages/
        │   └── widgets/
        ├── domain/                   # Entities, Repository-Interfaces
        └── data/                     # Repository-Implementierungen, APIs
```

**Regeln für neue Features**

1. Jedes Feature bekommt einen eigenen Ordner unter `features/`.
2. Feature-übergreifende Logik gehört nach `core/`, nicht in andere Features.
3. Routing wird zentral in `app/router/` registriert.
4. Tests spiegeln die `lib/`-Struktur unter `test/`.

## Projektstruktur (Repository)

```
sundayMadnessOfficial/
├── lib/                              # Dart-Quellcode
├── test/                             # Tests (spiegelt lib/)
├── assets/                           # Bilder, Icons
├── supabase/                         # Supabase-Projekt (Migrationen, Edge Functions)
├── config/env/                       # Build-Umgebungen (dart-define)
├── scripts/                          # Build-Skripte
├── android/ ios/ web/ macos/         # Plattform-Projekte (Flutter-Standard)
│   windows/ linux/
├── .github/workflows/                # CI/CD
├── Makefile                          # Kurzbefehle
└── pubspec.yaml
```

## Umgebungen

| Datei | Zweck |
|-------|-------|
| `config/env/dev.json` | Lokale Entwicklung |
| `config/env/staging.json` | Staging |
| `config/env/prod.json` | Produktion |

```bash
flutter run --dart-define-from-file=config/env/dev.json
```

Variablen: `ENVIRONMENT`, `APP_NAME`, sowie Supabase/SSO:  
`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`

Siehe `config/env/example.json` für ein vollständiges Beispiel.

## Backend (Supabase)

Die App nutzt **Supabase** als Backend: **Supabase Auth** (E-Mail/Passwort, Google, Apple), **Postgres** mit Row Level Security und **Edge Functions**. Session-State läuft über **flutter_riverpod**, geschützte Routen über **go_router**-Redirects.

Die Supabase-Projektdefinition liegt im Repo:

```
supabase/
├── config.toml                        # Projekt-/Auth-Konfiguration (lokale Entwicklung)
├── migrations/                        # SQL-Migrationen (profiles-Tabelle, RLS, Signup-Trigger)
└── functions/
    └── delete_user_account/           # Edge Function: Konto-Löschung (Service-Role bleibt serverseitig)
```

### Feature-Struktur

```
lib/features/auth/
├── domain/          # AppUser, AppRole, AuthRepository, AuthAuthorizationService
├── data/            # SupabaseAuthRepository, Mapper, Secure Session Store
└── presentation/    # Login, Registrierung, Passwort vergessen, Provider
```

**Rollen & Berechtigungen:** `AppUser.roles` und `permissions` werden aus den `app_metadata` des Supabase-JWT gelesen (Standard: `user`) — nur serverseitig änderbar. `AuthAuthorizationService` ist der zentrale Hook für späteres RBAC — ohne Admin-UI.

**Konto verknüpfen:** `AuthRepository.linkWithGoogle()` / `linkWithApple()` sind implementiert (`linkIdentityWithIdToken`); UI dafür folgt in den Kontoeinstellungen.

**Konto löschen:** läuft über die Edge Function `delete_user_account`, damit der Service-Role-Key niemals in die App gelangt (App-Store-Anforderung).

### Einmalige Einrichtung

1. **Supabase-Projekt** auf [supabase.com](https://supabase.com) anlegen; `SUPABASE_URL` und `SUPABASE_ANON_KEY` (Project Settings → API) in `config/env/<env>.json` eintragen (Vorlage: `config/env/example.json`).
2. **Auth-Provider** im Dashboard aktivieren: E-Mail/Passwort (mit *Confirm email*), Google, Apple.
3. **Google Sign-In:** OAuth-Client-IDs in der Google Cloud Console anlegen; Web-Client-ID in `GOOGLE_WEB_CLIENT_ID`, iOS-Client-ID in `GOOGLE_IOS_CLIENT_ID` eintragen. Im Supabase-Dashboard die Web-Client-ID beim Google-Provider hinterlegen und **Skip nonce check** aktivieren (für iOS). Für iOS das `REVERSED_CLIENT_ID`-URL-Scheme in `Info.plist` eintragen.
4. **Apple:** Services ID / Key in der Apple Developer Console anlegen; Supabase-Apple-Provider mit Team ID, Key ID und Private Key konfigurieren. In Xcode die **Sign in with Apple** Capability aktivieren (`ios/Runner/Runner.entitlements` ist im Repo vorbereitet).
5. **Datenbank & Functions deployen** (benötigt die [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started)):

```bash
supabase login
supabase link --project-ref <project-ref>
supabase db push                                # Migrationen (profiles, RLS, Trigger)
supabase functions deploy delete_user_account   # Edge Function für Konto-Löschung
```

Lokale Entwicklung ohne Cloud-Projekt: `supabase start` (Docker) — URL und Anon-Key aus der CLI-Ausgabe in `config/env/dev.json` übernehmen.

### Entwicklung & Tests

```bash
make get
make analyze
make test
make run-dev   # erfordert gültige Supabase-Konfiguration für echte Anmeldung
```

Widget-Tests verwenden `FakeAuthRepository` (siehe `test/helpers/fake_auth_repository.dart`) — ohne Supabase-Initialisierung.

## Entwicklung

```bash
make get          # Abhängigkeiten
make analyze      # Statische Analyse
make test         # Tests
make run-dev      # App starten (Dev)
make run-staging  # App starten (Staging)
make run-prod     # App starten (Prod)
```

Launch-Konfigurationen: `.vscode/launch.json`

## Builds

```bash
ENV_FILE=config/env/prod.json ./scripts/build.sh web
make build-prod
```

Artefakte: `build/artifacts/`

## CI/CD

GitHub Actions (`.github/workflows/ci.yml`): Analyze, Test, Web- & Android-Build.

## Lizenz

Noch nicht festgelegt.
