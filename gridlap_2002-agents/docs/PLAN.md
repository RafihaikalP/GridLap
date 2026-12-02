# GridLap 2002 — Spesifikasi Arsitektur & Rencana Kerja

- Proyek: `gridlap_2002` • applicationId: `dev.appmob.rafi.gridlap_2002` • label: `GridLap 2002`
- Tema: katalog pembalap & sirkuit Formula 1 musim 2026, klasemen, favorit, dan catatan pribadi.
- Status dokumen: **draf — menunggu persetujuan pemilik proyek**

---

## 1. Sumber data

### 1.1 Jolpica F1 API (utama, tanpa key)
Base URL: `https://api.jolpi.ca/ergast/f1/2026`
Gunakan musim **2026 secara eksplisit**, bukan `current` — saat musim 2027 dimulai, `current` bisa berpindah dan klasemen kosong di tengah demo ujian.

| Endpoint | Path JSON ke list | Dipakai untuk |
|---|---|---|
| `GET /driverStandings.json` | `MRData.StandingsTable.StandingsLists[0].DriverStandings` | **Daftar utama pembalap** (posisi, poin, menang, tim) |
| `GET /circuits.json` | `MRData.CircuitTable.Circuits` (24 sirkuit) | Daftar sirkuit |
| `GET /drivers.json?limit=100` | `MRData.DriverTable.Drivers` | Opsional — data pembalap lengkap |

Catatan dari pengecekan 2 Des 2026:
- `drivers.json` **terpaginasi** (default `limit=30`, `total=36`) → wajib `?limit=100`, atau pakai `limit`/`offset` untuk **bonus paginasi**.
- Semua angka berupa **String** (`"position": "1"`, `"points": "427"`) → parse di `fromJson` (`int.tryParse`, `double.tryParse`).
- `permanentNumber` **bisa tidak ada** untuk sebagian pembalap → field nullable.
- Lat/long sirkuit berupa String di `Location`.
- **Tidak ada field gambar sama sekali** → lihat 1.2.
- Hormati batas pemakaian API publik: jangan memanggil berulang di `build()`; ambil sekali lalu simpan di provider/cache.

### 1.2 JSON media sendiri di GitHub (untuk W2 Image.network)
Karena Jolpica tidak menyediakan foto, buat repo publik kecil, mis. `gridlap-data`, berisi:
```
images/drivers/antonelli.png ...
images/circuits/albert_park.png ...
media.json
```
`media.json`:
```json
{
  "drivers":  { "antonelli": "https://raw.githubusercontent.com/<user>/gridlap-data/main/images/drivers/antonelli.png" },
  "circuits": { "albert_park": "https://raw.githubusercontent.com/<user>/gridlap-data/main/images/circuits/albert_park.png" }
}
```
Dipetakan lewat `driverId` / `circuitId`. Jika ID tidak ada di map → `errorBuilder` menampilkan placeholder (inisial/kode pembalap), sehingga gambar yang hilang tidak membuat aplikasi rusak.
Gunakan gambar yang sudah disiapkan pemilik proyek; pastikan hak pakai aman (foto resmi F1 berhak cipta — lebih aman ilustrasi/siluet buatan sendiri atau gambar berlisensi bebas, cantumkan sumbernya di laporan).

---

## 2. Arsitektur

```
Widget (pages/, widgets/)
   │ context.watch (tampilan) / context.read (aksi)
   ▼
Provider (ChangeNotifier)
   ▼
Service ──► ApiService ──► Jolpica API + media.json (GitHub raw)
        ├─► DatabaseService ──► SQLite (favorit, catatan, cache)
        ├─► PrefsService ──► SharedPreferences
        └─► AuthService ──► Firebase Authentication
```

