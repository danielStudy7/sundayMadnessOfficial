#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/config/env/dev.json}"
BUILD_DIR="${BUILD_DIR:-$ROOT_DIR/build/artifacts}"
PLATFORM="${1:-all}"

mkdir -p "$BUILD_DIR"

COMMON_ARGS=(--release --dart-define-from-file="$ENV_FILE")

build_android() {
  echo "==> Android (APK + App Bundle)"
  flutter build apk "${COMMON_ARGS[@]}"
  flutter build appbundle "${COMMON_ARGS[@]}"
  cp "$ROOT_DIR/build/app/outputs/flutter-apk/app-release.apk" "$BUILD_DIR/"
  cp "$ROOT_DIR/build/app/outputs/bundle/release/app-release.aab" "$BUILD_DIR/"
}

build_ios() {
  echo "==> iOS (ohne Codesigning für CI)"
  flutter build ipa "${COMMON_ARGS[@]}" --no-codesign
}

build_web() {
  echo "==> Web"
  flutter build web "${COMMON_ARGS[@]}" --base-href="/"
  tar -czf "$BUILD_DIR/web-release.tar.gz" -C "$ROOT_DIR/build/web" .
}

build_macos() {
  echo "==> macOS"
  flutter build macos "${COMMON_ARGS[@]}"
  cp -R "$ROOT_DIR/build/macos/Build/Products/Release/sunday_madness_official.app" "$BUILD_DIR/"
}

build_windows() {
  echo "==> Windows"
  flutter build windows "${COMMON_ARGS[@]}"
  tar -czf "$BUILD_DIR/windows-release.tar.gz" -C "$ROOT_DIR/build/windows/x64/runner/Release" .
}

build_linux() {
  echo "==> Linux"
  flutter build linux "${COMMON_ARGS[@]}"
  tar -czf "$BUILD_DIR/linux-release.tar.gz" -C "$ROOT_DIR/build/linux/x64/release/bundle" .
}

cd "$ROOT_DIR"
flutter pub get

case "$PLATFORM" in
  android) build_android ;;
  ios) build_ios ;;
  web) build_web ;;
  macos) build_macos ;;
  windows) build_windows ;;
  linux) build_linux ;;
  all)
    build_android
    build_web
    build_macos
    build_linux
    build_windows
    ;;
  *)
    echo "Unbekannte Plattform: $PLATFORM"
    echo "Verfügbar: android, ios, web, macos, windows, linux, all"
    exit 1
    ;;
esac

echo "Build abgeschlossen. Artefakte: $BUILD_DIR"
