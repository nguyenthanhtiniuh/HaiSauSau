# Kế hoạch & Timeline Triển khai ERP BRAVO — Hai Sáu Sáu (NB_266)

- **Ngày lập kế hoạch:** 26/12/2026
- **Tài liệu căn cứ:**
  - [NB_266_BienBanCongViec_20261225.docx](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/docs/plan/NB_266_BienBanCongViec_20261225.docx) (Biên bản tiến độ công việc ngày 25/12/2026)
  - [NB_Kế hoạch triển khai phần mềm_266_20261118.docx](file:///c:/Users/tinnt.BRAVO/OneDrive/Tài%20liệu/GitHub/HaiSauSau/docs/plan/NB_K%E1%BA%BF%20ho%E1%BA%A1ch%20tri%E1%BB%83n%20khai%20ph%E1%BA%A7n%20m%E1%BB%81m_266_20261118.docx) (Kế hoạch tổng thể hợp đồng `BRAVO-HSS/MNCCY1/20260818`)
- **Chiến lược Go-live (Đã thống nhất):**
  1. **Triển khai cuốn chiếu:** Phân hệ **Kho – Mua hàng – Bán hàng – MobileApp** chạy thử nội bộ / nhập liệu bù từ **04/01/2027**, Dev vừa sửa lỗi vừa mở dần tính năng đến **15/01/2027**.
  2. **Phân hệ Kế toán & HĐĐT:** Hoàn thiện tính năng và đối chiếu đầu kỳ trong nửa cuối **01/2027**, sau đó **đổ dữ liệu phát sinh tháng 01/2027** và **chốt số dư đầu kỳ 02/2027** (trong khoảng **01/02 – 10/02/2027**).
  3. **Bám mốc hợp đồng:** Nghiệm thu chạy thử **14/02 – 18/02/2027**, Hỗ trợ vận hành đến **28/02/2027**, Nghiệm thu chính thức **01/03 – 05/03/2027**.
- **Quy ước lịch làm việc:** Ngày làm việc hành chính (Thứ 2 – Thứ 7; nghỉ Chủ Nhật 27/12, nghỉ Tết Dương lịch Thứ Sáu 01/01/2027, nghỉ Chủ Nhật 03/01).

---

## 1. Tổng quan Lộ trình & Các Mốc (Milestones)

```mermaid
flowchart LR
    P1["GĐ 1: 26/12 - 02/01<br/>Hạ tầng, SSL, Danh mục,<br/>Phân quyền, Mẫu in lõi, Đầu kỳ kho"] --> P2["GĐ 2: 04/01 - 15/01<br/>Chạy thử/Nhập bù Kho-Mua-Bán,<br/>Mở dần Luồng bán, Điều chuyển, MobileApp"]
    P2 --> P3["GĐ 3: 16/01 - 31/01<br/>Dev Kế toán, HĐĐT, Thuế MISA Inbot,<br/>Nhận & Khớp Số dư đầu kỳ Kế toán"]
    P3 --> P4["GĐ 4: 01/02 - 10/02<br/>Đổ doanh số & phát sinh 01/27,<br/>Chốt số dư đầu kỳ 02/27"]
    P4 --> P5["GĐ 5: 14/02 - 05/03<br/>Nghiệm thu chạy thử 14-18/02<br/>Nghiệm thu chính thức 01-05/03"]
```

| Mốc | Ngày mục tiêu | Điều kiện hoàn thành (Exit Criteria) |
| :--- | :---: | :--- |
| **M1 — Cutoff dữ liệu lõi Đợt 1** | **29/12/2026** | Nhận đủ Danh mục vật tư (kèm quy cách), Đối tượng, Serial (mua vào/bán ra), Bảng giá bán tiêu chuẩn (Mr Vinh); hoàn tất SSL (Mr Hải). |
| **M2 — Cutoff dữ liệu Đợt 2 & Đầu kỳ kho** | **30/12 – 02/01** | Nhận các bảng giá còn lại + 2 mẫu in đơn hàng (Mr Vinh); chốt Số dư đầu kỳ kho không serial (Mrs Thanh + Lợi) tại cuối 31/12 để import xong ngày **02/01/2027**. |
| **M3 — Mở sổ chạy thử / Nhập bù 01/2027** | **04/01/2027** | Hệ thống hết chậm nhập liệu, có SSL, đủ phân quyền WinApp/WebApp, có mẫu in Mr Lợi & số dư đầu kỳ kho để bắt đầu nhập liệu bù Kho/Mua/Bán. |
| **M4 — Đóng băng tính năng Kho–Mua–Bán–MobileApp** | **15/01/2027** | Hoàn thành đủ 9 nghiệp vụ MobileApp, sửa xong luồng Điều chuyển kho (xuống lưới chi tiết, tồn theo tháng nhập), Phiếu ĐC Serial, Luồng bán hàng 1-1-1, phân quyền Thủ kho. |
| **M5 — Cutoff Số dư đầu kỳ Kế toán** | **20/01/2027** | Nhận đủ Số dư đầu TK, Công nợ hạn TT (phải thu/phải trả), Khế ước vay, Tài sản, Trích trước; đối khớp tổng tồn kho phân hệ Kho = Kho Đào Trí Kế toán. |
| **M6 — Sẵn sàng Kế toán, HĐĐT & Báo cáo thuế** | **31/01/2027** | Xong Hóa đơn bán hàng (tách/giữ hàng tặng, theo dõi 30 ngày), Đề nghị ĐC & HĐĐT, Đối chiếu thuế (MISA Inbot / API bảng kê), BC doanh số mua/bán. |
| **M7 — Chốt số liệu tháng 01/27 & Đầu kỳ 02/27** | **10/02/2027** | Đổ xong doanh số mua/bán & toàn bộ phát sinh Kế toán tháng 01/27; chốt số dư Kho, Công nợ, Khế ước vay đầu kỳ **02/2027**. |
| **M8 — Nghiệm thu chạy thử** | **14/02 – 18/02/2027** | Rà soát toàn bộ tồn đọng và ký Biên bản nghiệm thu chạy thử. |
| **M9 — Nghiệm thu chính thức** | **01/03 – 05/03/2027** | Chốt kỳ tháng 02/2027, hoàn thiện báo cáo và ký Biên bản nghiệm thu dự án. |

---

## 2. Đường găng & Các Rủi ro Phụ thuộc (Critical Path & Blockers)

1. **Hạ tầng & Hiệu năng (Chặn trực tiếp M3):**
   - Lỗi **nhập liệu chậm** cần xác định nguyên nhân (SQL query/index/view hay cấu hình server/mạng) và xử lý trước khi user vào nhập bù ngày 04/01.
   - **SSL (Mr Hải — Trường An):** Cần cài đặt sớm trước khi mở WebApp/MobileApp rộng rãi cho nhân sự Hai Sáu Sáu.
2. **Dữ liệu đầu vào từ Mr Vinh & Mrs Thanh + Lợi (Chặn Import đầu kỳ):**
   - Danh mục vật tư bổ sung **quy cách đóng gói** (1 mã hàng = 1 quy cách; phát sinh quy cách mới tạo mã mới) phải chuẩn hóa trước khi phát sinh chứng từ nhập/xuất để tránh lệch mã hàng sau này.
   - Danh mục Serial cần **cả 2 file (mua vào & bán ra)** để cập nhật chính xác trạng thái `đã bán`.
   - Số dư đầu kỳ kho (mã hàng, kho, vị trí, không serial) cần khóa số tại thời điểm 31/12/2026 để đổ vào ngày 02/01/2027.
3. **Điểm cần xác nhận lại với Hai Sáu Sáu:**
   - **Phân quyền Vai trò mua hàng (Mục 2 biên bản):** Biên bản ghi *"Xem hóa đơn bán ra"* ở cả Vai trò bán hàng và Vai trò mua hàng — cần xác nhận với Hai Sáu Sáu xem Vai trò mua hàng có thực sự là *"Xem hóa đơn mua vào"* (lỗi gõ nhầm biên bản) hay giữ nguyên.
   - **Đánh giá quy trình kho bổ sung (Mục 7):** Hai Sáu Sáu sẽ đánh giá thêm quy trình *Đổi trả hàng, theo dõi quỹ giảm giá, điều chỉnh hóa đơn* — cần chốt phạm vi trước **12/01/2027** để không làm trượt mốc 15/01.
   - **Danh sách CCDC (Mục 12):** Hiện tại Hai Sáu Sáu không theo dõi, cần xác nhận bỏ qua khi import đầu kỳ kế toán.

---

## 3. Kế hoạch Chi tiết Theo Ngày (Giai đoạn 1 & 2: 26/12/2026 – 15/01/2027)

### Giai đoạn 1: Chuẩn bị Hạ tầng, Danh mục, Phân quyền, Mẫu in lõi & Số dư kho (26/12 – 02/01/2027)

| Ngày | Thứ | Nhóm phụ trách | Đầu việc cụ thể (Theo Biên bản 25/12) | Đầu ra / Trạng thái cần đạt |
| :--- | :---: | :--- | :--- | :--- |
| **26/12** | T7 | **Hạ tầng / DBA**<br>**Triển khai / DL** | • Kiểm tra nguyên nhân **nhập liệu đang chậm** (trace SQL, index, view `01_muahang` / `02_kho`, tài nguyên server).<br>• Gửi bộ file mẫu (template) chuẩn BRAVO & nhắc deadline **29–30/12** cho Mr Vinh, Mrs Thanh, Lợi, Mr Hải.<br>• Thu thập đủ bộ file mẫu in của Mr Lợi (9 mẫu). | • Xác định root-cause chậm nhập liệu.<br>• KH nhận đủ template & lịch cutoff. |
| **27/12** | CN | *(Nghỉ Chủ nhật)* | — | — |
| **28/12** | T2 | **Hạ tầng / DBA**<br>**Triển khai / DL**<br>**Dev Mua–Bán–Mẫu in** | • Tối ưu hiệu năng nhập liệu (fix query/index/cấu hình server) & test đo thời gian phản hồi.<br>• Phối hợp **Mr Hải (Trường An)** triển khai cài đặt **SSL**.<br>• Thiết kế/đóng gói đợt 1 các mẫu in từ file Mr Lợi: *Thông báo nhập hàng (3 liên), Phiếu nhập kho (3 liên), Phiếu xuất trả hàng (3 liên), Yêu cầu giao hàng (3 liên), Phiếu xuất kho (4 liên)*.<br>• Đôn đốc Mr Vinh chốt Danh mục vật tư (quy cách), Đối tượng, Serial, Bảng giá bán tiêu chuẩn. | • Cải thiện tốc độ nhập liệu.<br>• Hoàn thành 5/9 mẫu in Mr Lợi.<br>• Theo dõi sát cài đặt SSL. |
| **29/12** | T3 | **Hạ tầng / DBA**<br>**Triển khai / DL**<br>**Dev Mua–Bán–Mẫu in** | • **M1 CUTOFF ĐỢT 1:** Nhận từ **Mr Vinh**: Danh mục vật tư (đã rà soát + quy cách), Danh mục đối tượng, Danh mục serial (file mua vào & file bán ra), **Bảng giá bán tiêu chuẩn (Ưu tiên)**.<br>• Hoàn tất cài đặt & kiểm thử **SSL** với Mr Hải.<br>• Thiết kế/đóng gói nốt 4 mẫu in Mr Lợi: *Phiếu nhập kho hàng bán trả lại (3 liên), Điều chuyển vị trí (2 liên), Lệnh điều chuyển kho nội bộ (Thủ kho xuất in 2 liên: mã hàng, tên hàng, SL, vị trí, mã kho xuất), Phiếu điều chuyển kho (Thủ kho nhập in 3 liên)*.<br>• Bắt đầu làm sạch & chuẩn hóa dữ liệu Danh mục vật tư (quy cách), Đối tượng. | • SSL hoạt động ổn định.<br>• Xong toàn bộ 9 mẫu in theo file Mr Lợi.<br>• Có dữ liệu sạch Danh mục & Giá bán tiêu chuẩn. |
| **30/12** | T4 | **Triển khai / DL**<br>**Dev Hệ thống / Phân quyền** | • **M2 CUTOFF ĐỢT 2:** Nhận từ **Mr Vinh**: *Bảng giá mua tiêu chuẩn, Bảng giá mua thời điểm, Bảng giá BOM loa; Bảng giá bán đặc biệt, CK toàn quốc, CK khu vực*; và mẫu in *Đơn hàng mua hàng*, *Đơn đặt hàng bán*.<br>• Cấu hình **Phân quyền WinApp & WebApp**:<br>&nbsp;&nbsp;- Vai trò kiểm soát: Báo cáo (Chỉ xem), Chứng từ (Chỉ xem), Tính năng (Cấm).<br>&nbsp;&nbsp;- Vai trò Kế toán: Bổ sung *Lệnh nhập hàng, Lệnh điều chuyển nội bộ hàng, Yêu cầu trả hàng* lên giao diện Kế toán.<br>&nbsp;&nbsp;- Vai trò Bán hàng & Mua hàng theo biên bản.<br>&nbsp;&nbsp;- Khung phân quyền Thủ kho (xem chung, tinh chỉnh tiếp khi go-live).<br>• Import Danh mục vật tư, Đối tượng, Serial (xử lý cập nhật trạng thái *đã bán* từ file bán ra), Bảng giá bán tiêu chuẩn lên hệ thống. | • Phân quyền chạy đúng trên WinApp & WebApp.<br>• Import xong Danh mục + Serial + Bảng giá bán tiêu chuẩn. |
| **31/12** | T5 | **Dev Mua–Bán–Mẫu in**<br>**Triển khai / DL** | • Thiết kế 2 mẫu in còn lại từ Mr Vinh (*Đơn hàng mua hàng*, *Đơn đặt hàng bán*).<br>• Import các Bảng giá còn lại (Mua tiêu chuẩn, Mua thời điểm, BOM loa, Bán đặc biệt, CK toàn quốc, CK khu vực).<br>• Phối hợp **Mrs Thanh + Lợi** chốt **Số dư đầu kỳ kho** (mã hàng, kho, vị trí, không serial) tại thời điểm khóa sổ cuối ngày 31/12.<br>• Xác nhận nguyên tắc *Lệnh nhập hàng*, *Yêu cầu xuất trả hàng*, *Kế toán kho (điều chuyển)* và *Thủ kho nhập (lệnh điều chuyển)* không in. | • Đủ toàn bộ 11 mẫu in.<br>• Đủ 7 bảng giá trên hệ thống.<br>• Có file Số dư đầu kỳ kho chốt 31/12. |
| **01/01** | T6 | *(Nghỉ Tết Dương lịch)* | — | — |
| **02/01** | T7 | **Triển khai / DL**<br>**Tất cả Dev** | • **Import Số dư đầu kỳ kho** (từ Mrs Thanh + Lợi) lên môi trường vận hành.<br>• Kiểm tra chéo (Smoke Test) toàn bộ luồng lõi: Tạo PO ➔ Lệnh nhập ➔ TB nhập ➔ Phiếu nhập; Đơn bán ➔ Yêu cầu giao ➔ Phiếu xuất; In các mẫu in; Kiểm tra phân quyền & tốc độ nhập liệu. | • **Sẵn sàng M3:** Hệ thống sạch, đủ danh mục, giá, số dư kho, phân quyền, mẫu in để mở chạy thử 04/01. |
| **03/01** | CN | *(Nghỉ Chủ nhật)* | — | — |

---

### Giai đoạn 2: Chạy thử / Nhập liệu bù Kho–Mua–Bán & Mở dần tính năng (04/01 – 15/01/2027)

#### Tuần 1 (04/01 – 09/01): Nhập liệu bù luồng lõi + Dev Điều chuyển kho, Luồng bán hàng & MobileApp đợt 1

| Thời gian | Nhóm phụ trách | Đầu việc cụ thể | Kết quả bàn giao |
| :--- | :--- | :--- | :--- |
| **04/01 (T2)** | **Triển khai + Hai Sáu Sáu** | • Bắt đầu **chạy thử nội bộ / nhập liệu bù** chứng từ Mua hàng, Kho, Bán hàng phát sinh đầu tháng 01/2027.<br>• Thu thập phản hồi hiệu năng & lỗi thực tế để Dev hotfix hàng ngày. | • Vận hành nhập bù thông suốt; log lỗi được xử lý trong ngày. |
| **04/01 – 06/01** | **Dev Kho–MobileApp** | • **Sửa Lệnh điều chuyển kho nội bộ & Phiếu nhập điều chuyển kho:**<br>&nbsp;&nbsp;- Chuyển *kho xuất* từ đầu phiếu xuống lưới chi tiết.<br>&nbsp;&nbsp;- Ngắt kế thừa dữ liệu điều chuyển kho sang phân hệ Kế toán (hiện kế toán chỉ theo dõi tổng các kho).<br>&nbsp;&nbsp;- Bổ sung **Báo cáo tồn theo tháng nhập hàng** & cho phép kế thừa dữ liệu tạo phiếu thông báo.<br>• Xây dựng **Phiếu điều chuyển Serial** (phục vụ giai đoạn đầu khi kho chưa kiểm kê đủ). | • Lệnh & Phiếu điều chuyển kho mới chạy ổn định trên UAT/Prod.<br>• Có Phiếu điều chuyển Serial. |
| **05/01 – 07/01** | **Dev Mua–Bán–Mẫu in** | • **Chuẩn hóa Luồng dữ liệu bán hàng:**<br>&nbsp;&nbsp;- 1 Yêu cầu giao hàng – 1 đơn hàng.<br>&nbsp;&nbsp;- 1 Phiếu xuất kho bán – 1 lệnh giao hàng.<br>&nbsp;&nbsp;- 1 Hóa đơn – 1 phiếu xuất kho bán hàng (1 phiếu xuất kho có thể có nhiều bán hàng).<br>• Ràng buộc **Yêu cầu giao hàng**: Chỉ được xuất kho ở **vị trí bán hàng**. | • Luồng bán hàng 1-1-1 & khóa vị trí bán hàng hoạt động đúng quy trình. |
| **06/01 – 09/01** | **Dev Kho–MobileApp** | • **MobileApp Đợt 1 (5 nghiệp vụ trọng yếu — Khởi tạo WinApp/WebApp, MobileApp bổ sung dữ liệu):**<br>&nbsp;&nbsp;1. Thông báo nhập hàng<br>&nbsp;&nbsp;2. Yêu cầu giao hàng<br>&nbsp;&nbsp;3. Thông báo điều chuyển kho<br>&nbsp;&nbsp;4. Điều chuyển vị trí<br>&nbsp;&nbsp;5. Kiểm kê | • Kho sử dụng được MobileApp/PDA cho các thao tác nhập, xuất, chuyển, kiểm kê chính. |

#### Tuần 2 (11/01 – 15/01): MobileApp đợt 2, Phân quyền Thủ kho & Đóng băng tính năng Kho–Mua–Bán

| Thời gian | Nhóm phụ trách | Đầu việc cụ thể | Kết quả bàn giao |
| :--- | :--- | :--- | :--- |
| **11/01 – 13/01** | **Dev Kho–MobileApp** | • **MobileApp Đợt 2 (4 nghiệp vụ còn lại):**<br>&nbsp;&nbsp;- Khởi tạo WinApp/WebApp, MobileApp bổ sung: *Phiếu nhập khác, Phiếu xuất khác, Yêu cầu xuất trả hàng*.<br>&nbsp;&nbsp;- Tạo mới trực tiếp từ MobileApp: *Thông báo trả hàng bán trả lại*. | • Hoàn thiện đủ **9/9 chứng từ MobileApp** theo biên bản. |
| **12/01 – 14/01** | **Triển khai / DL**<br>**Dev Hệ thống** | • Tinh chỉnh và chốt **Phân quyền Thủ kho** dựa trên thực tế vận hành từ 04/01.<br>• Tiếp nhận và đánh giá các yêu cầu phát sinh của Hai Sáu Sáu về quy trình kho (*Đổi trả hàng, theo dõi quỹ giảm giá, điều chỉnh hóa đơn...*).<br>• Rà soát & kiểm tra quy trình **Yêu cầu trả hàng / Xuất trả NCC** và các lỗi phát sinh trong tuần nhập bù. | • Chốt phân quyền Thủ kho.<br>• Chốt phạm vi điều chỉnh phát sinh (nếu có). |
| **15/01 (T6)** | **Cả team BRAVO + KH** | • **M4 — Đóng băng & Kiểm tra tổng thể Giai đoạn 2:** Kiểm thử toàn luồng Mua – Kho – Bán – MobileApp – Mẫu in – Phân quyền. | • Sẵn sàng chuyển trọng tâm sang Kế toán & HĐĐT từ 16/01. |

---

## 4. Kế hoạch Theo Tuần (Giai đoạn 3, 4 & 5: 16/01/2027 – 05/03/2027)

### Giai đoạn 3: Hoàn thiện Phân hệ Kế toán, HĐĐT, Báo cáo thuế & Nhận đầu kỳ Kế toán (16/01 – 31/01/2027)

| Tuần | Nhóm phụ trách | Đầu việc cụ thể | Mốc / Đầu ra |
| :--- | :--- | :--- | :--- |
| **16/01 – 23/01** | **Triển khai / DL**<br>**Hai Sáu Sáu**<br>**Dev Kế toán–HĐĐT** | • **M5 CUTOFF (20/01/2027):** Thu thập dữ liệu vận hành Kế toán theo mẫu BRAVO:<br>&nbsp;&nbsp;- **Mr Vinh:** Số dư đầu tài khoản, Công nợ hạn thanh toán phải thu, Danh sách tài sản, Danh sách các khoản trích trước.<br>&nbsp;&nbsp;- **Mrs Nhã:** Công nợ hạn thanh toán phải trả, Số dư khế ước vay.<br>&nbsp;&nbsp;- *(Ghi nhận: Công cụ dụng cụ hiện không theo dõi)*.<br>• **Dev Hóa đơn bán hàng (kế thừa phiếu xuất bán kho):**<br>&nbsp;&nbsp;- Tình huống 1 (Tách hóa đơn): 1 HĐ hàng bán (`131/511,333`) & 1 HĐ hàng tặng có giá (`N64195/C511,333`).<br>&nbsp;&nbsp;- Tình huống 2 (Giữ nguyên): giá hàng tặng `0 đồng`.<br>&nbsp;&nbsp;- Theo dõi số dư kế thừa phiếu xuất kho bán hàng; xử lý xuất hóa đơn hết giá trị phiếu bán hàng trong vòng **30 ngày**.<br>• **Dev Đề nghị điều chỉnh hóa đơn & Hóa đơn điều chỉnh:** Bổ sung loại điều chỉnh tăng/giảm; HĐ điều chỉnh kế thừa đề nghị và mặc định theo nghiệp vụ tăng/giảm. | • Đủ bộ file đầu kỳ Kế toán trước 20/01.<br>• Hoàn thiện logic Hóa đơn bán hàng & Hóa đơn điều chỉnh. |
| **25/01 – 31/01** | **Dev Kế toán–HĐĐT**<br>**Triển khai / DL**<br>**Mr Vinh** | • **Nghiệp vụ HĐĐT:** Phối hợp **Mr Vinh** kiểm tra thực tế phát hành, hủy, điều chỉnh hóa đơn.<br>• **Mẫu biểu Báo cáo đối chiếu thuế:**<br>&nbsp;&nbsp;- Đầu vào: tích hợp/lấy dữ liệu **MISA Inbot**.<br>&nbsp;&nbsp;- Đầu ra: tích hợp dữ liệu **API bảng kê hóa đơn**.<br>• **Mẫu biểu Báo cáo doanh số:** Mua vào & Bán ra.<br>• **Import & Đối khớp Số dư đầu kỳ Kế toán:** Import TK, Công nợ, Khế ước vay, Tài sản, Trích trước; đối chiếu **Tồn kho Kế toán (1 kho Đào Trí) = Tổng số lượng các kho ở phân hệ Kho**. | • **M6 (31/01):** Hoàn thiện toàn bộ tính năng Kế toán, HĐĐT, Báo cáo thuế & khớp xong đầu kỳ Kế toán 01/01. |

### Giai đoạn 4: Xử lý số liệu tháng 01/2027 & Chốt đầu kỳ 02/2027 (01/02 – 10/02/2027)

| Thời gian | Phân hệ | Công việc theo Mục 13 Biên bản 25/12 | Phụ trách |
| :--- | :--- | :--- | :--- |
| **01/02 – 03/02** | **Bán hàng & Mua hàng** | • Đổ doanh số bán hàng tháng 01/2027.<br>• Đổ doanh số mua hàng tháng 01/2027. | Triển khai / DL + Mr Vinh |
| **03/02 – 05/02** | **Kho** | • Đối chiếu toàn bộ nhập – xuất – điều chuyển tháng 01/27 & **Chốt số dư đầu tháng 02/2027**. | Triển khai / DL + Mrs Thanh, Lợi |
| **04/02 – 10/02** | **Kế toán** | • Đổ dữ liệu phát sinh tháng 01/2027:<br>&nbsp;&nbsp;- Phiếu thu / Báo có<br>&nbsp;&nbsp;- Phiếu chi / Báo nợ UNC<br>&nbsp;&nbsp;- Bù trừ<br>&nbsp;&nbsp;- Phiếu kế toán khác<br>&nbsp;&nbsp;- Hóa đơn mua hàng (phiếu nhập mua)<br>&nbsp;&nbsp;- Hóa đơn bán hàng<br>• Đối chiếu công nợ hạn thanh toán phải thu, phải trả và khế ước vay ➔ **Chốt đầu kỳ tháng 02/2027** *(lưu ý: biên bản gốc ghi nhầm "02/17")*. | Dev Kế toán + Triển khai + Mr Vinh, Mrs Nhã |

### Giai đoạn 5: Nghiệm thu chạy thử & Nghiệm thu chính thức (14/02 – 05/03/2027)

| Giai đoạn | Thời gian | Nội dung thực hiện (Theo Kế hoạch 18/11) |
| :--- | :---: | :--- |
| **Nghiệm thu chạy thử** | **14/02 – 18/02/2027** | Rà soát tồn đọng sau khi chạy đủ Kho–Mua–Bán–Kế toán và chốt số liệu 01/27; thống nhất giải pháp & ký **Biên bản nghiệm thu chạy thử**. |
| **Hỗ trợ vận hành & Khóa sổ** | **19/02 – 28/02/2027** | Hỗ trợ Hai Sáu Sáu nhập liệu hàng ngày ổn định kỳ tháng 02/2027; hoàn thiện kiểm tra tính đúng đắn hệ thống báo cáo. |
| **Nghiệm thu chính thức** | **01/03 – 05/03/2027** | Bàn giao hoàn tất, ký **Biên bản nghiệm thu chương trình**. |

---

## 5. Bảng Theo dõi Đầu mối Cung cấp Dữ liệu từ Hai Sáu Sáu (Client Action Items)

| Đầu mối (Hai Sáu Sáu) | Hạng mục cần cung cấp / Phối hợp | Deadline (Cutoff) | Phụ thuộc tiếp theo |
| :--- | :--- | :---: | :--- |
| **Mr Hải (Trường An)** | Cài đặt chứng chỉ **SSL** | **29/12/2026** | Bảo mật WebApp / MobileApp |
| **Mr Vinh** | Danh mục vật tư (kèm quy cách), Đối tượng, Serial (file mua vào & bán ra), **Bảng giá bán tiêu chuẩn (Ưu tiên)** | **29/12/2026** | Import danh mục & mở chạy thử 04/01 |
| **Mr Vinh** | Bảng giá mua (tiêu chuẩn, thời điểm, BOM loa), Bảng giá bán còn lại (đặc biệt, CK toàn quốc, CK khu vực), Mẫu in Đơn hàng mua & Đơn đặt hàng bán | **30/12/2026** | Hoàn thiện mẫu in & bảng giá trước 02/01 |
| **Mrs Thanh + Lợi** | **Số dư đầu kỳ kho** (mã hàng, kho, vị trí, không serial) + 9 file mẫu in đã cung cấp | **31/12/2026 – 02/01/2027** | Import đầu kỳ kho 02/01; Mở nhập bù 04/01 |
| **Mr Vinh** | Kiểm tra nghiệp vụ HĐĐT (phát hành, hủy, điều chỉnh) | **25/01 – 29/01/2027** | Mở vận hành HĐĐT chính thức |
| **Mr Vinh** | Số dư đầu TK, Công nợ hạn TT phải thu, Danh sách tài sản, Các khoản trích trước | **20/01/2027** | Import & khớp đầu kỳ Kế toán 31/01 |
| **Mrs Nhã** | Công nợ hạn TT phải trả, Số dư khế ước vay | **20/01/2027** | Import & khớp đầu kỳ Kế toán 31/01 |
