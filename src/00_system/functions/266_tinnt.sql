-- Bravo Studio: cấp quyền và bật cấu hình để theo dõi câu lệnh
-- Máy chủ: PostgreSQL 17.0 (Debian 17.0-1.pgdg120+1)
-- Tài khoản nhận quyền: owner_b10_haisausau
-- Tài khoản đăng nhập: tinnt, chuyển sang owner_b10_haisausau bằng SET ROLE
--
-- Studio không tự chạy script này. Người quản trị máy chủ đọc kỹ rồi chạy.
-- Lệnh ALTER DATABASE đặt cấu hình cho mọi tài khoản vào CSDL B10_HaiSauSau, có hiệu lực từ lần đăng nhập sau.
-- Phiên đang mở, ví dụ phiên giữ sẵn của máy chủ ứng dụng, chỉ được ghi sau khi kết nối lại, hoặc trong lúc Studio ghi mọi câu toàn máy chủ.
-- Mục ghi "không bắt buộc" có thể bỏ qua, chỉ thiếu một số thông tin.

-- Phần 1: áp dụng ngay, không cần khởi động lại dịch vụ

-- Xem câu lệnh của mọi phiên.
GRANT pg_monitor TO "owner_b10_haisausau";

-- Huỷ câu lệnh, ngắt phiên khác (không bắt buộc).
GRANT pg_signal_backend TO "owner_b10_haisausau";

-- Tìm tệp nhật ký máy chủ đang ghi.
GRANT EXECUTE ON FUNCTION pg_catalog.pg_current_logfile(text) TO "owner_b10_haisausau";

-- Đọc cỡ tệp nhật ký.
GRANT EXECUTE ON FUNCTION pg_catalog.pg_stat_file(text, boolean) TO "owner_b10_haisausau";

-- Đọc nội dung tệp nhật ký.
GRANT EXECUTE ON FUNCTION pg_catalog.pg_read_binary_file(text, bigint, bigint, boolean) TO "owner_b10_haisausau";

-- Ghi nhật ký dạng jsonlog. Hiện tại: stderr.
-- Studio chỉ đọc jsonlog. Cần giữ cả nhật ký dạng chữ thì đặt 'stderr,jsonlog', dung lượng nhật ký tăng thêm khoảng 70%.
ALTER SYSTEM SET log_destination = 'jsonlog';

-- Ghi cả câu lệnh bên trong routine (không bắt buộc).
ALTER DATABASE "B10_HaiSauSau" SET session_preload_libraries = 'auto_explain';
ALTER DATABASE "B10_HaiSauSau" SET auto_explain.log_min_duration = 0;
ALTER DATABASE "B10_HaiSauSau" SET auto_explain.log_nested_statements = on;
ALTER DATABASE "B10_HaiSauSau" SET auto_explain.log_format = 'json';
ALTER DATABASE "B10_HaiSauSau" SET auto_explain.log_buffers = on;
ALTER DATABASE "B10_HaiSauSau" SET auto_explain.log_analyze = off;

-- Nạp sẵn auto_explain để phiên đang mở cũng ghi được câu lệnh trong routine (không bắt buộc).
ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements', 'auto_explain';

-- Tải thư viện pg_stat_statements khi máy chủ khởi động.
-- Đã có trong lệnh shared_preload_libraries ở trên.

-- Tạo extension pg_stat_statements.
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- Đo thời gian đọc ghi đĩa (không bắt buộc). Hiện tại: off.
ALTER SYSTEM SET track_io_timing = on;

-- Thống kê cả câu lệnh bên trong routine (không bắt buộc). Hiện tại: pg_stat_statements.track=top.
ALTER SYSTEM SET pg_stat_statements.track = 'all';

-- Giới hạn thư mục nhật ký trong khoảng 7 ngày (không bắt buộc). Hiện tại: log_truncate_on_rotation=off.
-- Mỗi ngày một tệp đặt tên theo thứ trong tuần, tuần sau ghi đè tệp cùng tên.
-- Xoay theo dung lượng phải tắt, vì máy chủ chỉ ghi đè khi xoay theo thời gian.
-- Tệp nhật ký đang có không bị ghi đè, xoá tay khi không cần. Phần Hoàn tác không gỡ mục này.
ALTER SYSTEM SET log_filename = 'postgresql-%a.log';
ALTER SYSTEM SET log_rotation_size = 0;
ALTER SYSTEM SET log_truncate_on_rotation = on;

-- Tải lại cấu hình.
SELECT pg_reload_conf();

-- Phần 2: cần khởi động lại dịch vụ PostgreSQL

-- Giữ đủ câu lệnh dài (không bắt buộc). Hiện tại: 1024.
-- Câu dài hơn giới hạn bị máy chủ cắt trước khi Studio đọc được.
ALTER SYSTEM SET track_activity_query_size = 4096;

-- Chạy xong phần này thì khởi động lại dịch vụ PostgreSQL. Tải lại cấu hình không đủ cho các mục trên.

-- Lưu ý dung lượng nhật ký
-- Nhật ký sẽ tăng nhanh. Đo trên một máy chủ ERP: lúc vắng 13 tới 72 MB mỗi giờ, trung bình 16 tới 87 MB mỗi giờ, cao điểm 105 tới 583 MB mỗi giờ.
-- Bật auto_explain thì gấp khoảng 1,8 lần các số trên.
-- Kiểm tra chỗ trống của thư mục nhật ký trước khi chạy. Mục giới hạn thư mục nhật ký ở phần 1 giữ khoảng 7 ngày.
-- Theo dõi xong thì chạy phần Hoàn tác ở cuối script để nhật ký ngừng tăng.

-- Hoàn tác: bỏ dấu -- ở đầu các lệnh dưới rồi chạy.
-- Các mục cần khởi động lại chỉ về giá trị cũ sau khi khởi động lại dịch vụ.
-- REVOKE pg_monitor FROM "owner_b10_haisausau";
-- REVOKE pg_signal_backend FROM "owner_b10_haisausau";
-- ALTER SYSTEM RESET track_activity_query_size;
-- REVOKE EXECUTE ON FUNCTION pg_catalog.pg_current_logfile(text) FROM "owner_b10_haisausau";
-- REVOKE EXECUTE ON FUNCTION pg_catalog.pg_stat_file(text, boolean) FROM "owner_b10_haisausau";
-- REVOKE EXECUTE ON FUNCTION pg_catalog.pg_read_binary_file(text, bigint, bigint, boolean) FROM "owner_b10_haisausau";
-- ALTER SYSTEM RESET log_destination;
-- ALTER DATABASE "B10_HaiSauSau" RESET session_preload_libraries;
-- ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_min_duration;
-- ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_nested_statements;
-- ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_format;
-- ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_buffers;
-- ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_analyze;
-- ALTER SYSTEM RESET shared_preload_libraries;
-- DROP EXTENSION IF EXISTS pg_stat_statements;
-- ALTER SYSTEM RESET track_io_timing;
-- ALTER SYSTEM RESET pg_stat_statements.track;
-- SELECT pg_reload_conf();
