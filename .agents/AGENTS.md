# AGENTS.md

Agent wajib mematuhi konfigurasi global agen yang aktif serta aturan lokal workspace dalam dokumen ini dan direktori `.agents/rules/`. Seluruh rujukan berkas memakai jalur relatif dari root workspace agar portabel di Linux, macOS, dan Windows.

---

## 1. Struktur Multi-Repositori

| Direktori | Repositori | Peran |
| :--- | :--- | :--- |
| `.` | `erp-saas-id/workspace` | Pengaturan `docker-compose.yml`, port lokal, dan panduan workspace |
| `.github` | `erp-saas-id/.github` | Profil publik organisasi GitHub |
| `backend` | `erp-saas-id/backend` | Layanan API Rust (`axum`, `sqlx`, PostgreSQL RLS, Redis) |
| `frontend` | `erp-saas-id/frontend` | Aplikasi client Next.js |

---

## 2. Alokasi Port & Lingkungan Lokal

- Layanan shared Docker lokal berjalan pada `127.0.0.1:5432` (PostgreSQL) dan `127.0.0.1:6379` (Redis).
- Layanan `docker-compose.yml` khusus proyek memakai port terisolasi `127.0.0.1:25432` (PostgreSQL) dan `127.0.0.1:26379` (Redis).
- Aplikasi backend berjalan native di terminal host pada `127.0.0.1:28080`, sedangkan alokasi rencana frontend berada pada `127.0.0.1:23000`.

---

## 3. Tata Kelola Repositori

Rincian alur branch baru, hook lintas OS `.githooks/`, staging eksplisit, pemisahan commit tiap repositori, dan standar penulisan dokumentasi anti-AI diatur pada `.agents/rules/tata-kelola-multi-repo.md`.
