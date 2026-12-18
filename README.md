# ERP SaaS ID Workspace

Workspace multi-repo untuk pengelolaan layanan pendukung lokal dan koordinasi repositori di organisasi `erp-saas-id`.

## Daftar Sub-Repositori

| Direktori | Repositori Remote | Keterangan |
| :--- | :--- | :--- |
| `.github` | `git@github.com:erp-saas-id/.github.git` | Profil organisasi GitHub |
| `backend` | `git@github.com:erp-saas-id/backend.git` | Layanan backend API (Rust, Axum, SQLx) |
| `frontend` | `git@github.com:erp-saas-id/frontend.git` | Aplikasi frontend (Next.js) |

## Menjalankan Workspace

Buka berkas `erp-saas-id.code-workspace` pada editor agar pelacakan Git menampilkan repositori workspace beserta seluruh sub-repositori secara terpisah. Aktifkan Git hook pada masing-masing repositori memakai perintah berikut:

```bash
git config core.hooksPath .githooks
```

### Alokasi Port Layanan

| Layanan | Shared Docker Lokal | Docker Compose Proyek (`docker-compose.yml`) | Terminal Host |
| :--- | :--- | :--- | :--- |
| PostgreSQL 16 | `127.0.0.1:5432` | `127.0.0.1:25432` | - |
| Redis 8 | `127.0.0.1:6379` | `127.0.0.1:26379` | - |
| Backend Rust (`erp-backend`) | - | - | `127.0.0.1:28080` |
| Rencana Frontend (`next`) | - | - | `127.0.0.1:23000` |

### Opsi Layanan Pendukung

Untuk pengembangan harian memakai shared Docker lokal pada jaringan `services_default`, arahkan variabel basis data dan Redis di `backend/.env` ke `127.0.0.1:5432` dan `127.0.0.1:6379`. Jika membutuhkan container terisolasi khusus proyek, jalankan perintah berikut dari root workspace lalu arahkan konfigurasi ke port `25432` dan `26379`:

```bash
docker compose up -d
```

Layanan backend dan frontend dijalankan langsung di terminal host tanpa container aplikasi.
