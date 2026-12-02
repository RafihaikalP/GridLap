# AGENTS.md — GridLap 2002

Untuk agent AI selain Claude Code (Copilot, Gemini, Codex, dsb.).

**Sumber aturan utama: `CLAUDE.md`.** Baca file itu sebelum mengubah kode.

Ringkasan:
- Flutter (Dart 3), Android saja. Stack: Provider, http, sqflite, shared_preferences, firebase_auth. Tidak ada backend sendiri.
- Perintah: `flutter pub get` • `flutter run` • `flutter analyze` • `flutter test` • `flutter build apk --release`
- Struktur: `lib/{models,services,providers,pages,widgets}`, `test/`.
- Usulkan rencana dulu dan tunggu persetujuan; jangan commit/push sendiri; jangan commit keystore, `key.properties`, atau secret.
- Catat setiap penggunaan AI di `docs/AI_USAGE.md`.

Dokumen (baca saat dibutuhkan saja):
- `docs/PRD.md` — tujuan, scope, non-goals, alur pengguna
- `docs/PLAN.md` — arsitektur, endpoint API, skema SQLite, pemetaan W1–W10, rencana test & commit
- `docs/feature-map.md` — diagram modul