### 2.1 Struktur folder
```
lib/
  main.dart                     MultiProvider, ThemeData, AuthGate
  firebase_options.dart         hasil flutterfire configure
  models/
    driver.dart                 Driver.fromJson
    driver_standing.dart        DriverStanding.fromJson (+ Driver, constructorName)
    circuit.dart                Circuit.fromJson
    note.dart                   Note (toMap/fromMap SQLite)
  services/
    api_service.dart            http.Client di-inject, timeout 10 dtk, cek statusCode
    auth_service.dart           register/login/logout, terjemahan error
    database_service.dart       sqflite, versi DB, CRUD
    prefs_service.dart          SharedPreferences
  providers/
    standings_provider.dart     load, retry, search (debounce 400 ms), cache offline
    circuit_provider.dart       load, retry
    favorite_provider.dart      dipakai di Home, Detail, Favorit  ← W3
    settings_provider.dart      mode gelap, tampilan grid/list ← prefs
  pages/
    login_page.dart, register_page.dart
    home_page.dart              tab Pembalap | Sirkuit
    driver_detail_page.dart     Hero foto, catatan pribadi
    circuit_detail_page.dart    Hero gambar
    favorites_page.dart         Dismissible swipe-to-delete
    profile_page.dart           email user, pengaturan, logout
  widgets/
    driver_card.dart, circuit_card.dart
    loading_view.dart, empty_view.dart, error_view.dart (tombol Coba lagi)
    network_image_box.dart      Image.network + loadingBuilder + errorBuilder
assets/images/logo.png
assets/fonts/<FontKustom>.ttf
test/
```

---

## 3. Peta halaman & passing data (W1)

```
AuthGate (StreamBuilder authStateChanges)
 ├─ null ──► LoginPage ⇄ RegisterPage
 └─ User ──► HomePage
              ├─ tab Pembalap ─(DriverStanding via constructor)─► DriverDetailPage
              ├─ tab Sirkuit ──(Circuit via constructor)───────► CircuitDetailPage
              ├─► FavoritesPage ─(tap)─► DriverDetailPage
              └─► ProfilePage (pengaturan + logout → kembali ke LoginPage otomatis)
```

---

## 4. Pemetaan fitur wajib

| Kode | Implementasi GridLap | File utama |
|---|---|---|
| W1 | 7 halaman; objek dikirim lewat constructor | `pages/*` |
| W2 | GridView.builder pembalap, ListView.builder sirkuit; `NetworkImageBox`; logo lokal; font kustom | `home_page.dart`, `widgets/network_image_box.dart`, `pubspec.yaml` |
| W3 | `FavoriteProvider` di Home (ikon hati), Detail (tombol simpan), Favorit (daftar) | `providers/favorite_provider.dart` |
| W4 | Model fromJson; `ApiService` dengan timeout & statusCode; 4 keadaan | `services/api_service.dart`, `widgets/*_view.dart` |
| W5 | Prefs: `dark_mode`, `view_mode`, `last_search`; SQLite: favorit + catatan (tambah/tampil/hapus) | `services/database_service.dart`, `services/prefs_service.dart` |
| W6 | Hero foto pembalap & sirkuit; AnimatedContainer/AnimatedSwitcher (ikon favorit/toggle grid-list); RefreshIndicator + Dismissible | detail pages, `favorites_page.dart` |
| W7 | Firebase Auth email/password, AuthGate, error Bahasa Indonesia | `services/auth_service.dart`, `main.dart` |
| W8 | ≥3 test dengan MockClient & fake service | `test/` |
| W9 | Keystore sendiri, ikon GridLap, izin INTERNET di manifest utama | `android/` |
| W10 | `gridlap_2002`, `dev.appmob.rafi.gridlap_2002`, `GridLap 2002` | `android/app/build.gradle(.kts)`, manifest |

### Bonus (dikerjakan **hanya setelah W1–W10 lengkap**; maksimal +5 total)
1. **Cache offline** — simpan JSON klasemen terakhir di tabel `api_cache`; jika gagal jaringan, tampilkan cache + banner "Mode offline". (Prioritas 1 — juga memperkuat demo.)
2. **Search debounce 400 ms** — `Timer` di provider, filter nama/tim/negara.
3. **Responsif** — `LayoutBuilder`: 2 kolom ponsel, 3–4 kolom tablet/landscape.
4. (Opsional) Paginasi `drivers.json` via `limit`/`offset`.

