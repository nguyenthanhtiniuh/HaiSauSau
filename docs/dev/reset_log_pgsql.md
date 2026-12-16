# Hướng Dẫn Xử Lý Lỗi `could not seek in file` & Dọn Dẹp Nhật Ký (Log) PostgreSQL

Tài liệu này tổng hợp toàn bộ nguyên nhân và quy trình xử lý từng bước (step-by-step) đối với lỗi đọc/ghi tệp nhật ký JSON (`jsonlog`) và tình trạng tệp log PostgreSQL phình to gây chiếm dụng dung lượng máy chủ.

---

## 1. Nhận Diện Sự Cố & Nguyên Nhân Gốc Rễ

### Triệu chứng
* Hệ thống hoặc công cụ quản trị/Profiler báo lỗi:
  `[XX000] could not seek in file "log/postgresql-Wed.json": Invalid argument`
* Dung lượng nhật ký máy chủ tăng đột biến (ví dụ lên tới `7,6 GB`).

### Nguyên nhân chính
1. **Bật chế độ ghi nhật ký toàn bộ câu lệnh (`log_statement = 'all'`) và `auto_explain`:** Công cụ Profiler cấu hình PostgreSQL ghi lại mọi truy vấn SQL kèm execution plan dưới định dạng `jsonlog`, khiến dung lượng thư mục `log/` phình to nhanh chóng qua các ngày trong tuần.
2. **Xung đột con trỏ đọc/ghi (`seek` / `lseek`):** Khi tệp log quá lớn, bị cắt bớt (`truncate`) trong lúc xoay vòng, hoặc bị khóa/hỏng cấu trúc, các hàm đọc log hệ thống (như `pg_read_binary_file()` của Profiler) gọi tới vị trí `offset` không hợp lệ khiến hệ điều hành trả về lỗi `Invalid argument`.

---

## 2. Quy Trình Xử Lý & Dọn Dẹp Từng Bước (Step-by-Step)

### Bước 1: Xác định chính xác vị trí thư mục `log` và tệp đang ghi
Kết nối vào PostgreSQL bằng tài khoản quản trị (`postgres`) qua pgAdmin hoặc `psql`, chạy câu lệnh sau:

```sql
SELECT 
    current_setting('data_directory') AS data_dir,
    current_setting('log_directory') AS log_dir,
    pg_current_logfile('jsonlog') AS current_json_log;
```
* **Thư mục log thực tế:** Thường nằm tại `<data_dir>\<log_dir>` (ví dụ trên Windows: `C:\Program Files\PostgreSQL\16\data\log`).
* **Tệp đang ghi hiện tại:** Giá trị ở cột `current_json_log` (ví dụ: `log/postgresql-Wed.json`).

---

### Bước 2: Giải phóng file đang bị khóa và làm rỗng tệp lỗi

#### Cách 2A: Ép PostgreSQL xoay vòng (rotate) sang luồng ghi mới bằng SQL
Chạy lệnh sau để tiến trình `syslogger` đóng handle tệp cũ và mở luồng mới sạch sẽ mà không làm ngắt kết nối ứng dụng:
```sql
SELECT pg_rotate_logfile();
```

#### Cách 2B: Làm rỗng tệp log đang mở trên Windows (khi hệ điều hành báo *File in use*)
Mở **PowerShell** với quyền **Administrator** và chạy lệnh `Clear-Content` để xóa sạch dữ liệu bên trong tệp mà không làm mất file handle của PostgreSQL:
```powershell
Clear-Content "C:\Program Files\PostgreSQL\16\data\log\postgresql-Wed.json"
```

---

### Bước 3: Xóa toàn bộ các tệp log cũ của những ngày trước đó
Các tệp log của những ngày khác trong tuần (`Mon`, `Tue`, `Thu`...) không bị khóa và là nguyên nhân chính chiếm hàng GB dung lượng.

Mở **PowerShell (Administrator)** và thực hiện:
```powershell
# 1. Di chuyển vào thư mục log của PostgreSQL
cd "C:\Program Files\PostgreSQL\16\data\log"

# 2. Kiểm tra danh sách và dung lượng các tệp hiện có
Get-ChildItem | Select-Object Name, @{Name="Size(MB)";Expression={[math]::Round($_.Length / 1MB, 2)}}

# 3. Xóa toàn bộ các tệp log cũ, chỉ giữ lại tệp của ngày hiện tại (ví dụ: Wed)
Get-ChildItem -Exclude "*Wed*" | Remove-Item -Force
```

*(Nếu dùng **Linux**, sử dụng các lệnh tương đương sau:)*
```bash
cd /var/lib/postgresql/16/main/log
ls -lh
find . -type f ! -name "*Wed*" -delete
```

---

### Bước 4: Tắt chế độ ghi nhật ký toàn bộ câu lệnh SQL (Ngăn tái diễn)
Để ngăn nhật ký tiếp tục phình to trở lại sau khi dọn dẹp, hãy tắt cấu hình ghi toàn bộ truy vấn của Profiler.

Bạn có thể bấm nút **"Tạo script tắt nhật ký"** ngay trên giao diện Profiler, hoặc chạy trực tiếp khối lệnh SQL sau bằng quyền `postgres`:

```sql
-- Tắt ghi toàn bộ câu lệnh SQL và tham số
ALTER SYSTEM RESET log_statement;
ALTER SYSTEM RESET log_min_duration_statement;
ALTER SYSTEM RESET log_parameter_max_length;

-- Vô hiệu hóa việc ghi execution plan của auto_explain
ALTER SYSTEM RESET auto_explain.log_min_duration;
ALTER SYSTEM RESET auto_explain.log_nested_statements;

-- Đưa định dạng log về mặc định (stderr) thay vì jsonlog
ALTER SYSTEM RESET log_destination;

-- Tải lại cấu hình ngay lập tức (không cần restart dịch vụ PostgreSQL)
SELECT pg_reload_conf();
```

---

### Bước 5: Thiết lập giới hạn an toàn cho xoay vòng log (Khuyến nghị)
Cấu hình giới hạn dung lượng mỗi tệp log để đảm bảo ngay cả khi bật Profiler trong tương lai, log cũng không thể làm tràn ổ đĩa:

```sql
ALTER SYSTEM SET log_rotation_age = '1d';          -- Xoay vòng mỗi ngày
ALTER SYSTEM SET log_rotation_size = '100MB';      -- Giới hạn tối đa 100MB/tệp
ALTER SYSTEM SET log_truncate_on_rotation = 'on';  -- Tự động ghi đè tệp cũ theo chu kỳ
SELECT pg_reload_conf();
```

---

### Bước 6: Kiểm tra lại kết quả
1. Quay lại giao diện **Profiler**, nhấn nút **Làm mới (Refresh)** để xác nhận cảnh báo dung lượng `7,6 GB` đã biến mất.
2. Kiểm tra lại kết nối từ **Bravo Backend** để đảm bảo hệ thống hoạt động bình thường, không còn phát sinh mã lỗi `[XX000]`.