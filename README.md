# Sunday Madness Official

Offizielle Flutter-App für Sunday Madness — deploybar auf Android, iOS, Web, Windows, macOS und Linux.

## Voraussetzungen

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable, >= 3.44)
- Git
- Plattform-spezifische Toolchains je nach Ziel:
  - **Android:** Android Studio + SDK
  - **iOS/macOS:** Xcode + CocoaPods
  - **Web:** Chrome
  - **Windows/Linux:** Desktop-Build-Tools (siehe `flutter doctor`)

```bash
flutter doctor
```

## Erste Schritte

```bash
git clone <repository-url>
cd sundayMadnessOfficial
flutter pub get
make run-dev
# oder
flutter run --dart-define-from-file=config/env/dev.json
```

## Projektstruktur

```
sundayMadnessOfficial/
├── lib/
│   ├── main.dart                 # Einstiegspunkt
│   ├── bootstrap.dart            # App-Initialisierung
│   ├── app.dart                  # MaterialApp + Theme
│   ├── core/                     # Config, Theme, Constants
│   ├── router/                   # go_router Navigation
│   └── features/                 # Feature-Module
├── config/env/                   # Umgebungs-Konfiguration (dart-define)
├── android/ ios/ web/ macos/     # Plattform-Projekte
│   windows/ linux/
├── scripts/build.sh              # Multi-Plattform-Build
├── .github/workflows/ci.yml      # CI (Analyze, Test, Build)
└── Makefile                      # Kurzbefehle
```

## Umgebungen

Konfiguration über JSON-Dateien mit `--dart-define-from-file`:

| Datei | Zweck |
|-------|-------|
| `config/env/dev.json` | Lokale Entwicklung |
| `config/env/staging.json` | Staging |
| `config/env/prod.json` | Produktion |

Verfügbare Variablen: `ENVIRONMENT`, `APP_NAME`, `API_BASE_URL`

## Entwicklung

```bash
make get          # Abhängigkeiten
make analyze      # Statische Analyse
make test         # Tests
make run-dev      # App starten (Dev)
make run-staging  # App starten (Staging)
make run-prod     # App starten (Prod)
```

In VS Code/Cursor stehen Launch-Konfigurationen unter `.vscode/launch.json` bereit.

## Builds

Einzelne Plattform:

```bash
ENV_FILE=config/env/prod.json ./scripts/build.sh android
ENV_FILE=config/env/prod.json ./scripts/build.sh web
ENV_FILE=config/env/prod.json ./scripts/build.sh macos
```

Alle unterstützten Plattformen (ohne iOS-Codesigning):

```bash
make build-prod
```

Artefakte landen in `build/artifacts/`.

### Android Release-Signing

1. Keystore erstellen:
   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. `android/key.properties.example` nach `android/key.properties` kopieren und Werte eintragen.
3. Release-Build:
   ```bash
   flutter build appbundle --release --dart-define-from-file=config/env/prod.json
   ```

### Web Deployment

```bash
flutter build web --release --dart-define-from-file=config/env/prod.json --base-href="/"
```

Den Inhalt von `build/web/` auf deinen Static Host (Firebase Hosting, Netlify, nginx, …) deployen.

### iOS / macOS

Xcode-Projekte liegen unter `ios/` bzw. `macos/`. Für App Store Builds sind Apple Developer Account und Codesigning erforderlich.

## CI/CD

GitHub Actions (`.github/workflows/ci.yml`):

- `flutter analyze` + `flutter test` bei Push/PR
- Web- und Android-Build als Artefakte

## Lizenz

Noch nicht festgelegt.
