-- ============================================================================
-- HaiSauSau - Hệ thống Audit & Versioning DDL (PostgreSQL 17)
-- File: 01_schema_and_tables.sql
-- Mục đích: Khởi tạo schema sys_audit, các bảng lưu vết phiên bản DDL,
--           đợt triển khai (batch), cấu hình và nhật ký lỗi fail-open.
-- Lưu ý phân quyền:
--   - Chạy script này bằng tài khoản superuser (postgres) để đảm bảo
--     các bảng audit được bảo vệ (không ai có thể DELETE/TRUNCATE lịch sử).
--   - Tài khoản vận hành (owner_b10_haisausau) được cấp quyền SELECT và EXECUTE
--     thông qua các hàm/thủ tục SECURITY DEFINER ở file 02.
-- ============================================================================

BEGIN;

CREATE SCHEMA IF NOT EXISTS sys_audit;

COMMENT ON SCHEMA sys_audit IS
    'Schema lưu trữ hệ thống Audit & Versioning DDL (Table, View, Proc, Func, Trigger, Index) cho B10_HaiSauSau';

-- ----------------------------------------------------------------------------
-- 1. Bảng cấu hình hệ thống Audit (Singleton)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sys_audit.ddl_audit_config (
    config_id               SMALLINT PRIMARY KEY DEFAULT 1 CHECK (config_id = 1),
    is_enabled              BOOLEAN NOT NULL DEFAULT TRUE,
    include_schemas         TEXT[] NOT NULL DEFAULT ARRAY['dbo', 'public'],
    exclude_object_patterns TEXT[] NOT NULL DEFAULT ARRAY['tmp_%', 'pg_temp%'],
    tracked_object_types    TEXT[] NOT NULL DEFAULT ARRAY[
        'table',
        'view',
        'materialized view',
        'function',
        'procedure',
        'trigger',
        'index'
    ],
    dedup_unchanged         BOOLEAN NOT NULL DEFAULT TRUE,
    fail_open               BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    updated_by              TEXT NOT NULL DEFAULT session_user,
    notes                   TEXT
);

