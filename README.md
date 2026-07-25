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

Variablen: `ENVIRONMENT`, `APP_NAME`, `API_BASE_URL`, sowie Firebase/SSO:  
`FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_IOS_BUNDLE_ID`, `GOOGLE_WEB_CLIENT_ID`

Siehe `config/env/example.json` für ein vollständiges Beispiel.

## Authentifizierung

Die App nutzt **Firebase Authentication** (E-Mail/Passwort, Google, Apple) mit **flutter_riverpod** für Session-State und **go_router**-Redirects für geschützte Routen.

### Feature-Struktur

```
lib/features/auth/
├── domain/          # AppUser, AppRole, AuthRepository, AuthAuthorizationService
├── data/            # FirebaseAuthRepository, Mapper, Secure Session Store
└── presentation/    # Login, Registrierung, Passwort vergessen, Provider
```

**Rollen & Berechtigungen:** `AppUser.roles` und `permissions` werden aus Firebase Custom Claims gelesen (Standard: `user`). `AuthAuthorizationService` ist der zentrale Hook für späteres RBAC — ohne Admin-UI.

**Konto verknüpfen:** `AuthRepository.linkWithGoogle()` / `linkWithApple()` sind implementiert; UI dafür folgt in den Kontoeinstellungen.

### Einmalige Console-Einrichtung

1. **Firebase-Projekt** anlegen, Apps für Android, iOS und (optional) Web registrieren.
2. **Authentication** aktivieren: E-Mail/Passwort, Google, Apple.
3. **Android:** `google-services.json` nach `android/app/` legen (nicht committen).
4. **iOS:** `GoogleService-Info.plist` nach `ios/Runner/` legen; in Xcode **Sign in with Apple** Capability aktivieren (`ios/Runner/Runner.entitlements` ist im Repo vorbereitet).
5. **Google Sign-In:** OAuth-Web-Client-ID in `GOOGLE_WEB_CLIENT_ID` eintragen; für iOS ggf. `REVERSED_CLIENT_ID` als URL-Scheme in `Info.plist` (aus `GoogleService-Info.plist`).
6. **Apple:** Services ID / Key in Apple Developer Console; Firebase Apple-Provider mit Team ID, Key ID und Private Key konfigurieren.
7. **`config/env/<env>.json`:** Firebase-Felder aus der Console befüllen (Vorlage: `config/env/example.json`).

Alternativ: [FlutterFire CLI](https://firebase.flutter.dev/docs/overview) (`flutterfire configure`) — dann `lib/firebase_options.dart` erzeugen und Bootstrap anpassen, falls ihr die generierte Datei statt dart-define nutzen wollt.

### Entwicklung & Tests

```bash
make get
make analyze
make test
make run-dev   # erfordert gültige Firebase-Konfiguration für echte Anmeldung
```

Widget-Tests verwenden `FakeAuthRepository` (siehe `test/helpers/fake_auth_repository.dart`) — ohne Firebase-Initialisierung.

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
