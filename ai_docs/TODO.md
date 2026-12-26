# Task Checklist & Sprint Tracker (TODO)

Checklist theo dõi công việc chi tiết hàng tuần / sprint hiện tại.  
*Tham khảo lộ trình tổng thể tại [MASTER_TODO.md](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/ai_docs/MASTER_TODO.md) và kế hoạch timeline chi tiết theo biên bản 25/12/2026 tại [NB_266_Timeline_TrienKhai_20261226.md](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/docs/plan/NB_266_Timeline_TrienKhai_20261226.md).*

---

## 🔥 0. Sprint Chuẩn bị Chạy thử 04/01 & Mở dần tính năng đến 15/01 (Theo Biên bản 25/12)

### Chặng 1: Trước mở sổ chạy thử (26/12/2026 – 02/01/2027)
- [ ] **Hệ thống & Hạ tầng (`00_system`):**
  - [ ] Kiểm tra & tối ưu nguyên nhân **nhập liệu đang chậm**.
  - [ ] Phối hợp Mr Hải (Trường An) hoàn tất cài đặt **SSL** (Mục tiêu: **29/12**).
- [ ] **Phân quyền WinApp / WebApp:**
  - [ ] Thiết lập vai trò kiểm soát (Báo cáo/Chứng từ: Chỉ xem; Tính năng: Cấm).
  - [ ] Bổ sung vào giao diện Kế toán: *Lệnh nhập hàng, Lệnh điều chuyển nội bộ hàng, Yêu cầu trả hàng*.
  - [ ] Cấu hình vai trò Bán hàng, Mua hàng (xác nhận lại mục *Xem hóa đơn bán ra* ở vai trò Mua hàng) và khung phân quyền Thủ kho.
- [ ] **Dữ liệu đầu vào & Import (Cutoff 29/12 – 02/01):**
  - [ ] Nhận & import Danh mục vật tư (kèm quy cách: 1 mã = 1 quy cách), Đối tượng, Serial (file mua vào + bán ra cập nhật *đã bán*), Bảng giá bán tiêu chuẩn (**Ưu tiên**).
  - [ ] Nhận & import các Bảng giá mua/bán còn lại (Mr Vinh) và **Số dư đầu kỳ kho** không serial (Mrs Thanh + Lợi) vào **02/01**.
- [ ] **Mẫu in (`layouts/`):**
  - [ ] Đóng gói 9 mẫu in theo file Mr Lợi (3-4 liên tùy phiếu) & 2 mẫu đơn hàng từ Mr Vinh (*Đơn hàng mua hàng*, *Đơn đặt hàng bán*).

### Chặng 2: Chạy thử nội bộ / Nhập bù & Đóng băng Kho–Mua–Bán–MobileApp (04/01 – 15/01/2027)
- [ ] **Điều chuyển kho (`02_kho`):**
  - [ ] Chuyển *kho xuất* từ đầu phiếu xuống lưới chi tiết cho *Lệnh điều chuyển kho nội bộ* & *Phiếu nhập điều chuyển kho*; bỏ kế thừa sang Kế toán.
  - [ ] Bổ sung *Báo cáo tồn theo tháng nhập hàng* & kế thừa tạo phiếu thông báo.
  - [ ] Xây dựng *Phiếu điều chuyển Serial* (dùng giai đoạn đầu).
- [ ] **Luồng Bán hàng (`03_banhang`):**
  - [ ] Chuẩn hóa luồng 1-1-1 (*1 Yêu cầu giao – 1 Đơn hàng*; *1 Xuất kho bán – 1 Lệnh giao*; *1 Hóa đơn – 1 Phiếu xuất kho bán*).
  - [ ] Ràng buộc *Yêu cầu giao hàng* chỉ được xuất kho ở **vị trí bán hàng**.
- [ ] **MobileApp (9 nghiệp vụ):**
  - [ ] Đợt 1 (06–09/01): *Thông báo nhập hàng, Yêu cầu giao hàng, Thông báo điều chuyển kho, Điều chuyển vị trí, Kiểm kê*.
  - [ ] Đợt 2 (11–13/01): *Phiếu nhập khác, Phiếu xuất khác, Yêu cầu xuất trả hàng*, và *Thông báo trả hàng bán trả lại* (tạo mới từ MobileApp).

### Chặng 3: Kế toán, HĐĐT, Báo cáo thuế & Chốt số liệu 01/27 (16/01 – 10/02/2027)
- [ ] **Phân hệ Kế toán & HĐĐT (`04_ketoan`):**
  - [ ] Hóa đơn bán hàng kế thừa phiếu xuất bán (tách HĐ hàng bán `131/511,333` & hàng tặng `N64195/C511,333` vs giữ nguyên 0đ; theo dõi số dư & xử lý xuất hết trong 30 ngày).
  - [ ] Đề nghị điều chỉnh hóa đơn (loại tăng/giảm) & Hóa đơn điều chỉnh kế thừa.
  - [ ] Phối hợp Mr Vinh test nghiệp vụ HĐĐT (phát hành, hủy, điều chỉnh).
  - [ ] Báo cáo đối chiếu thuế (Đầu vào: **MISA Inbot**; Đầu ra: **API bảng kê hóa đơn**) & Báo cáo doanh số Mua vào / Bán ra.
  - [ ] Nhận đầu kỳ Kế toán (Cutoff **20/01**) & khớp Tồn kho Kế toán (1 kho Đào Trí) = Tổng tồn kho phân hệ Kho.
  - [ ] **01/02 – 10/02/2027:** Đổ doanh số mua/bán & phát sinh Kế toán tháng 01/27; chốt số dư Kho, Công nợ, Khế ước vay đầu kỳ **02/2027**.

---

## ⚡ 1. Công việc Kỹ thuật Hiện hữu Ưu tiên (Existing Tech Tasks)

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
