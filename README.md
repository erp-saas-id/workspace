# ERP SaaS ID Workspace

Workspace multi-repo untuk organisasi `erp-saas-id`.

## Daftar Sub-Repositori

| Direktori | Repositori Remote | Keterangan |
| :--- | :--- | :--- |
| `.github` | `git@github.com:erp-saas-id/.github.git` | Profil dan konfigurasi organisasi GitHub |
| `backend` | `git@github.com:erp-saas-id/backend.git` | Layanan backend API (Rust + Axum + SQLx) |
| `frontend` | `git@github.com:erp-saas-id/frontend.git` | Aplikasi frontend (Next.js) |

## Menjalankan Workspace

Buka berkas `erp-saas-id.code-workspace` pada editor agar pelacakan Git menampilkan repositori root beserta seluruh sub-repositori secara terpisah.

### Alokasi Port Layanan

| Layanan | Mode Shared Docker Lokal | Mode Compose Terisolasi (`docker-compose.yml`) | Terminal Host |
| :--- | :--- | :--- | :--- |
| PostgreSQL 16 | `127.0.0.1:5432` | `127.0.0.1:25432` | - |
| Redis 8 | `127.0.0.1:6379` | `127.0.0.1:26379` | - |
| Backend Rust (`erp-backend`) | - | - | `127.0.0.1:28080` |
| Rencana Frontend (`next`) | - | - | `127.0.0.1:23000` |

### Opsi Layanan Pendukung

- **Shared Docker workstation (pengembangan harian)**: arahkan `DATABASE_URL`, `MIGRATION_DATABASE_URL`, dan `REDIS_URL` pada `backend/.env` ke shared container pada `127.0.0.1:5432` dan `127.0.0.1:6379` (jaringan `services_default`).
- **Docker Compose terisolasi**: jalankan `docker compose up -d` dari root workspace untuk menyalakan container khusus proyek pada port `25432` (PostgreSQL) dan `26379` (Redis), lalu arahkan `backend/.env` ke port tersebut.
- **Aplikasi**: layanan backend dan frontend dijalankan langsung di terminal host melalui masing-masing toolchain tanpa container aplikasi.
