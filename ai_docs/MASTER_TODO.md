# MASTER TODO - Lộ trình & Đặc tả Tính năng ERP HaiSauSau

Tài liệu quản lý tổng thể lộ trình phát triển, kiến trúc tính năng và ma trận tiến độ của hệ thống ERP BRAVO 8.x (CSDL: PostgreSQL / SQL Server).

---

## 🎯 1. Mục tiêu & Phạm vi Dự án
- **Hệ thống lõi:** BRAVO ERP 8.x
- **Hệ quản trị CSDL:** PostgreSQL / SQL Server (Schema: `dbo`)
- **Phạm vi nghiệp vụ:** Chuỗi cung ứng khép kín từ Mua hàng (PO/RC) ➔ Kho (DO/Sổ kho) ➔ Bán hàng (SO/SV) ➔ Kế toán.

---

## 📊 2. Ma trận Tiến độ theo Phân hệ

| Phân hệ | Mã module | Trọng số | Tiến độ | Trạng thái | Đầu mối phụ trách |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Hệ thống & Catalog** | `00_system` | 10% | 90% | 🟡 Hoàn thiện | Dev Core |
| **Mua hàng** | `01_muahang` | 25% | 75% | 🟡 Đang hoàn thiện | Module Lead |
| **Quản lý Kho** | `02_kho` | 35% | 80% | 🟡 Đang hoàn thiện | Module Lead |
| **Bán hàng** | `03_banhang` | 20% | 30% | 🟠 Đang phát triển | Dev |
| **Kế toán** | `04_ketoan` | 10% | 0% | ⚪ Chờ triển khai | Chưa giao |

---

## 📝 3. Đặc tả Tính năng Chi tiết (Epics & Features)

### 🛒 A. Phân hệ Mua hàng (`src/01_muahang`)
- [x] **Theo dõi Đơn đặt hàng mua (PO):**
  - **Function:** `ufn_vct_purchaseorderlist.sql`
  - **Mô tả:** Lọc dữ liệu PO theo khoảng ngày, nhà cung cấp, nhân viên mua hàng, mã vật tư, chi nhánh.
- [x] **Kế thừa dữ liệu Lệnh nhập hàng từ PO:**
  - **Function:** `ufn_b30bizdoc_convertfromb30bizdocdetail_rc.sql`, `ufn_vct_receiptcommandlist.sql`
  - **Mô tả:** Chuyển đổi dữ liệu từ chi tiết PO sang Lệnh nhập hàng (RC), tính số lượng còn lại cần nhập.
- [x] **Thủ tục lấy dữ liệu chi tiết chứng từ mua hàng:**
  - **Procedure:** `usp_b30bizdocdetail_getdata.sql`
- [ ] **Tính năng kế tiếp (Upcoming):**
  - [ ] Bổ sung quy trình phê duyệt Lệnh nhập hàng nhiều cấp (`DocProcess`).
  - [ ] Kiểm tra dung sai số lượng nhập hàng so với PO (+/- 5%).

---

### 📦 B. Phân hệ Quản lý Kho (`src/02_kho`)
- [x] **Nhập kho & Kế thừa từ Thông báo hàng về:**
  - **Function:** `ufn_b30statsdocitem_convertfromb30bizdocdetail_do.sql`, `ufn_vct_goodsarrivalnoticelist.sql`
- [x] **Theo dõi & Xử lý Trả hàng Nhà cung cấp:**
  - **Function:** `ufn_b30bizdocdetail_convertfrom_b30statsdocitem_sn.sql`, `ufn_stats_Trackwarehousereceipts.sql`, `ufn_b30statsdocitem_convertfromb30bizdocdetail_rr.sql`, `ufn_biz_Track_Supplier_Return_Requests.sql`
- [x] **Sổ kho, Thẻ kho & Tổng hợp tồn kho:**
  - **Views & Functions:** `vb30statsstockledger_post.sql`, `ufn_wh_vct_activitybyserialno.sql`, `ufn_Stats_ItemSummary.sql`
- [ ] **Tính năng kế tiếp (Upcoming):**
  - [ ] Tính năng cảnh báo tồn kho tối thiểu / an toàn tự động theo kho và vị trí.
  - [ ] Báo cáo phân tích tuổi hàng tồn kho (Aging Report) theo ngày nhập kho FIFO.

---

### 💼 C. Phân hệ Bán hàng (`src/03_banhang`)
- [x] **Theo dõi Phiếu bán hàng:**
  - **Function:** `ufn_b30statsdocitem_convertfromb30bizdocdetail_bh.sql`, `ufn_vct_salesvoucherlist.sql`
- [ ] **Tính năng kế tiếp (Upcoming):**
  - [ ] Xây dựng Function theo dõi Đơn đặt hàng bán (SO) chưa xuất kho.
  - [ ] Hoàn thiện thủ tục kế thừa Phiếu xuất kho bán hàng từ Phiếu bán hàng.

---

### 💳 D. Phân hệ Kế toán (`src/04_ketoan`)
- [ ] **Kế toán Kho & Giá vốn:** Tự động áp giá vốn xuất kho theo phương pháp bình quân / FIFO.
- [ ] **Đối chiếu Công nợ Mua/Bán:** Tích hợp đối soát hóa đơn mua vào, bán ra với số liệu kho.

---

## 🚀 4. Lộ trình Phát hành (Release Milestones)

- **v1.0 (Hiện tại):** 
  - Hoàn thiện luồng core Mua hàng -> Kho (PO -> GAN -> DO -> Trả hàng NCC).
  - Tái cấu trúc chuẩn hóa toàn bộ repository.
- **v1.1 (Dự kiến):**
  - Hoàn thiện phân hệ Bán hàng (SO, Xuất bán).
  - Tối ưu hóa hiệu năng câu lệnh SQL (Index & Query Execution Plan).
- **v2.0 (Dự kiến):**
  - Tích hợp đầy đủ hạch toán phân hệ Kế toán.
