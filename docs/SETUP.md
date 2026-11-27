# Setup Lingkungan Pengembangan

Versi yang dipakai proyek ini dan sudah diuji di Windows 11:

| Perangkat | Versi |
|---|---|
| Flutter | 3.47.5 stable |
| Dart | 3.13.4 |
| JDK | Temurin 17.0.11 |
| Android SDK | 36 (platform 36, build-tools 36.0.0) |
| Emulator | Android 15, image `system-images;android-35;google_apis;x86_64` |
| VS Code | versi terbaru, ekstensi Dart dan Flutter |

CI memakai Flutter 3.47.5. Kalau versi Flutter diubah, ubah juga `.github/workflows/ci.yml`.

Visual Studio Desktop tidak diperlukan karena target proyek hanya Android. Peringatan itu boleh diabaikan saat menjalankan `flutter doctor`.

## 1. Flutter

Pasang Flutter stable, lalu pastikan perintah ini jalan:

```bash
flutter --version
flutter doctor
```

Kalau Flutter dipasang di luar `C:\src\flutter`, sesuaikan `dart.flutterSdkPath` di `.vscode/settings.json`.

## 2. JDK

Flutter Android butuh JDK 17. Set `JAVA_HOME` ke folder JDK, contoh `C:\Java\jdk-17`. Cek dengan:

```powershell
java -version
```

## 3. Android SDK

Pasang Android command line tools, lalu terima lisensi dan pasang paket yang dibutuhkan:

```powershell
flutter doctor --android-licenses
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0" "emulator" "system-images;android-35;google_apis;x86_64"
```

Pastikan tiga folder ini masuk `PATH`:

```text
C:\Android\Sdk\platform-tools
C:\Android\Sdk\cmdline-tools\latest\bin
C:\Android\Sdk\emulator
```

Cek dengan `adb version` dan `sdkmanager --version`.

## 4. Emulator

Buat satu perangkat virtual:

```powershell
avdmanager create avd -n antrean_pixel -k "system-images;android-35;google_apis;x86_64" -d pixel_6
flutter emulators
flutter emulators --launch antrean_pixel
```

Kalau emulator menolak jalan, cek akselerasi:

```powershell
emulator -accel-check
```

Hasil yang benar menyebut WHPX atau Hyper-V usable.

## 5. VS Code

Ekstensi wajib: `Dart-Code.dart-code` dan `Dart-Code.flutter`. Ekstensi yang disarankan ada di `.vscode/extensions.json`.

Konfigurasi di repo sudah berisi format saat simpan, ruler 80 kolom, dan konfigurasi debug. Tekan F5 untuk menjalankan aplikasi.

## 6. Menjalankan aplikasi

```bash
flutter pub get
flutter run -d emulator-5554
```

Saat aplikasi jalan, tekan `r` untuk hot reload dan `R` untuk hot restart.

Untuk HP fisik:

1. Aktifkan Opsi Pengembang dan USB debugging.
2. Sambungkan kabel, izinkan akses di HP.
3. Cek `adb devices`, lalu `flutter run -d <id-perangkat>`.

## 7. Pemeriksaan sebelum pull request

```bash
flutter analyze
flutter test
```

Keduanya harus bersih. CI menjalankan perintah yang sama.

## Masalah yang sering muncul

| Gejala | Penyebab dan solusi |
|---|---|
| `adb` tidak dikenal | Folder `platform-tools` belum masuk `PATH`. Tutup dan buka terminal setelah mengubah `PATH` |
| `Some Android licenses not accepted` | Jalankan `flutter doctor --android-licenses`, jawab `y` sampai selesai |
| Emulator berhenti dengan pesan akselerasi | Aktifkan Windows Hypervisor Platform di Fitur Windows, lalu mulai ulang |
| Build pertama sangat lama | Gradle mengunduh dependency. Build berikutnya jauh lebih cepat |
| `Unsupported class file major version` | JDK tidak 17. Perbaiki `JAVA_HOME` |
| Perangkat tidak terdeteksi | Cek kabel, mode transfer file, dan izin USB debugging |
| Aplikasi tetap di logo Flutter | Tunggu start pertama di emulator, biasanya 10 sampai 30 detik. Cek `adb logcat` bila lebih lama |
