.PHONY: get analyze test run-dev run-staging run-prod build-dev build-prod build-web build-all clean

ENV_DEV := config/env/dev.json
ENV_PROD := config/env/prod.json
DART_DEFINES := --dart-define-from-file=$(ENV_DEV)

get:
	flutter pub get

analyze:
	flutter analyze

test:
	flutter test

run-dev:
	flutter run $(DART_DEFINES)

run-staging:
	flutter run --dart-define-from-file=config/env/staging.json

run-prod:
	flutter run --dart-define-from-file=$(ENV_PROD)

build-dev:
	ENV_FILE=$(ENV_DEV) ./scripts/build.sh all

build-prod:
	ENV_FILE=$(ENV_PROD) ./scripts/build.sh all

# Web-Release für den Upload. Ohne die Defines aus $(ENV_PROD) startet die App
# als "Supabase nicht konfiguriert", darum nie direkt `flutter build web` rufen.
build-web:
	ENV_FILE=$(ENV_PROD) ./scripts/build.sh web

build-all: build-prod

clean:
	flutter clean
	rm -rf build/artifacts
