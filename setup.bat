@echo off
REM Menyiapkan folder android/ sesuai versi Flutter di laptop kamu.
call flutter create --platforms=android --project-name bookshelf --org id.sch.bookshelf .
if errorlevel 1 goto :error
call flutter pub get
if errorlevel 1 goto :error
call dart run tool/setup_android.dart
if errorlevel 1 goto :error
echo.
echo Selesai. Jalankan: flutter run     (atau: flutter build apk --release)
goto :eof
:error
echo Terjadi kesalahan. Pastikan Flutter ada di PATH (cek: flutter doctor).
exit /b 1
