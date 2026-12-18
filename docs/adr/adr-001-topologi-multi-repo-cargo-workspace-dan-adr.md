# ADR-001: Topologi Multi-Repo, Cargo Workspace Backend, dan Pembagian ADR Dua Tingkat

Tanggal: 2026-12-19
Status: Diterima

## Konteks

Platform ERP SaaS ID saat ini dikelola dalam empat repositori Git terpisah (`workspace`, `.github`, `backend`, `frontend`). Dokumen `README.md` pada `workspace` merencanakan pemecahan modular monolith `erp-backend` ke arsitektur multi-service (`api-gateway`, `identity-service`, `inventory-service`, `accounting-service`, `audit-service`) beserta gRPC, Message Broker, dan OpenAPI. Tanpa penetapan batas repositori, struktur workspace Rust, serta lokasi pencatatan Architecture Decision Records (ADR), evolusi berisiko memecah riwayat Git, memicu pergeseran versi kontrak antar layanan, dan mengaburkan kepemilikan keputusan teknis.

Selain itu, dokumentasi proyek sebelumnya mencampur standar infrastruktur `docker-compose.yml` proyek dengan konfigurasi layanan container pribadi pengembang, sehingga memicu ketidakkonsistenan acuan port lokal lintas repositori.

## Alternatif

1. **Polyrepo sembilan repositori (membuat lima repositori baru untuk tiap layanan backend di bawah orkestrator `backend`)**: Memberikan isolasi rilis dan hak akses GitHub per layanan sejak awal, tetapi memaksa alur multi-PR dan git tag berantai setiap kali kontrak Protobuf, event broker, atau tipe bersama berubah, serta melipatgandakan direktori build `target/` di host lokal.
2. **Monorepo tunggal (menggabungkan `workspace`, `backend`, dan `frontend` ke satu repositori)**: Menyederhanakan sinkronisasi lintas stack, tetapi merusak pemisahan repositori `backend` dan `frontend` yang sudah berjalan beserta siklus rilis dan pipeline CI masing-masing.
3. **Mempertahankan empat repositori dan mengonversi `backend` menjadi satu Cargo Workspace**: Menjaga batas repositori `workspace`, `.github`, `backend`, dan `frontend` tetap utuh sambil menempatkan kontrak Protobuf/OpenAPI, shared crates, dan biner layanan backend di dalam satu Cargo Workspace yang memiliki satu `Cargo.lock` dan satu folder `target/`.

Untuk tata kelola ADR, alternatif memusatkan seluruh ADR di `workspace/docs/adr/` menghilangkan konteks desain lokal saat `backend` atau `frontend` dibuka mandiri, sedangkan memecah ADR ke tiap folder sub-layanan di dalam `backend/services/` memfragmentasi keputusan dalam satu repositori Rust yang sama.

## Keputusan

1. Pertahankan topologi empat repositori Git di organisasi `erp-saas-id`: `workspace`, `.github`, `backend`, dan `frontend`.
2. Konversi repositori `backend` menjadi satu virtual Cargo Workspace (`Cargo.toml` root) yang berbagi satu `Cargo.lock` dan satu `target/` untuk seluruh `crates/*` dan `services/*`, sehingga perubahan kontrak Protobuf, event domain, atau DTO diverifikasi dalam satu kompilasi atomik `cargo test --workspace`. Pemecahan layanan ke repositori Git terpisah baru dipertimbangkan jika struktur tim benar-benar terbagi per domain layanan.
3. Terapkan pembagian ADR dua tingkat berdasarkan radius dampak tanpa berkas indeks `docs/adr/README.md` terpisah:
   - `workspace/docs/adr/` mencatat keputusan makro lintas repositori dan infrastruktur bersama.
   - `backend/docs/adr/` mencatat keputusan seluruh Cargo Workspace `backend` (termasuk keputusan khusus satu layanan memakai prefiks slug layanan, dilengkapi `services/<nama-layanan>/README.md` operasional).
   - `frontend/docs/adr/` mencatat keputusan arsitektur internal aplikasi Next.js.
4. Tetapkan `docker-compose.yml` di root `workspace` sebagai satu-satunya standar resmi infrastruktur stateful lokal pada alamat terikat `127.0.0.1` dengan port non-generik (`25432` untuk PostgreSQL 16 dan `26379` untuk Redis 8), dan hapus seluruh rujukan layanan Docker pribadi dari dokumentasi proyek.

## Konsekuensi

- Perubahan kontrak gRPC atau tipe bersama di `backend` cukup diverifikasi dalam satu Pull Request tanpa koordinasi tag antar repositori.
- Jika kelak satu layanan membutuhkan isolasi hak akses atau rilis independen, batas modul per biner dan direktori `services/<nama-layanan>/` di dalam Cargo Workspace tetap siap diekstrak ke repositori sendiri.
- Seluruh layanan aplikasi Rust dan Next.js tetap dijalankan native di terminal host pada port khusus di rentang `10000-32767` sementara infrastruktur stateful dijalankan melalui `docker-compose.yml`.

## Status Implementasi

Diterima dan diterapkan pada tahap fondasi melalui konversi `backend/` ke virtual Cargo Workspace (`services/monolith`), pengikatan port `127.0.0.1` pada `docker-compose.yml`, penghapusan rujukan layanan Docker pribadi, serta pembentukan struktur ADR dua tingkat pada ketiga repositori aktif.
