# ERP SaaS ID Workspace

Orkestrator multi-repo untuk organisasi `erp-saas-id`.

## Daftar Sub-Repositori

| Direktori | Repositori Remote | Keterangan |
| :--- | :--- | :--- |
| `.github` | `git@github.com:erp-saas-id/.github.git` | Profil dan konfigurasi organisasi GitHub |
| `backend` | `git@github.com:erp-saas-id/backend.git` | Layanan backend |
| `frontend` | `git@github.com:erp-saas-id/frontend.git` | Aplikasi frontend |

## Menjalankan Workspace

Buka berkas `erp-saas-id.code-workspace` pada editor agar pelacakan Git menampilkan repositori root beserta seluruh sub-repositori secara terpisah. Untuk layanan basis data atau broker bersama pada workstation lokal, gunakan container pada jaringan eksternal `services_default`.
