# Aturan Tata Kelola Multi-Repositori, Hook Lintas OS, & Dokumentasi

## 1. Batas Sub-Repositori & Alur Branch

- Setiap direktori (`workspace`, `.github`, `backend`, `frontend`) dikelola sebagai repositori Git independen. Dilarang mencampur perubahan lintas repositori dalam satu perintah commit atau Pull Request.
- Setiap pekerjaan baru di repositori mana pun wajib dimulai pada branch kerja baru (`<type>/<kebab-case-bahasa-indonesia>`) dari `main`.
- Commit dan push langsung ke cabang `main` atau `master` dilarang dan dicegah oleh hook lokal `.githooks/`.

## 2. Portabilitas Hook & Skrip

- Seluruh hook dan skrip di `.githooks/` dan `.agents/` ditulis tanpa path absolut sistem operasi dan tanpa ketergantungan pada biner spesifik Linux agar dapat berjalan langsung di Linux, macOS, dan Windows (Git Bash).
- Pastikan seluruh berkas dalam `.githooks/` memiliki mode executable dan diaktifkan melalui `git config core.hooksPath .githooks`.

## 3. Standar Dokumentasi & Rilis

- Seluruh dokumen Markdown, deskripsi Pull Request, serta Release Notes ditulis lugas, faktual, bebas serapan AI kaku, bebas kontras semu, bebas penebalan label artifisial berulang, dan bebas tanda pisah panjang (`—`, `–`).
- Dilarang menyertakan komentar di dalam blok kode Markdown.
- Perubahan berkas `.agents/**` tidak dicantumkan pada pesan commit, judul PR, badan PR, maupun catatan rilis apabila digabung dengan perubahan lain.
