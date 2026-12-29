# Thiết Kế & Hướng Dẫn Triển Khai Hệ Thống Audit Versioning DDL (HaiSauSau)

Tài liệu đặc tả kiến trúc, thiết kế bộ bảng và quy trình vận hành hệ thống **Audit & Versioning tự động cho Table, View, Stored Procedure, Function, Trigger và Index** trên CSDL PostgreSQL 17 (`B10_HaiSauSau` — UAT & PROD).

---

## 1. Kiến Trúc Tổng Quan & Nguyên Lý Hoạt Động

Hệ thống sử dụng **Database Event Triggers** của PostgreSQL (`ddl_command_end` và `sql_drop`) kết hợp với bảng **Registry trạng thái hiện tại** và **Baseline v1** để tự động ghi vết mọi thay đổi DDL dù chạy từ Bravo Studio, pgAdmin, DBeaver, `psql` hay script triển khai.

```mermaid
flowchart TD
    DEV["Dev / DBA (tinnt, lamnd...)<br/>SET ROLE owner_b10_haisausau"] -->|"CREATE / ALTER / DROP / COMMENT"| PG["PostgreSQL 17 (B10_HaiSauSau)"]
    PG -->|"ddl_command_end"| TRG1["ufn_trg_ddl_command_end()<br/>SECURITY DEFINER"]
    PG -->|"sql_drop"| TRG2["ufn_trg_sql_drop()<br/>SECURITY DEFINER"]
    TRG1 -->|"Kiểm tra cấu hình & khử trùng lặp SHA-256"| REG["sys_audit.ddl_object_registry<br/>(Trạng thái & version mới nhất)"]
    TRG2 -->|"Ghi nhận DROP & giữ bản before"| REG
    TRG1 -->|"Append-only + Before/After + Actor + Batch"| LOG["sys_audit.ddl_version_log<br/>(Lịch sử từng phiên bản)"]
    TRG2 --> LOG
    TRG1 -.->|"Nếu lỗi & fail_open=TRUE"| ERR["sys_audit.ddl_audit_error_log<br/>+ RAISE WARNING (Không chặn ERP)"]
```

### Các quyết định thiết kế cốt lõi cho HaiSauSau
1. **Tách schema `sys_audit` riêng biệt:** Không đặt bảng gốc vào `dbo` để tránh nhiễu danh mục bảng B00/B20/B30 của Bravo ERP & Bravo Studio, đồng thời khóa quyền `INSERT/UPDATE/DELETE/TRUNCATE` với toàn bộ user thường (kể cả `owner_b10_haisausau`). Cần xem từ Bravo UI thì dùng các view chỉ đọc `dbo.vb00ddlaudit_*`.
2. **Định danh chính xác người sửa thực tế:** Trong môi trường HaiSauSau, dev đăng nhập tài khoản cá nhân (vd `tinnt`) rồi `SET ROLE owner_b10_haisausau`. Hệ thống luôn lưu cả `session_user` (`tinnt`) lẫn `current_user` (`owner_b10_haisausau`), kèm `inet_client_addr()`, `application_name`, `txid_current()`.
3. **Snapshot đa tầng (Code + JSONB cho Table):**
   - **View / Materialized View / Function / Procedure / Trigger / Index:** Lưu full định nghĩa SQL chuẩn hóa từ `pg_get_viewdef`, `pg_get_functiondef`, `pg_get_triggerdef`, `pg_get_indexdef`.
   - **Table:** Vì PostgreSQL không có `pg_get_tabledef()`, hàm `ufn_get_table_snapshot_json()` chụp cấu trúc cột, kiểu dữ liệu, `NOT NULL`, `DEFAULT`, `IDENTITY`, `GENERATED`, constraints (`PK/FK/UNIQUE/CHECK`), indexes, triggers và comment thành `JSONB`, đồng thời render ra chuỗi `CREATE TABLE ...` chuẩn hóa để đọc và diff dễ dàng.
4. **Khử trùng lặp (Deduplication):** Khi chạy lại script đồng bộ hàng loạt (như `convert_views_uat_to_prod_.sql`) bằng `CREATE OR REPLACE` mà hash SHA-256 định nghĩa không đổi, hệ thống không tăng version rác.
5. **Fail-open bảo vệ vận hành ERP:** Mọi ngoại lệ trong trigger được bắt lại, ghi vào `sys_audit.ddl_audit_error_log` và phát `RAISE WARNING`, tuyệt đối không làm sập giao dịch của người dùng hoặc Bravo ERP trên PROD.