INSERT INTO sys_audit.ddl_audit_config (
    config_id,
    is_enabled,
    include_schemas,
    exclude_object_patterns,
    dedup_unchanged,
    fail_open,
    notes
)
VALUES (
    1,
    TRUE,
    ARRAY['dbo', 'public'],
    ARRAY['tmp_%', 'pg_temp%'],
    TRUE,
    TRUE,
    'Cấu hình mặc định: theo dõi schema dbo, public; bỏ qua bảng tạm; chống trùng version khi code không đổi; fail-open bảo vệ ERP.'
)
ON CONFLICT (config_id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 2. Bảng quản lý Đợt triển khai / Release Batch (UAT -> PROD)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sys_audit.ddl_deployment_batch (
    batch_id         BIGSERIAL PRIMARY KEY,
    batch_code       VARCHAR(64) NOT NULL UNIQUE,
    title            VARCHAR(255) NOT NULL,
    environment      VARCHAR(32) NOT NULL DEFAULT 'UAT'
                     CHECK (environment IN ('DEV', 'UAT', 'PROD')),
    status           VARCHAR(32) NOT NULL DEFAULT 'OPEN'
                     CHECK (status IN ('OPEN', 'UAT_TESTED', 'READY_FOR_PROD', 'DEPLOYED_PROD', 'CANCELLED')),
    task_ref         VARCHAR(128),
    started_by       TEXT NOT NULL DEFAULT session_user,
    started_at       TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    closed_at        TIMESTAMPTZ,
    closed_by        TEXT,
    prod_deployed_at TIMESTAMPTZ,
    prod_deployed_by TEXT,
    notes            TEXT
);

CREATE INDEX IF NOT EXISTS ix_ddl_deployment_batch_status
    ON sys_audit.ddl_deployment_batch (status, started_at DESC);

-- ----------------------------------------------------------------------------
-- 3. Bảng Registry trạng thái hiện tại của từng đối tượng DB
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sys_audit.ddl_object_registry (
    registry_id           BIGSERIAL PRIMARY KEY,
    schema_name           NAME NOT NULL,
    object_type           VARCHAR(32) NOT NULL,
    object_identity       TEXT NOT NULL,
    object_name           TEXT NOT NULL,
    object_oid            OID,
    current_version       INTEGER NOT NULL DEFAULT 1,
    status                VARCHAR(16) NOT NULL DEFAULT 'ACTIVE'
                          CHECK (status IN ('ACTIVE', 'DROPPED')),
    current_hash          CHAR(64),
    current_definition    TEXT,
    current_snapshot_json JSONB,
    first_seen_at         TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    last_modified_at      TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    last_modified_by      TEXT NOT NULL DEFAULT session_user,
    last_action           VARCHAR(32),
    last_batch_id         BIGINT REFERENCES sys_audit.ddl_deployment_batch (batch_id),
    CONSTRAINT uq_ddl_object_registry_identity
        UNIQUE (schema_name, object_type, object_identity)
);

CREATE INDEX IF NOT EXISTS ix_ddl_object_registry_oid
    ON sys_audit.ddl_object_registry (object_oid)
    WHERE object_oid IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_ddl_object_registry_name
    ON sys_audit.ddl_object_registry (schema_name, object_name, object_type);

CREATE INDEX IF NOT EXISTS ix_ddl_object_registry_modified
    ON sys_audit.ddl_object_registry (last_modified_at DESC);

-- ----------------------------------------------------------------------------
-- 4. Bảng Lịch sử phiên bản DDL (Append-only)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sys_audit.ddl_version_log (
    log_id               BIGSERIAL PRIMARY KEY,
    registry_id          BIGINT NOT NULL REFERENCES sys_audit.ddl_object_registry (registry_id),
    version_no           INTEGER NOT NULL,
    schema_name          NAME NOT NULL,
    object_type          VARCHAR(32) NOT NULL,
    object_identity      TEXT NOT NULL,
    object_name          TEXT NOT NULL,
    object_oid           OID,
    action_type          VARCHAR(32) NOT NULL
                         CHECK (action_type IN ('BASELINE', 'CREATE', 'ALTER', 'CREATE OR REPLACE', 'DROP', 'RENAME')),
    command_tag          TEXT NOT NULL,
    definition_before    TEXT,
    definition_after     TEXT,
    snapshot_before_json JSONB,
    snapshot_after_json  JSONB,
    hash_before          CHAR(64),
    hash_after           CHAR(64),
    raw_sql              TEXT,
    session_user_name    TEXT NOT NULL DEFAULT session_user,
    current_user_name    TEXT NOT NULL DEFAULT current_user,
    client_addr          INET,
    client_port          INTEGER,
    application_name     TEXT,
    backend_pid          INTEGER,
    txid                 BIGINT,
    batch_id             BIGINT REFERENCES sys_audit.ddl_deployment_batch (batch_id),
    batch_code           VARCHAR(64),
    task_code            VARCHAR(128),
    change_note          TEXT,
    changed_at           TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),
    CONSTRAINT uq_ddl_version_log_reg_ver
        UNIQUE (registry_id, version_no)
);

CREATE INDEX IF NOT EXISTS ix_ddl_version_log_changed_at
    ON sys_audit.ddl_version_log (changed_at DESC);

CREATE INDEX IF NOT EXISTS ix_ddl_version_log_object
    ON sys_audit.ddl_version_log (schema_name, object_name, version_no DESC);

CREATE INDEX IF NOT EXISTS ix_ddl_version_log_actor
    ON sys_audit.ddl_version_log (session_user_name, changed_at DESC);

CREATE INDEX IF NOT EXISTS ix_ddl_version_log_batch
    ON sys_audit.ddl_version_log (batch_id, changed_at)
    WHERE batch_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_ddl_version_log_txid
    ON sys_audit.ddl_version_log (txid);

-- ----------------------------------------------------------------------------
-- 5. Bảng ghi nhận lỗi nội bộ của Event Trigger (khi chạy chế độ fail-open)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sys_audit.ddl_audit_error_log (
    error_id          BIGSERIAL PRIMARY KEY,
    event_name        TEXT,
    command_tag       TEXT,
    error_state       TEXT,
    error_message     TEXT,
    error_detail      TEXT,
    error_context     TEXT,
    raw_sql           TEXT,
    session_user_name TEXT DEFAULT session_user,
    current_user_name TEXT DEFAULT current_user,
    occurred_at       TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp()
);

-- ----------------------------------------------------------------------------
-- 6. Phân quyền bảo vệ dữ liệu Audit (Chống sửa/xóa lịch sử)
-- ----------------------------------------------------------------------------
REVOKE ALL ON SCHEMA sys_audit FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA sys_audit FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA sys_audit FROM PUBLIC;

GRANT USAGE ON SCHEMA sys_audit TO owner_b10_haisausau;
GRANT SELECT ON ALL TABLES IN SCHEMA sys_audit TO owner_b10_haisausau;

COMMIT;
