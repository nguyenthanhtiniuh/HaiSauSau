-- Bravo Studio: tắt ghi mọi câu lệnh vào nhật ký
-- Thư mục nhật ký: 6,8 GB, 22 tệp.
-- Studio không tự chạy script này. Người quản trị máy chủ đọc kỹ rồi chạy.

-- Cấu hình của CSDL B10_HaiSauSau. Phiên đăng nhập mới ngừng ghi ngay, phiên đang mở ghi tới khi đăng nhập lại.
ALTER DATABASE "B10_HaiSauSau" RESET log_statement;
ALTER DATABASE "B10_HaiSauSau" RESET log_min_duration_statement;
ALTER DATABASE "B10_HaiSauSau" RESET session_preload_libraries;
ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_min_duration;
ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_nested_statements;
ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_format;
ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_buffers;
ALTER DATABASE "B10_HaiSauSau" RESET auto_explain.log_analyze;

-- Chạy xong thì bấm Kiểm tra lại ở view Profiler.
-- Tệp nhật ký đã ghi vẫn còn, xoá tay khi không cần.