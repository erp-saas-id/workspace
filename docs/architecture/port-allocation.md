# Alokasi Port Lokal Proyek

Dokumen ini menjadi acuan tunggal seluruh port jaringan lokal pada mesin pengembang agar tidak memakai port bawaan generik maupun berbenturan antar layanan.

## Aturan Pengikatan Port

1. Seluruh layanan proyek di host terikat secara eksplisit ke antarmuka `127.0.0.1` pada rentang `10000-32767`.
2. Port standar bawaan image (seperti `5432` dan `6379`) hanya berlaku pada jaringan internal container di dalam `docker-compose.yml` dan tidak dipublikasikan langsung ke host.
3. Sebelum mengaktifkan layanan atau port baru pada rentang rencana di bawah, lakukan pemindaian port aktif host (`ss -tuln` di Linux, `lsof -iTCP -sTCP:LISTEN -P -n` di macOS, `netstat -ano` di Windows).

## Matriks Port Proyek

| Layanan | Mode Eksekusi Lokal | Alamat Host | Status |
| :--- | :--- | :--- | :--- |
| PostgreSQL 16 (4 DB logis `erp_*_db`) | Container `docker-compose.yml` | `127.0.0.1:25432` | Aktif di `docker-compose.yml` |
| Redis 8 | Container `docker-compose.yml` | `127.0.0.1:26379` | Aktif di `docker-compose.yml` |
| Frontend Next.js | Native terminal host | `127.0.0.1:23000` | Aktif |
| Backend `monolith` (sebelum gateway aktif) | Native terminal host | `127.0.0.1:28080` | Aktif |
| `api-gateway` (mengambil alih titik masuk) | Native terminal host | `127.0.0.1:28080` | Alokasi rencana |
| `monolith` sementara (saat gateway aktif) | Native terminal host | `127.0.0.1:28089` | Alokasi rencana |
| `identity-service` HTTP / gRPC | Native terminal host | `127.0.0.1:28101` / `127.0.0.1:28201` | Alokasi rencana |
| `inventory-service` HTTP / gRPC | Native terminal host | `127.0.0.1:28102` / `127.0.0.1:28202` | Alokasi rencana |
| `accounting-service` HTTP / gRPC | Native terminal host | `127.0.0.1:28103` / `127.0.0.1:28203` | Alokasi rencana |
| `audit-service` HTTP / gRPC | Native terminal host | `127.0.0.1:28104` / `127.0.0.1:28204` | Alokasi rencana |
| NATS JetStream client / monitor | Container `docker-compose.yml` | `127.0.0.1:24222` / `127.0.0.1:28222` | Alokasi rencana |
| OTel Collector opsional gRPC / HTTP | Container `docker-compose.yml` (`observability`) | `127.0.0.1:24317` / `127.0.0.1:24318` | Alokasi rencana |
