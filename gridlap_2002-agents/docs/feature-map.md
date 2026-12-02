# Peta Fitur & Arsitektur — GridLap 2002

Aturan lapisan: **widget tidak pernah memanggil API atau database secara langsung** — selalu lewat provider → service.

```mermaid
flowchart TD
  subgraph UI["pages/ & widgets/"]
    auth_ui["Login / Register"]
    home["Home (grid pembalap, list sirkuit)"]
    detail["Detail Pembalap / Sirkuit (Hero)"]
    fav["Favorit (Dismissible)"]
    profile["Profil & Pengaturan"]
  end

  subgraph P["providers/ (ChangeNotifier)"]
    sp["StandingsProvider"]
    cp["CircuitProvider"]
    fp["FavoriteProvider"]
    setp["SettingsProvider"]
  end

  subgraph S["services/"]
    api["ApiService (http, timeout, statusCode)"]
    db["DatabaseService (sqflite)"]
    prefs["PrefsService (shared_preferences)"]
    auths["AuthService"]
  end

  jolpica[("Jolpica F1 API /2026")]
  media[("media.json di GitHub")]
  sqlite[("gridlap.db")]
  sharedp[("SharedPreferences")]
  firebase[("Firebase Authentication")]

  home -->|watch / read| sp & cp
  detail -->|watch / read| fp
  fav -->|watch / read| fp
  profile -->|watch / read| setp
  auth_ui --> auths

  sp & cp --> api
  sp -. cache offline (bonus) .-> db
  fp --> db
  setp --> prefs

  api --> jolpica & media
  db --> sqlite
  prefs --> sharedp
  auths --> firebase
```

| Modul | File | Fitur |
|---|---|---|
| Autentikasi & sesi | `services/auth_service.dart`, `main.dart` (AuthGate) | W7 |
| Navigasi & UI | `pages/*`, `widgets/*` | W1, W2, W6 |
| Integrasi REST API | `services/api_service.dart`, `models/*` | W4 |
| Manajemen state | `providers/*` | W3 |
| Penyimpanan lokal | `services/database_service.dart`, `services/prefs_service.dart` | W5 |
| Pengujian & rilis | `test/*`, `android/*` | W8, W9, W10 |
