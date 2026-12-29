-- ============================================================================
-- HaiSauSau - Hệ thống Audit & Versioning DDL (PostgreSQL 17)
-- File: 04_dbo_views.sql
-- Mục đích:
--   Tạo các View chỉ đọc trong schema dbo (theo quy chuẩn tiền tố vb00*)
--   để tra cứu nhanh hoặc gắn lên giao diện Bravo ERP / Bravo Studio
--   mà không làm lộ hay cho phép sửa bảng gốc trong schema sys_audit.
-- Lưu ý: Khuyến nghị chạy trước hoặc sau 05_baseline_seed.sql.
--        Các view vb00ddlaudit_* cũng được thêm vào exclude_object_patterns nếu muốn bỏ qua tự theo dõi.
-- ============================================================================

BEGIN;

CREATE OR REPLACE VIEW dbo.vb00ddlaudit_registry AS
SELECT
    r.registry_id,
    r.schema_name,
    r.object_type,
    r.object_name,
    r.object_identity,
    r.current_version,
    r.status,
    r.last_action,
    r.current_hash,
    r.first_seen_at,
    r.last_modified_at,
    r.last_modified_by,
    b.batch_code AS last_batch_code,
    b.title AS last_batch_title,
    r.current_definition,
    r.current_snapshot_json
FROM sys_audit.ddl_object_registry r
LEFT JOIN sys_audit.ddl_deployment_batch b
    ON b.batch_id = r.last_batch_id;

CREATE OR REPLACE VIEW dbo.vb00ddlaudit_history AS
SELECT
    l.log_id,
    l.registry_id,
    l.version_no,
    l.schema_name,
    l.object_type,
    l.object_name,
    l.object_identity,
    l.action_type,
    l.command_tag,
    l.session_user_name,
    l.current_user_name,
    l.client_addr,
    l.application_name,
    l.txid,
    l.batch_code,
    l.task_code,
    l.change_note,
    l.changed_at,
    l.hash_before,
    l.hash_after,
    l.definition_before,
    l.definition_after,
    l.raw_sql
FROM sys_audit.ddl_version_log l;

CREATE OR REPLACE VIEW dbo.vb00ddlaudit_batch AS
SELECT
    b.batch_id,
    b.batch_code,
    b.title,
    b.environment,
    b.status,
    b.task_ref,
    b.started_by,
    b.started_at,
    b.closed_at,
    b.closed_by,
    b.prod_deployed_at,
    b.prod_deployed_by,
    b.notes,
    COUNT(DISTINCT l.registry_id) AS changed_object_count,
    COUNT(l.log_id) AS total_ddl_events
FROM sys_audit.ddl_deployment_batch b
LEFT JOIN sys_audit.ddl_version_log l
    ON l.batch_id = b.batch_id
GROUP BY b.batch_id;

GRANT SELECT ON dbo.vb00ddlaudit_registry TO owner_b10_haisausau;
GRANT SELECT ON dbo.vb00ddlaudit_history TO owner_b10_haisausau;
GRANT SELECT ON dbo.vb00ddlaudit_batch TO owner_b10_haisausau;

COMMIT;
