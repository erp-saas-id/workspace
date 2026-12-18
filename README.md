# ERP SaaS ID Workspace

Workspace multi-repo untuk pengelolaan layanan pendukung lokal dan koordinasi repositori di organisasi `erp-saas-id`.

## Daftar Sub-Repositori

| Direktori | Repositori Remote | Keterangan |
| :--- | :--- | :--- |
| `.github` | `git@github.com:erp-saas-id/.github.git` | Profil organisasi GitHub |
| `backend` | `git@github.com:erp-saas-id/backend.git` | Layanan backend API (Rust, Axum, SQLx) |
| `frontend` | `git@github.com:erp-saas-id/frontend.git` | Aplikasi client web (Next.js App Router, React 19, TypeScript, Bun) |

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
| Frontend Web Next.js (`bun`) | - | - | `127.0.0.1:23000` |

### Opsi Layanan Pendukung

Untuk pengembangan harian memakai shared Docker lokal pada jaringan `services_default`, arahkan variabel basis data dan Redis di `backend/.env` ke `127.0.0.1:5432` dan `127.0.0.1:6379`. Jika membutuhkan container terisolasi khusus proyek, jalankan perintah berikut dari root workspace lalu arahkan konfigurasi ke port `25432` dan `26379`:

```bash
docker compose up -d
```

Layanan backend dan frontend dijalankan langsung di terminal host tanpa container aplikasi.

## Arsitektur Saat Ini dan Rencana Evolusi

### Arsitektur Saat Ini (Modular Monolith)

Layanan backend (`erp-backend`) berjalan sebagai satu proses Rust modular monolith yang dipisahkan dari aplikasi frontend (`frontend`). Ketujuh domain bisnis (`auth`, `tenant`, `rbac`, `users`, `inventory`, `accounting`, dan `audit`) berada dalam satu layanan API (`/api/v1`) dengan satu basis data PostgreSQL 16 (Row-Level Security per `tenant_id`) serta satu instance Redis 8. Transaksi lintas domain, termasuk pencatatan invoice penjualan, pemotongan stok gudang, jurnal buku besar double-entry, dan jejak audit, dijalankan sinkron di dalam satu transaksi ACID PostgreSQL.

### Rencana Evolusi Arsitektur dan Kontrak API

Jika beban lalu lintas, ukuran tim, atau kebutuhan skalabilitas tiap domain berkembang melewati batas layanan tunggal, evolusi arsitektur dan standar kontrak API diarahkan secara bertahap dengan lima komponen utama:

| Komponen | Peran pada Evolusi Arsitektur | Cakupan Penerapan |
| :--- | :--- | :--- |
| Multi-Service | Memecah modul domain menjadi layanan independen dengan siklus build, deployment, dan penskalaan terpisah | Pemisahan layanan inti seperti identitas dan RBAC, inventaris multi-gudang, penjualan dan akuntansi, serta pencatatan audit |
| API Gateway | Pintu masuk tunggal bagi klien untuk routing lintas layanan, terminasi TLS, resolusi tenant subdomain, validasi token awal, dan rate limiting | Menggantikan ekspos langsung satu layanan backend ke klien web maupun integrasi eksternal |
| gRPC | Komunikasi sinkron internal antar-layanan berbasis kontrak Protobuf dengan latensi rendah dan tipe data ketat | Panggilan internal berfrekuensi tinggi seperti validasi sesi/izin, cek ketersediaan stok, dan pembacaan referensi akun |
| Message Broker | Komunikasi asinkron berbasis event dengan pola transactional outbox untuk menjaga konsistensi antar-layanan | Publikasi event domain seperti pembuatan/pembatalan invoice, mutasi stok, sinkronisasi jurnal akuntansi, dan perekaman audit log |
| OpenAPI dan Swagger | Spesifikasi kontrak REST API terstandar (OpenAPI 3.1) beserta antarmuka eksplorasi dan pengujian endpoint interaktif (Swagger UI) | Generasi skema otomatis dari handler dan DTO layanan untuk validasi kontrak frontend, pembuatan tipe klien, serta pengujian endpoint secara interaktif |

Prasyarat sebelum memulai pemisahan ke multi-service dan pembukaan dokumentasi API interaktif:

- Batas kepemilikan data tiap domain ditentukan tegas agar layanan terpisah tidak membaca atau menulis langsung ke tabel milik layanan lain.
- Transaksi lintas domain yang sebelumnya bersifat ACID tunggal dialihkan ke pola transactional outbox, idempotency key, dan kompensasi (saga) untuk menangani kegagalan parsial.
- Observabilitas terdistribusi (structured logging dengan korelasi `X-Request-Id`, distributed tracing, dan metrik kesehatan per layanan) disiapkan sebelum layanan pertama diekstrak.
- Akses antarmuka Swagger UI dibatasi pada lingkungan pengembangan atau dilindungi autentikasi pada lingkungan produksi, sedangkan spesifikasi OpenAPI dipakai sebagai acuan validasi kontrak lintas tim.
