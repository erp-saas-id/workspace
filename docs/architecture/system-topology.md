# Topologi Sistem dan Struktur Multi-Repositori

Dokumen ini memetakan topologi target layanan serta struktur direktori di seluruh repositori organisasi `erp-saas-id`.

## Diagram Arsitektur Transisi dan Target

```mermaid
flowchart TD
    FE["frontend Next.js (127.0.0.1:23000)"] --> BFF["BFF Route Handler (/api/v1/...)"]
    BFF --> GW["api-gateway Rust/Axum (127.0.0.1:28080)"]
    GW --> MONO["monolith sementara (127.0.0.1:28089)"]
    GW --> ID["identity-service (HTTP 28101 / gRPC 28201)"]
    GW --> INV["inventory-service (HTTP 28102 / gRPC 28202)"]
    GW --> ACC["accounting-service (HTTP 28103 / gRPC 28203)"]
    GW --> AUD["audit-service (HTTP 28104 / gRPC 28204)"]
    ACC -->|"gRPC sinkron idempoten"| INV
    ID -->|"Outbox -> NATS JetStream"| NATS["NATS JetStream (24222 / 28222)"]
    INV -->|"Outbox -> NATS JetStream"| NATS
    ACC -->|"Outbox -> NATS JetStream"| NATS
    NATS --> AUD
    NATS --> ACC
    GW --> REDIS["Redis 8 (127.0.0.1:26379)"]
    ID --> PG["PostgreSQL 16 (127.0.0.1:25432)"]
    INV --> PG
    ACC --> PG
    AUD --> PG
```

## Struktur Direktori Target

```text
erp-saas-id/
├── .agents/
├── .githooks/
├── .github/
├── docker-compose.yml
├── erp-saas-id.code-workspace
├── README.md
├── docs/
│   ├── adr/
│   └── architecture/
│       ├── system-topology.md
│       ├── port-allocation.md
│       └── brand-evaluation.md
├── infra/
│   └── postgres/
│       └── init-databases.sql
├── backend/
│   ├── Cargo.toml
│   ├── Cargo.lock
│   ├── contracts/
│   │   ├── proto/
│   │   └── openapi/
│   ├── crates/
│   ├── services/
│   │   ├── monolith/
│   │   ├── api-gateway/
│   │   ├── identity-service/
│   │   ├── inventory-service/
│   │   ├── accounting-service/
│   │   └── audit-service/
│   └── docs/
│       ├── API_CONTRACT.md
│       ├── adr/
│       └── database/
│           └── ERD.md
└── frontend/
    ├── src/
    ├── package.json
    ├── README.md
    └── docs/
        └── adr/
```

Direktori `backend/services/monolith/` merupakan paket sementara selama migrasi bertahap Strangler Fig. Folder `backend/contracts/`, `backend/crates/`, dan masing-masing direktori layanan baru dibuat bertahap sesuai urutan paket OpenAPI, observabilitas, API Gateway, NATS JetStream, gRPC, dan ekstraksi layanan.

## Alur Komunikasi Lintas Layanan

1. Klien web berkomunikasi satu origin ke Next.js Route Handler (`/api/v1/[...path]`), yang meneruskan permintaan beserta header `x-tenant-slug` dari `Host` menuju `API_INTERNAL_URL` (`127.0.0.1:28080`).
2. Pada tahap awal sebelum `api-gateway` aktif, `services/monolith` mendengarkan langsung pada `127.0.0.1:28080`; setelah `api-gateway` aktif, `services/monolith` bergeser ke `127.0.0.1:28089` dan menerima rute yang belum diekstrak.
3. Panggilan sinkron internal berfrekuensi tinggi (pemeriksaan izin RBAC, validasi/pemotongan stok idempoten, dan referensi akun) memakai gRPC Protobuf dengan metadata wajib `x-tenant-id`, `x-request-id`, dan `traceparent`.
4. Event domain (`tenant.registered`, `invoice.voided`, `stock.mutated`, `audit.recorded`) dicatat atomik pada tabel `outbox_events` lalu disalurkan oleh worker ke NATS JetStream untuk diproses konsumen idempoten.
