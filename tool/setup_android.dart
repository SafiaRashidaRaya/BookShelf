// Dijalankan otomatis oleh setup.bat / setup.sh setelah `flutter create`.
// Menambahkan izin INTERNET (agar cover dari URL tampil di APK release)
// dan mengganti nama aplikasi menjadi "BookShelf".
import 'dart:io';

void main() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  if (!file.existsSync()) {
    stderr.writeln(
      'AndroidManifest.xml tidak ditemukan. Jalankan dari folder project.',
    );
    exit(1);
  }
  var xml = file.readAsStringSync();

  if (!xml.contains('android.permission.INTERNET')) {
    xml = xml.replaceFirstMapped(
      RegExp(r'<manifest[^>]*>'),
      (m) =>
          '${m.group(0)}\n    <uses-permission android:name="android.permission.INTERNET"/>',
    );
    print('+ izin INTERNET ditambahkan');
  } else {
    print('= izin INTERNET sudah ada');
  }

  xml = xml.replaceFirst(
    RegExp(r'android:label="[^"]*"'),
    'android:label="BookShelf"',
  );
  file.writeAsStringSync(xml);
  print('+ label aplikasi: BookShelf');
}