---

## 2. Cấu Trúc Bộ Bảng (`sys_audit`)

| Bảng / View | Vai trò | Ghi chú quan trọng |
| :--- | :--- | :--- |
| `sys_audit.ddl_audit_config` | Bảng cấu hình (1 dòng) | Bật/tắt (`is_enabled`), danh sách schema theo dõi (`dbo`, `public`), pattern bỏ qua (`tmp_%`, `pg_temp%`), bật/tắt `dedup_unchanged` và `fail_open`. |
| `sys_audit.ddl_deployment_batch` | Quản lý đợt triển khai / Release | Gom các sửa đổi theo mã đợt (`BATCH-...`), môi trường (`DEV`/`UAT`/`PROD`), trạng thái (`OPEN` → `UAT_TESTED` → `READY_FOR_PROD` → `DEPLOYED_PROD`) và mã task. |
| `sys_audit.ddl_object_registry` | Trạng thái hiện tại của mỗi object | Khóa duy nhất `(schema_name, object_type, object_identity)` (hỗ trợ cả function overload) và đánh index `object_oid` (bắt được `RENAME`). Lưu `current_version`, `status` (`ACTIVE`/`DROPPED`), `current_hash`, `current_definition`. |
| `sys_audit.ddl_version_log` | Lịch sử các phiên bản (Append-only) | Lưu `version_no` (v1, v2, v3...), `action_type` (`BASELINE`, `CREATE`, `ALTER`, `CREATE OR REPLACE`, `DROP`, `RENAME`), `definition_before` / `definition_after`, `snapshot_before_json` / `snapshot_after_json`, `raw_sql`, actor, `txid`, `batch_id`, `task_code`, `change_note`. |
| `sys_audit.ddl_audit_error_log` | Nhật ký lỗi trigger nội bộ | Chỉ ghi khi chế độ `fail_open = TRUE` bắt được lỗi bất thường trong trigger. |
| `dbo.vb00ddlaudit_registry`<br/>`dbo.vb00ddlaudit_history`<br/>`dbo.vb00ddlaudit_batch` | View tra cứu tại `dbo` | Chỉ đọc (`SELECT`), tuân thủ tiền tố `vb00*` để dùng trên Bravo Studio / Bravo UI. |

---

## 3. Thứ Tự Cài Đặt (UAT & PROD)

Các script nằm tại [src/00_system/ddl_audit/](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/src/00_system/ddl_audit):

> [!IMPORTANT]
> Các file từ `01` đến `03` (và tốt nhất là toàn bộ bộ cài lần đầu) phải được chạy bằng tài khoản **superuser (`postgres`)** vì PostgreSQL bắt buộc quyền superuser để tạo `EVENT TRIGGER` và thiết lập hàm `SECURITY DEFINER` chống sửa/xóa bảng audit.

Chạy tuần tự 5 file sau trên từng database (`B10_HaiSauSau` UAT và `B10_HaiSauSau` PROD):

1. [01_schema_and_tables.sql](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/src/00_system/ddl_audit/01_schema_and_tables.sql) — Tạo schema `sys_audit`, 5 bảng lõi, index và phân quyền khóa sửa/xóa.
2. [02_functions_and_helpers.sql](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/src/00_system/ddl_audit/02_functions_and_helpers.sql) — Tạo các hàm chụp snapshot, helper quản lý batch/context, diff, rollback, export và `usp_capture_baseline`.
3. [03_event_triggers.sql](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/src/00_system/ddl_audit/03_event_triggers.sql) — Tạo 2 trigger function và bật `trg_sys_audit_ddl_end`, `trg_sys_audit_ddl_drop`.
4. [04_dbo_views.sql](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/src/00_system/ddl_audit/04_dbo_views.sql) — Tạo các view `dbo.vb00ddlaudit_*`.
5. [05_baseline_seed.sql](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/src/00_system/ddl_audit/05_baseline_seed.sql) — Chụp Baseline v1 toàn bộ đối tượng hiện có trên DB.

---

## 4. Hướng Dẫn Sử Dụng Hàng Ngày Cho Team Dự Án

### 4.1. Sửa lẻ bình thường (Không cần thao tác thêm)
Dev đăng nhập bằng user riêng (`tinnt`, `lamnd`...) rồi `SET ROLE owner_b10_haisausau` và chạy DDL bình thường. Hệ thống tự động ghi nhận `session_user_name`, `raw_sql`, `definition_before`, `definition_after`.