> Catatan demo: skenario ujian mewajibkan **error state + tombol coba lagi saat internet mati**. Jika cache offline aktif, pastikan tetap ada jalur menampilkan error (mis. cache kosong → error view, atau tombol "Muat ulang dari server" yang menampilkan error ketika offline). Rancang ini sejak awal.

---

## 5. Penyimpanan lokal (untuk laporan bagian 7)

Database: `gridlap.db`, versi **1**

| Tabel | Kolom |
|---|---|
| `favorites` | `id INTEGER PK AUTOINCREMENT`, `uid TEXT` (Firebase user), `type TEXT` ('driver'/'circuit'), `ref_id TEXT`, `title TEXT`, `subtitle TEXT`, `created_at TEXT` — UNIQUE(uid, type, ref_id) |
| `notes` | `id INTEGER PK AUTOINCREMENT`, `uid TEXT`, `driver_id TEXT`, `content TEXT`, `created_at TEXT` |
| `api_cache` (bonus) | `key TEXT PK`, `json TEXT`, `updated_at TEXT` |

Kolom `uid` membuat favorit tiap akun terpisah di satu HP.

SharedPreferences: `dark_mode` (bool), `view_mode` ('grid'/'list'), `last_search` (String).

---

## 6. Pengujian (W8)

| # | Jenis | Isi |
|---|---|---|
| 1 | Unit | `DriverStanding.fromJson` mem-parse String → int dan menangani `permanentNumber` null |
| 2 | Unit | `ApiService` dengan `MockClient`: 200 → list; 500 → exception |
| 3 | Unit | `FavoriteProvider` tambah/hapus memanggil `notifyListeners` (fake DB) |
| 4 | Widget | Daftar pembalap: fake service gagal → teks error + tombol "Coba lagi" muncul |
| 5 | Widget | LoginPage: submit email kosong → pesan validasi muncul |

---

## 7. Urutan kerja & rencana commit (≥15 commit, ≥3 minggu)

| Minggu | Commit (contoh pesan) |
|---|---|
| 1 (2–6 Des) | `chore: flutter create gridlap_2002 dengan identitas proyek` • `chore: label GridLap 2002, izin INTERNET, logo & font` • `feat: model DriverStanding dan Circuit dengan fromJson` • `feat: ApiService dengan timeout dan cek statusCode` • `build: uji APK release pertama di HP` |
| 2 | `feat: StandingsProvider dan empat keadaan data` • `feat: halaman Home grid pembalap dan list sirkuit` • `feat: halaman detail dengan Hero` • `feat: FavoriteProvider dan DatabaseService sqflite` • `feat: halaman Favorit dengan swipe-to-delete` • `feat: pengaturan mode gelap dengan shared_preferences` |
| 3 | `feat: Firebase Auth login/register/logout dan AuthGate` • `feat: pesan error auth berbahasa Indonesia` • `test: unit test model dan ApiService dengan MockClient` • `test: widget test error state` • `build: signing keystore dan ikon aplikasi` |
| 4 (bonus & final) | `feat: cache offline klasemen` • `feat: search dengan debounce` • `feat: grid responsif LayoutBuilder` • `docs: laporan dan dokumentasi API` |

Buka repo `gridlap-data` (media) lebih dulu karena URL-nya dicantumkan di spreadsheet M2 bersama URL Jolpica.

---

## 8. Risiko

| Risiko | Mitigasi |
|---|---|
| `current` berganti musim | Kunci path ke `/2026/` |
| API lambat/terbatas | Timeout 10 dtk, ambil sekali per sesi, cache offline |
| Foto tidak tersedia | `errorBuilder` → placeholder kode pembalap |
| Lingkup bonus terlalu besar | Kerjakan bonus setelah W1–W10 lolos `rubric-reviewer` |
| Firebase package name tidak cocok | Jalankan `flutterfire configure` setelah applicationId final |
