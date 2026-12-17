#!/usr/bin/env bash
# One-time setup: generates android/ and ios/ folders, enables deep links,
# installs packages, creates the splash screen and the app icon.
set -euo pipefail
cd "$(dirname "$0")"

flutter create --org kz.narxoz --project-name nocturne_piano --platforms=android,ios .
python3 tool/patch_platforms.py
flutter pub get
dart run flutter_native_splash:create
dart run flutter_launcher_icons

echo ""
echo "Готово. Запуск: flutter run"
