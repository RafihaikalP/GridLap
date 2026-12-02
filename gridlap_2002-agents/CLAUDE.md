# Proyek Akhir Aplikasi Mobile (DIF61144 & DIF61145) — Universitas Andalas

Pemilik: Rafi Haikal Pratama — NIM 2411532002 — 4 digit NIM: **2002**
Dosen: Arifan Rahman, M.Kom. (GitHub: arifanr)

## Identitas proyek (W10 — syarat ikut ujian lisan)
- Nama proyek: `gridlap_2002` (huruf kecil, tanpa spasi)
- Dibuat dengan: `flutter create --org dev.appmob.rafi gridlap_2002`
- applicationId: `dev.appmob.rafi.gridlap_2002`
- `android:label` di `android/app/src/main/AndroidManifest.xml`: `GridLap 2002`
- Tema TIDAK boleh resep/masakan, bukan modifikasi ResepKu.

## Aturan kerja untuk semua agent
1. **Pengguna adalah pemilik kode dan yang menyetujui.** Agent mengusulkan rencana dulu, menunggu persetujuan, baru menulis kode. Jangan pernah `git commit`, `git push`, build rilis, atau menghapus file tanpa persetujuan eksplisit.
2. **Setiap kode harus bisa dijelaskan saat ujian lisan.** Tulis kode sesederhana mungkin, pakai pola dari materi P1–P15 / Modul 1–10 (Provider, http, sqflite, shared_preferences, firebase_auth). Hindari library/pola di luar materi (Riverpod, Bloc, GetX, Dio, freezed, dsb.) kecuali disetujui.
3. Setiap selesai satu perubahan, beri **penjelasan singkat alur kodenya** (tombol ditekan → provider/service → tampilan berubah) dalam bahasa Indonesia.
4. **Catat penggunaan AI** di `docs/AI_USAGE.md` (tanggal, agent, untuk apa, file/bagian kode mana). Ini wajib untuk laporan bagian 9.
5. Jangan pernah meng-commit: `*.jks`, `key.properties`, API key, `google-services.json` boleh di-commit hanya jika pengguna setuju (bukan rahasia, tapi pastikan repo privat bila ragu).
6. Commit kecil & sering (target ≥15 commit dalam ≥3 minggu berbeda). Agent hanya **mengusulkan** pesan commit yang deskriptif.
7. Jalankan `flutter analyze` setelah perubahan; tidak boleh ada error.

Dokumen (baca saat dibutuhkan saja): `docs/PRD.md` (scope & non-goals), `docs/PLAN.md` (arsitektur & rencana), `docs/feature-map.md` (diagram modul).

## Struktur folder wajib
```
lib/
  main.dart        ← MultiProvider, tema, AuthGate (authStateChanges)
  models/          ← kelas data + fromJson
  services/        ← api_service.dart, auth_service.dart, database_service.dart, prefs_service.dart
  providers/       ← ChangeNotifier
  pages/           ← satu file per halaman
  widgets/         ← widget yang dipakai ulang
assets/            ← logo, font kustom
test/              ← unit test + widget test (pakai fake/mock, bukan jaringan asli)
docs/              ← AI_USAGE.md, catatan laporan, screenshot
```

## Checklist fitur wajib
| Kode | Ringkas |
|---|---|
| W1 | ≥4 halaman (login, daftar, detail, pengaturan/profil); data dikirim via constructor/argumen route |
| W2 | ListView.builder/GridView.builder; Image.network dengan loadingBuilder + errorBuilder; ≥1 aset lokal (logo); ≥1 font kustom |
| W3 | ≥1 ChangeNotifier dipakai ≥2 halaman; context.watch untuk tampilan, context.read untuk aksi |
| W4 | Model fromJson; HTTP di service terpisah; cek statusCode; timeout; 4 keadaan: loading, data, kosong, error + tombol coba lagi |
| W5 | ≥1 pengaturan di shared_preferences; data pengguna di sqflite (tambah, tampil, hapus); persisten |
| W6 | ≥1 Hero; ≥1 animasi lain (implicit/explicit); ≥1 gesture selain tap (swipe-to-delete/long press/pull-to-refresh) |
| W7 | Firebase Auth email/password: register, login, logout; pesan error ramah pengguna; halaman utama dijaga authStateChanges |
| W8 | ≥3 test lulus (≥1 unit, ≥1 widget), pakai fake/mock; `flutter analyze` tanpa error |
| W9 | APK release ditandatangani keystore sendiri; nama & ikon sendiri; izin INTERNET di manifest utama |
| W10 | Identitas proyek (lihat atas) |

Bonus (+5, hanya jika W1–W10 lengkap): debounce search, paginasi, cache offline SQLite, Firestore, layout responsif, integration test.

## Skenario demo ujian (≤4 menit)
login → daftar dari API → detail (Hero) → simpan ke lokal → tutup & buka lagi (data tetap) → matikan internet (error state + coba lagi) → logout.

## Tenggat
- M2 Progres: 2 Desember 2026 (link repo + URL API di spreadsheet)
- M3 Final: H−2 sebelum ujian lisan, 23.59 WIB — `AppMob-UAS-2411532002-RafiHaikalPratama.apk`, `...-source.zip`, `...pdf`