Nếu muốn gắn thêm mã task hoặc ghi chú cho giao dịch hiện tại (tùy chọn):
```sql
BEGIN;
SELECT sys_audit.ufn_set_context(
    p_task_code   => 'KHO-01',
    p_change_note => 'Sửa điều kiện lọc kho vị trí bán hàng'
);
CREATE OR REPLACE VIEW dbo.vb30statsdocinventory AS ...;
COMMIT;
```

### 4.2. Sửa / Deploy theo Đợt (Batch Release UAT → PROD)
Khi triển khai 1 tính năng gồm nhiều Table/View/Proc/Func:
```sql
-- 1. Mở batch ở đầu phiên làm việc
CALL sys_audit.usp_start_batch(
    p_batch_code  => 'BATCH-20261229-KHO',
    p_title       => 'Điều chuyển kho chi tiết theo lưới & serial',
    p_environment => 'UAT',
    p_task_ref    => 'CHẠNG-2-KHO'
);

-- 2. Chạy các lệnh CREATE/ALTER bình thường (mọi DDL tự gắn vào batch này)
-- ...

-- 3. Đóng batch khi hoàn tất
CALL sys_audit.usp_end_batch('BATCH-20261229-KHO', 'UAT_TESTED', 'Đã test OK trên UAT');
```

### 4.3. Tra cứu lịch sử, Diff và Lấy SQL Rollback
```sql
-- Xem 20 thay đổi gần nhất
SELECT
    log_id,
    changed_at AT TIME ZONE 'Asia/Ho_Chi_Minh' AS gio_vn,
    session_user_name AS nguoi_sua,
    object_type,
    schema_name || '.' || object_name AS doi_tuong,
    version_no,
    action_type,
    batch_code,
    task_code,
    change_note
FROM sys_audit.ddl_version_log
WHERE action_type <> 'BASELINE'
ORDER BY changed_at DESC
LIMIT 20;

-- So sánh phiên bản hiện tại với phiên bản ngay trước đó (cả Table lẫn View/Proc/Func)
SELECT *
FROM sys_audit.ufn_diff_object_versions_by_name('dbo', 'ufn_vct_receiptcommandlist');

-- So sánh cụ thể v1 với v3 của 1 bảng
SELECT *
FROM sys_audit.ufn_diff_object_versions_by_name('dbo', 'b30statsdoc', 1, 3);

-- Lấy câu SQL để Rollback về phiên bản trước đó (hoặc version cụ thể)
SELECT sys_audit.ufn_get_rollback_sql('dbo', 'ufn_vct_receiptcommandlist');
SELECT sys_audit.ufn_get_rollback_sql('dbo', 'ufn_vct_receiptcommandlist', 2);
```

### 4.4. Xuất danh sách thay đổi từ UAT để đối chiếu / đẩy lên PROD
```sql
-- Xuất tất cả thay đổi của 1 batch theo đúng thứ tự deploy (Table -> View -> Func -> Proc -> Index -> Trigger)
SELECT *
FROM sys_audit.ufn_export_batch_changes(p_batch_code => 'BATCH-20261229-KHO');

-- Hoặc xuất mọi thay đổi từ một mốc thời gian
SELECT *
FROM sys_audit.ufn_export_batch_changes(p_since => '2026-12-28 00:00:00+07');
```

**Mẹo đối chiếu lệch giữa UAT và PROD:** Chạy query sau trên cả UAT và PROD rồi so sánh cột `current_hash` và `current_version` (xuất Excel/CSV hoặc đối chiếu nhanh):
```sql
SELECT schema_name, object_type, object_identity, current_version, status, current_hash, last_modified_at, last_modified_by
FROM sys_audit.ddl_object_registry
ORDER BY schema_name, object_type, object_identity;
```

### 4.5. Tạm tắt / Bật lại Audit khẩn cấp (khi Restore / Bảo trì lớn)
```sql
-- Tạm tắt ghi audit (không cần drop event trigger)
CALL sys_audit.usp_set_audit_enabled(FALSE, 'Tạm tắt khi restore dữ liệu cutoff 02/01');

-- Bật lại sau khi xong
CALL sys_audit.usp_set_audit_enabled(TRUE, 'Bật lại sau bảo trì');
```
