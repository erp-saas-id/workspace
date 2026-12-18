# ADR-002: Batas Layanan Domain, Empat Database RLS, dan Koordinasi Hibrida

Tanggal: 2026-12-19
Status: Diterima

## Konteks

Modular monolith `erp-backend` saat ini menggabungkan tujuh domain (`auth`, `tenant`, `rbac`, `users`, `inventory`, `accounting`, `audit`) pada satu basis data PostgreSQL 16 berisi 16 tabel (dua tabel global `tenants` dan `permissions`, serta 14 tabel spesifik tenant berproteksi `FORCE ROW LEVEL SECURITY`). Penelaahan basis kode menunjukkan ketergantungan sinkron lintas domain yang harus diurai sebelum pemisahan layanan dijalankan:

1. `InvoiceService::create` dan `InvoiceService::void` membuka satu `TenantTx` untuk memanggil modul `inventory`, `accounting`, dan `audit` sekaligus.
2. `AuthRepo::register_tenant_atomic` memanggil `seed_default_accounts` langsung di dalam transaksi pendaftaran tenant dan pembuatan user Owner.
3. Tabel operasional seperti `stock_movements`, `invoice_items`, `journal_entries`, dan `audit_logs` memiliki foreign key SQL lintas domain ke `users`, `products`, atau `warehouses`.

## Alternatif

1. **Lima layanan domain dengan pemisahan `sales` dan `accounting`**: Memisahkan penerbitan invoice dari buku besar double-entry memaksa transaksi terdistribusi tambahan antara penjualan dan jurnal akuntansi.
2. **Satu database bersama seluruh layanan baru**: Melanggar prasyarat batas kepemilikan data karena layanan berbeda tetap berpeluang melakukan query langsung lintas tabel milik domain lain.
3. **Empat layanan domain dengan empat database logis terisolasi serta koordinasi hibrida (gRPC sinkron + Transactional Outbox NATS JetStream)**: Menjaga kohesi transaksi akuntansi (`invoices` dan `journal_entries` tetap satu domain), menegakkan batas data per database dengan role `NOBYPASSRLS`, serta meminimalkan latensi tanpa mengorbankan konsistensi data.

## Keputusan

1. Petakan tujuh modul berjalan ke `api-gateway` ditambah empat layanan domain target:
   - `identity-service` (`auth`, `tenant`, `rbac`, `users`): memiliki `tenants`, `users`, `roles`, `permissions`, `role_permissions`, `user_roles`.
   - `inventory-service` (`inventory`): memiliki `products`, `warehouses`, `warehouse_stocks`, `stock_movements`.
   - `accounting-service` (`accounting`): memiliki `accounts`, `invoices`, `invoice_items`, `journal_entries`, `journal_lines`.
   - `audit-service` (`audit`): memiliki `audit_logs`.
2. Isolasikan persistensi ke empat database logis terpisah pada PostgreSQL 16 (`erp_identity_db`, `erp_inventory_db`, `erp_accounting_db`, `erp_audit_db`, dengan prefix default `erp_` dapat ditimpa melalui variabel lingkungan `.env` atau `DB_NAME_PREFIX`), masing-masing memakai role aplikasi non-superuser (`NOBYPASSRLS`), direktori `migrations/` sendiri, dan kebijakan `FORCE ROW LEVEL SECURITY` (`app.current_tenant_id`) pada seluruh tabel milik tenant. Keempat database berada pada satu instance PostgreSQL lokal selama pengembangan dan siap dipindahkan ke host server berbeda di produksi lewat `DATABASE_URL`.
3. Terapkan pola koordinasi hibrida lintas layanan:
   - Panggilan `accounting-service` ke `inventory-service` untuk validasi dan pemotongan stok saat pembuatan invoice berjalan sinkron via gRPC idempoten (`idempotency_key`) agar `/api/v1/invoices` tetap mengembalikan `201` atau `409` seketika, disertai RPC pelepasan stok sebagai kompensasi saga bila commit transaksi lokal `accounting-service` gagal.
   - Pencatatan `audit_logs` dan event domain (`tenant.registered`, `invoice.voided`, `stock.mutated`) berjalan asinkron memakai Transactional Outbox dan NATS JetStream (`async-nats`).
   - Untuk menutup race condition bila tenant baru langsung membuat invoice sebelum event `tenant.registered` selesai dikonsumsi, `accounting-service` menerapkan inisialisasi Chart of Accounts bawaan secara idempoten.
4. Jalankan transisi secara bertahap dengan pola Strangler Fig melalui `services/monolith` sementara, berurutan dari `audit-service`, `identity-service`, `inventory-service`, lalu `accounting-service` hingga `services/monolith` dihapus setelah seluruh jalur `/api/v1` beralih.

## Konsekuensi

- Tidak ada lagi foreign key SQL maupun query `JOIN` lintas empat layanan setelah ekstraksi; rujukan entitas antar domain (seperti `user_id`, `product_id`, dan `warehouse_id`) disimpan sebagai referensi UUID dan divalidasi lewat gRPC atau disinkronkan via event.
- Setiap tabel outbox dan tabel konsumen idempoten pada tiap layanan wajib menyertakan kolom `tenant_id` beserta kebijakan `FORCE ROW LEVEL SECURITY`.
- Jumlah koneksi pool PostgreSQL di lokal meningkat saat keempat layanan aktif bersamaan, sehingga batas `max_connections` per layanan di `.env` perlu dibatasi terukur.

## Status Implementasi

Diterima sebagai acuan arsitektur jangka panjang; pada tahap fondasi ini baru disiapkan skrip acuan inisialisasi empat database (`infra/postgres/init-databases.sql`) dan pemindahan kode berjalan ke `services/monolith` sebelum ekstraksi bertahap dimulai.
