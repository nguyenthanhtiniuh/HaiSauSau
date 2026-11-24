# Task Checklist & Sprint Tracker (TODO)

Checklist theo dõi công việc chi tiết hàng tuần / sprint hiện tại.  
*Tham khảo lộ trình tổng thể và đặc tả nghiệp vụ tại [MASTER_TODO.md](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/ai_docs/MASTER_TODO.md).*

---

## ⚡ 1. Công việc Ưu tiên Cao (In Progress / High Priority)

- [ ] **Kho (`src/02_kho`):**
  - [ ] Kiểm tra và đối soát kết quả tính toán số lượng chênh lệch trong `ufn_stats_Trackwarehousereceipts.sql` với dữ liệu thực tế.
  - [ ] Test lại view sổ kho `vb30statsstockledger_post.sql` khi có nhiều giao dịch đồng thời.
- [ ] **Mua hàng (`src/01_muahang`):**
  - [ ] Rà soát điều kiện lọc `BranchCode` và `UserId` trong `usp_b30bizdocdetail_getdata.sql`.
- [ ] **Layouts (`layouts/`):**
  - [ ] Import và kiểm tra giao diện các file XML layout mới trong `layouts/thongbao_nhaphang/` lên môi trường Test.

---

## 📋 2. Kế hoạch Tiếp theo (Next Up / Backlog)

- [ ] **Bán hàng (`src/03_banhang`):**
  - [ ] Xây dựng `ufn_vct_salesorderlist.sql` (Theo dõi Đơn đặt hàng bán).
  - [ ] Xây dựng thủ tục post chứng từ xuất bán `usp_b30statsdocitem_sales_post.sql`.
- [ ] **Tài liệu & Cấu trúc:**
  - [ ] Rà soát lại 6 file Excel trong `docs/schemas/` xem có trường nào mới cập nhật trên database nhưng chưa ghi nhận vào tài liệu không.

---

## 🐛 3. Theo dõi Lỗi & Cần tối ưu (Bug Tracker & Optimization)

| ID | Module | Mô tả lỗi / Vấn đề | Mức độ | Trạng thái |
| :---: | :---: | :--- | :---: | :---: |
| #01 | `02_kho` | Kiểm tra thời gian thực thi của `ufn_wh_vct_activitybyserialno.sql` khi dữ liệu serial lớn | Medium | ⏳ Cần tối ưu Index |
| #02 | `01_muahang` | Xác nhận giá trị mặc định của `p_docdate1` và `p_docdate2` trong các hàm theo dõi PO | Low | 🔍 Đang rà soát |

---

## ✅ 4. Đã hoàn thành gần đây (Recently Done)

- [x] Tái cấu trúc toàn bộ repository từ định dạng cũ sang mô hình chuẩn Enterprise (`src/`, `docs/`, `layouts/`, `tools/`).
- [x] Xóa bỏ các file trùng lặp (`vb30statsstockledger_post.sql`, `usp_b30bizdocdetail_getdata.sql`) và file rác `_old`, `_final`.
- [x] Chuyển đổi định dạng file layout từ `.txt` sang `.xml`.
- [x] Thiết lập `.gitignore` chống file rác Office/OneDrive và tạo `README.md` chuyên nghiệp.
- [x] Thiết lập khung tài liệu đặc tả tính năng `MASTER_TODO.md` và `TODO.md`.
