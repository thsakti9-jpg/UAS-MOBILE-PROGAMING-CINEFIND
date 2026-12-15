# CineFind — UAS Pemrograman Mobile

CineFind adalah aplikasi penjelajah film berbasis Flutter/Dart yang menggunakan TMDB API.

## Fitur aplikasi

1. **Home** — menampilkan film populer dan film yang sedang tayang.
2. **Explore** — mencari film berdasarkan judul.
3. **Detail Film** — menampilkan sinopsis, rating, tanggal rilis, genre, dan informasi film.
4. **Watchlist** — menyimpan film favorit untuk dilihat nanti.
5. **Watch History** — mencatat film yang dibuka pengguna, menampilkan waktu terakhir dilihat, membuka kembali detail film, menghapus satu riwayat, dan menghapus seluruh riwayat.

Watch History disimpan secara lokal di perangkat menggunakan `shared_preferences`. Riwayat menyimpan maksimal 50 film terbaru. Riwayat tidak disinkronkan antarperangkat.

## Persiapan TMDB API

File konfigurasi token tidak boleh berisi token asli di repository publik.

1. Buka folder `lib/config/`.
2. Salin `tmdb_config.example.dart` dan beri nama salinan `tmdb_config.dart`.
3. Buka `tmdb_config.dart`, lalu isi `readAccessToken` dengan TMDB API Read Access Token milikmu.
4. File `lib/config/tmdb_config.dart` sudah dikecualikan oleh `.gitignore`, jadi jangan menghapus aturan tersebut.

Contoh isi:

```dart
class TmdbConfig {
  static const String readAccessToken = 'TOKEN_TMDB_MILIKMU';
}
```

Jangan menempelkan token asli ke README, screenshot, chat publik, atau repository GitHub.

## Menjalankan proyek

Pastikan Flutter SDK sudah terpasang. Dari terminal pada folder utama proyek, jalankan:

```bash
flutter pub get
flutter analyze
flutter run
```

`flutter pub get` akan memasang dependency `shared_preferences` dan memperbarui `pubspec.lock`.

Android sudah memiliki izin INTERNET pada `android/app/src/main/AndroidManifest.xml` untuk mengakses TMDB API.

## Alur Watch History

- Film dicatat ketika pengguna membuka halaman Detail Film dari Home, Explore, Watchlist, atau History.
- Jika film yang sama dibuka kembali, waktunya diperbarui dan film dipindahkan ke posisi teratas.
- Pengguna dapat membuka kembali Detail Film dari daftar History.
- Pengguna dapat menghapus satu riwayat atau menghapus seluruh riwayat.
- Data tetap tersimpan setelah aplikasi ditutup dan dibuka kembali pada perangkat yang sama.

## Atribusi

This product uses the TMDB API but is not endorsed or certified by TMDB.

Dokumentasi API: https://developer.themoviedb.org/docs
