# Evaluasi Penetapan Merek Bisnis

Dokumen ini mencatat hasil penelusuran awal penamaan komersial platform agar penetapan merek pada tahap akhir rilis terhindar dari konflik merek terdaftar maupun pengikatan dini pada kode sumber.

## Pemisahan Merek dari Identifier Teknis

1. Nama basis data (`erp_identity_db`, `erp_inventory_db`, `erp_accounting_db`, `erp_audit_db`), role runtime (`NOBYPASSRLS`), paket Cargo, dan namespace `.proto` tidak boleh diikat secara permanen ke nama merek pemasaran.
2. Prefix `erp_` pada basis data lokal dan `DB_NAME_PREFIX` bersifat dapat dikonfigurasi lewat variabel lingkungan `.env` untuk mencegah bentrok antar proyek tanpa memengaruhi skema tabel maupun logika aplikasi.
3. Merek bisnis hanya ditempatkan pada konfigurasi tampilan antarmuka, domain publik (`{tenant-slug}.<domain>.id`), serta materi rilis produk.

## Temuan Konflik Awal Kata Umum

Penelusuran web awal terhadap kandidat kata tunggal Bahasa Indonesia dan Sanskerta menunjukkan bahwa seluruh kandidat berikut sudah digunakan pada produk perangkat lunak ERP, SaaS, atau akuntansi komersial di Indonesia:

| Kandidat Kata | Bentrok Produk atau Perusahaan yang Ditemukan | Status Evaluasi |
| :--- | :--- | :--- |
| `Nata` | `NataBisnis`, `Nataarta`, dan `NataBuild` pada aplikasi akuntansi serta SaaS operasional | Tidak disarankan karena berisiko bentrok langsung pada kelas 9 dan 42 |
| `Karsa` | `KarsaTech` (ERP/keuangan/inventaris) dan aplikasi HRIS `Karsa` | Tidak disarankan karena sudah aktif di ranah ERP dan SaaS Indonesia |
| `Pilar` | `ERP by Pilar Integrasi` dan `Pillarsoft` pada sistem ERP serta akuntansi | Tidak disarankan karena kemiripan identitas langsung pada kategori sama |
| `Cakra` | `Cakrasoft` dan `PT Cakra Global Teknologi` pada akuntansi cloud serta ERP | Tidak disarankan karena sudah mapan di pasar perangkat lunak bisnis lokal |

## Kriteria Pemilihan Tahap Akhir

1. Gunakan kata ciptaan baru (neologisme) singkat berjumlah 5-8 huruf yang mudah dilafalkan dan cocok menjadi pola subdomain `{tenant-slug}.<merek>.id`, alih-alih kata kamus tunggal yang tingkat bentrok mereknya tinggi.
2. Sebelum penetapan merek resmi, lakukan pemeriksaan pangkalan data Pangkalan Data Kekayaan Intelektual (PDKI) DJKI (https://pdki-indonesia.dgip.go.id/) pada Kelas 9 (perangkat lunak) dan Kelas 42 (layanan SaaS), serta cek ketersediaan domain `.id` dan `.com`.
3. Contoh kata ciptaan awal seperti `Seltara` atau `Rantala` belum muncul sebagai merek produk ERP atau akuntansi komersial pada pencarian web awal, namun status hukum resminya di PDKI DJKI belum diverifikasi.
