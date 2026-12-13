#!/usr/bin/env bash
# Menyiapkan folder android/ sesuai versi Flutter di laptop kamu.
set -e
flutter create --platforms=android --project-name bookshelf --org id.sch.bookshelf .
flutter pub get
dart run tool/setup_android.dart
echo
echo "Selesai. Jalankan: flutter run     (atau: flutter build apk --release)"
