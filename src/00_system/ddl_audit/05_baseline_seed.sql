-- ============================================================================
-- HaiSauSau - Hệ thống Audit & Versioning DDL (PostgreSQL 17)
-- File: 05_baseline_seed.sql
-- Mục đích:
--   Chụp Baseline v1 cho toàn bộ Table, View, Materialized View, Function,
--   Procedure, Trigger và Index hiện hữu trong schema dbo và public.
--   Script an toàn để chạy lại (idempotent): chỉ chụp những object chưa có
--   trong sys_audit.ddl_object_registry.
-- ============================================================================

CALL sys_audit.usp_capture_baseline('Baseline v1 - Khởi tạo hệ thống Audit DDL B10_HaiSauSau');

-- Kiểm tra nhanh kết quả sau khi chụp baseline
SELECT
    schema_name,
    object_type,
    COUNT(*) AS total_objects
FROM sys_audit.ddl_object_registry
GROUP BY schema_name, object_type
ORDER BY schema_name, object_type;
