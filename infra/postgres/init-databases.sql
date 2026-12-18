SELECT 'CREATE DATABASE erp_identity_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'erp_identity_db')\gexec

SELECT 'CREATE DATABASE erp_inventory_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'erp_inventory_db')\gexec

SELECT 'CREATE DATABASE erp_accounting_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'erp_accounting_db')\gexec

SELECT 'CREATE DATABASE erp_audit_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'erp_audit_db')\gexec
