# PRD — GridLap 2002

> Product Requirements Document (MVP). Detail teknis implementasi ada di `docs/PLAN.md`; aturan kerja di `CLAUDE.md`.

## 1. Tujuan & Ringkasan Masalah
Penggemar F1 sering kesulitan mengakses data pembalap, sirkuit, dan klasemen musim berjalan secara terstruktur dan cepat di ponsel, terutama saat koneksi tidak stabil. GridLap 2002 menyediakan katalog F1 musim 2026 yang ringan dari API publik tanpa backend sendiri, dengan akun pribadi (Firebase Auth) untuk menyimpan favorit dan catatan di perangkat.

## 2. Target Pengguna
- **Penggemar F1 casual**: ingin cepat melihat profil pembalap, tim, poin klasemen, dan lokasi sirkuit dengan tampilan visual menarik.
- **Pengguna dengan koneksi terbatas**: butuh pesan error yang jelas dan tombol coba lagi; (bonus) data terakhir tetap bisa dilihat saat offline.
- **Pengguna Android**: terbiasa dengan interaksi natif seperti pull-to-refresh dan swipe-to-delete.

## 3. Fitur Utama & Alur Pengguna
Fitur utama: autentikasi email/password (Firebase), katalog pembalap & sirkuit dari Jolpica API, detail dengan Hero, favorit & catatan pribadi (SQLite), pengaturan tampilan (SharedPreferences), pencarian (bonus debounce).

**Alur pengguna (sama dengan skenario demo ujian):**
1. Buka aplikasi → `AuthGate` (authStateChanges) → Login/Register jika belum masuk.
2. Login → Home: tab Pembalap (grid klasemen) dan tab Sirkuit (list).
3. Tap item → Detail (animasi Hero).
4. Simpan favorit / tulis catatan → tersimpan di SQLite → muncul di halaman Favorit.
5. Tutup lalu buka aplikasi → favorit tetap ada.
6. Internet mati → error state + tombol "Coba lagi" (bonus: banner offline dari cache).
7. Profil → ubah pengaturan → Logout → kembali ke Login.

```mermaid
graph TD
    A[Buka aplikasi] --> B{authStateChanges}
    B -- null --> C[Login / Register]
    C --> D[Firebase Auth sukses]
    B -- User --> E[Home]
    D --> E
    E --> F[Provider memanggil ApiService]
    F --> G{Respons OK?}
    G -- Ya, ada data --> H[Tampilkan grid/list]
    G -- Ya, kosong --> K[Empty state]
    G -- Gagal/timeout --> I[Error state + Coba lagi]
    H --> J[Detail via Hero]
    J --> L[Favorit / catatan → SQLite]
    E --> M[Profil: pengaturan prefs, logout]
```

## 4. Batasan Scope (In-Scope)
- **Autentikasi**: register/login/logout email-password, `authStateChanges`, pesan error bahasa Indonesia.
- **Data & API**: GET-only ke Jolpica F1 musim **2026** (`/2026/driverStandings.json`, `/2026/circuits.json`, opsional `/2026/drivers.json?limit=100`), tanpa API key, timeout, cek statusCode. Gambar dari `media.json` milik sendiri di GitHub (Jolpica tidak menyediakan gambar).
- **UI/UX**: halaman Login, Register, Home, Detail Pembalap, Detail Sirkuit, Favorit, Profil/Pengaturan; `GridView.builder`/`ListView.builder`; `Image.network` dengan `loadingBuilder` & `errorBuilder`; logo lokal & font kustom; Hero + animasi implisit; `RefreshIndicator` & `Dismissible`; empat keadaan data.
- **State**: Provider (ChangeNotifier) dipakai lintas halaman.
- **Storage**: SQLite untuk favorit & catatan (tambah, tampil, hapus); SharedPreferences untuk mode gelap, mode tampilan grid/list, pencarian terakhir.
- **Kualitas & rilis**: ≥3 test dengan mock, `flutter analyze` bersih, APK release bertanda tangan keystore sendiri, nama "GridLap 2002".
- **Bonus (setelah wajib lengkap)**: cache offline SQLite, debounce 400 ms, LayoutBuilder responsif.
- **Platform**: Android saja.

## 5. Non-Goals
- Backend/server sendiri (Node, Go, Vercel, dsb.) — semua data dari Jolpica, `media.json` statis di GitHub, dan Firebase Auth.
- Fitur sosial, komentar, berbagi data antar pengguna.
- Push notification, jadwal balapan real-time, hasil per lap.
- iOS, Web, Desktop.
- Analitik / crash reporting.
- Library di luar materi kuliah (Riverpod, Bloc, GetX, Dio, Hive) kecuali disetujui.

## 6. Model Data Konsep
- **User (Firebase)**: `uid`, `email`.
- **DriverStanding**: `position`, `points`, `wins`, `driverId`, `code`, `permanentNumber?`, `givenName`, `familyName`, `nationality`, `dateOfBirth`, `constructorName`, `imageUrl?` (dari media.json).
- **Circuit**: `circuitId`, `circuitName`, `locality`, `country`, `lat`, `long`, `imageUrl?`.
- **Favorite (SQLite)**: `id`, `uid`, `type` (driver/circuit), `ref_id`, `title`, `subtitle`, `created_at`.
- **Note (SQLite)**: `id`, `uid`, `driver_id`, `content`, `created_at`.
- **ApiCache (SQLite, bonus)**: `key`, `json`, `updated_at`.
