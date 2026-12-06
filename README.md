# ResepKita

[![Flutter CI](https://github.com/aqilnxt/resepkita_app/actions/workflows/flutter.yml/badge.svg)](https://github.com/aqilnxt/resepkita_app/actions/workflows/flutter.yml)

Aplikasi katalog resep masakan dunia. Kamu bisa mencari resep, menyaringnya per kategori, membaca bahan dan langkah memasak, lalu menyimpannya ke **Rencana Masak** di akunmu beserta catatan pribadi.

Proyek Akhir Mandiri Bootcamp Flutter SMK Sanbercode.

## Unduh

**[⬇ Unduh APK (arm64-v8a)](https://github.com/aqilnxt/resepkita_app/releases/latest/download/app-arm64-v8a-release.apk)**, cocok untuk hampir semua HP Android. Versi lain ada di tab [Releases](https://github.com/aqilnxt/resepkita_app/releases/latest).

## Tampilan

**[▶ Tonton video demo (2 menit)](https://github.com/aqilnxt/resepkita_app/releases/download/v1.3.1/resepkita-demo.mp4)**: cari & filter resep, AuthMiddleware, simpan ke Rencana Masak, Daftar Belanja, mode offline, dan tema gelap/terang.

| Home | Detail | Langkah memasak |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.jpg" width="240" alt="Home: pencarian, chip kategori, dan grid resep"> | <img src="docs/screenshots/detail.jpg" width="240" alt="Detail resep: info, tombol YouTube, dan checklist bahan"> | <img src="docs/screenshots/langkah.jpg" width="240" alt="Langkah memasak bernomor yang bisa dicentang"> |
| **Login** | **Mode gelap** | **Mode offline (Hive)** |
| <img src="docs/screenshots/login.jpg" width="240" alt="Halaman Login"> | <img src="docs/screenshots/home-gelap.jpg" width="240" alt="Home dalam mode gelap"> | <img src="docs/screenshots/offline.jpg" width="240" alt="Home saat mode pesawat dengan banner offline"> |
| **Daftar Belanja** | | |
| <img src="docs/screenshots/daftar-belanja.jpg" width="240" alt="Daftar Belanja: bahan dari dua resep digabung, tiga sudah dicentang"> | | |

## Fitur

| Halaman | Isi |
|---|---|
| Login & Register | Validasi real-time (`GlobalKey<FormState>`): email valid, kata sandi minimal 6 karakter, konfirmasi kata sandi. Terhubung ke Firebase Authentication lewat `AuthService`, dengan indikator loading dan pesan error berbahasa Indonesia. |
| Home | Data nyata dari TheMealDB lewat `DioClient → RemoteDataSource → Repository`. Ada shimmer saat memuat, pesan error dengan tombol **Coba Lagi**, pencarian dengan debounce 500 ms, dan pesan saat hasil kosong. |
| Detail | Dibuka dengan `Get.toNamed(Routes.DETAIL, arguments: meal)`. Menampilkan gambar besar, kategori, asal masakan, bahan, dan langkah memasak. Tombol **Simpan ke Rencana Masak** dijaga `AuthMiddleware`. |
| Rencana Masak | Cloud Firestore disaring per `uid`: simpan resep beserta catatan (Create), daftar real-time (Read), ubah catatan (Update), dan hapus (Delete). Ada email akun dan tombol **Logout**. |
| Daftar Belanja | Bahan dari semua resep di Rencana Masak digabung jadi satu checklist (bahan yang sama jadi satu baris, lengkap dengan takaran per resep). Centang tersimpan di HP lewat SharedPreferences. Dijaga `AuthMiddleware`. |

Tambahan:

- **Lupa sandi:** kirim link reset kata sandi lewat Firebase dari halaman Login.
- **Login gagal:** ada pilihan langsung daftar dengan email yang sama, atau tutup dialog lewat tombol X.
- **Detail:** bahan dan langkah memasak bisa dicentang, ada tombol video YouTube, dan catatan tersimpan tampil di Detail.

### Fitur bonus

- **Filter Kategori:** chip kategori dari `categories.php` yang tetap sinkron dengan kotak pencarian.
- **Offline dengan Hive CE:** katalog awal disimpan lewat `MealModelAdapter` (`meal_model.g.dart`). Saat mode pesawat, Home tetap menampilkan resep tersimpan, dan pencarian tetap jalan di HP.
- **Dark & Light Mode:** tombol matahari/bulan memakai `Get.changeThemeMode`, dan pilihannya tersimpan di SharedPreferences.

## Desain

UI mengikuti design system di FigCraft: warna kuning `#FFC529`, font Poppins, dan token warna terang/gelap yang sama dengan `AppColors`/`AppTokens` di `lib/app/core/theme/`. Komponen bersama (tombol, chip, input, dialog, pesan state, banner offline) ada di `lib/app/core/widgets/`.

## Wireframe

Rancangan 5 layar beserta alur navigasinya ada di [docs/wireframe](docs/wireframe/).

![Wireframe ResepKita](docs/wireframe/wireframe-resepkita.png)

## Struktur kode (GetX MVVM)

```
lib/
├── main.dart                 # Firebase, Hive, ThemeService, AuthService
├── firebase_options.dart
└── app/
    ├── core/
    │   ├── middleware/       # AuthMiddleware
    │   ├── network/          # DioClient, ErrorHandler, Result
    │   ├── services/         # AuthService, ThemeService
    │   ├── theme/            # AppColors, AppTheme
    │   ├── utils/            # Validators, snackbar, navigasi
    │   └── widgets/          # AppButton, chip, input, dialog, StateMessage, OfflineBanner
    ├── data/
    │   ├── local/            # MealLocalDataSource (Hive CE)
    │   ├── models/           # MealModel (+ .g.dart), SavedRecipeModel
    │   ├── remote/           # MealRemoteDataSource (TheMealDB)
    │   └── repository/       # MealRepository, SavedRecipeRepository (Firestore)
    ├── modules/              # home, detail, login, register, saved, shopping
    │                         # (masing-masing: bindings, controllers, views)
    └── routes/               # AppPages, Routes
```

## Sumber data

[TheMealDB API](https://www.themealdb.com/api.php), gratis dan tanpa API key.

| Kebutuhan | Endpoint |
|---|---|
| Daftar & cari resep | `GET /search.php?s={kata}` |
| Detail resep | `GET /lookup.php?i={id}` |
| Daftar kategori | `GET /categories.php` |
| Resep per kategori | `GET /filter.php?c={kategori}` |

## Keamanan data

Aturan Firestore ada di [`firestore.rules`](firestore.rules): setiap pengguna hanya bisa membaca, mengubah, dan menghapus dokumen `saved_recipes` dengan `uid` miliknya sendiri.

## Alur Git

Setiap tahap dikerjakan di branch terpisah, lalu di-merge ke `main`:

`docs/wireframe` → `feat/setup-struktur` → `feat/auth` → `feat/home-api` → `feat/detail-firestore` → `feat/bonus-opsional` → `chore/release-apk`

Setelah 7 tahap wajib selesai, penyempurnaan juga dikerjakan dengan alur yang sama (satu branch per perubahan, lalu di-merge ke `main`):

| Branch | Isi |
|---|---|
| `feat/login-ux` | Saat login gagal, tawarkan daftar dengan email yang sama |
| `feat/ui-polish` | Rapikan tampilan Home & Detail (checklist bahan, langkah bernomor) |
| `feat/redesign-ui` | Terapkan design system (Poppins, token warna terang/gelap, shared widget) dan fitur lupa sandi |
| `fix/login-snackbar` | Tampilkan snackbar error saat login gagal |
| `docs/wireframe-update` | Perbarui wireframe agar sesuai desain akhir |
| `docs/readme-alur-git` | Jelaskan branch tambahan di README |
| `feat/dialog-close` | Tombol tutup (X) di dialog login gagal |
| `fix/validasi-per-kolom`, `fix/validasi-setelah-submit`, `fix/validasi-realtime` | Validasi realtime per kolom: kolom yang belum diisi tidak langsung error (sempat dicoba error setelah submit, lalu dikembalikan sesuai rubrik) |
| `feat/daftar-belanja` | Halaman Daftar Belanja dari bahan resep di Rencana Masak |
| `fix/langkah-simbol` | Buang baris simbol (misal ▢) dari langkah memasak |
| `ci/github-actions` | Jalankan `flutter analyze` dan `flutter test` otomatis di setiap push |
| `docs/readme-showcase`, `docs/readme-daftar-belanja`, `docs/readme-video` | Tambahkan screenshot, video demo, dan link unduh APK di README |
| `chore/release-v1.1.0`, `chore/release-v1.2.0`, `chore/release-v1.3.0`, `chore/release-v1.3.1`, `chore/release-v1.3.2` | Naikkan versi aplikasi untuk APK rilis berikutnya |

## Menjalankan

```bash
flutter pub get
flutter run
```

Build APK rilis:

```bash
flutter build apk --split-per-abi
```

Tes otomatis (validasi form, dialog, parsing JSON, filter, mode offline, dan penggabungan Daftar Belanja). Tes ini juga dijalankan GitHub Actions di setiap push ke `main`:

```bash
flutter test
```
