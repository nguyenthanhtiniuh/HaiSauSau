### 1\. Tóm tắt nội dung

#### Mục đích, bối cảnh và các vấn đề chính

Các đoạn ghi âm ghi lại buổi họp phân tích nghiệp vụ và thiết kế giao diện phần mềm quản lý kho (giữa bộ phận Kế toán, Quản lý kho và Kỹ thuật phát triển hệ thống) nhằm đưa quy trình điều chuyển hàng hóa nội bộ từ hình thức thủ công lên hệ thống phần mềm dùng chung (Windows Form kết hợp thiết bị quét mã vạch Mobile App PDA) 1-3.  
Trước khi áp dụng hệ thống mới, khi cần điều hàng từ các kho thuê/kho sỉ bên ngoài (như kho Amata, kho Hồ Học Lãm) về kho chính (kho Đào Trí), kế toán thường thông báo thủ công qua tin nhắn Zalo hoặc email 1, 4\. Vấn đề lớn nhất được thảo luận là:

* **Sự khác biệt đơn vị quản lý giữa Kế toán và Kho:** Kế toán lập lệnh điều chuyển và theo dõi tồn kho theo đơn vị **Bộ** (ví dụ: 50 bộ hoặc 300 bộ máy lạnh), trong khi thủ kho thực tế phải quét mã vạch/số series chi tiết theo từng **cấu phần** (cục nóng, cục lạnh) 5-8.  
* **Kiểm soát chênh lệch trong quá trình vận chuyển:** Hàng hóa di chuyển từ kho xuất sang kho nhập trong ngày nhưng có thể phát sinh rủi ro rơi rớt, giao thiếu hoặc lệch số series giữa hai đầu kho 3, 9-11.

#### Yêu cầu và hướng dẫn liên quan đến việc lập phiếu Thông báo chuyển hàng

* **Vai trò khởi phát:** Kế toán là người lập **Thông báo chuyển hàng** trên phần mềm WinForm để phát lệnh điều chuyển cho thủ kho xuất biết số lượng cần giao 1, 3, 6\.  
* **Căn cứ khống chế trên PDA:** Dữ liệu từ Thông báo chuyển hàng được đẩy xuống App PDA tại kho xuất làm hạn mức khống chế (chỉ cho phép quét xuất bằng hoặc nhỏ hơn số lượng yêu cầu, không cho quét vượt quá) 12\.  
* **Tính chất chứng từ:** Thông báo chuyển hàng chỉ là lệnh giao việc và đối chiếu, **chưa làm trừ tồn kho xuất và chưa làm tăng tồn kho nhập** 13, 14\. Chỉ sau khi hai đầu kho quét và đối chiếu khớp dữ liệu, hệ thống mới đẩy sang **Phiếu điều chuyển kho** để ghi nhận biến động tồn kho chính thức 15, 16\.

### 2\. Phân tích chi tiết các trường thông tin trên phiếu

*Lưu ý về nguồn dữ liệu: Trong bản ghi âm có một số lỗi nhận diện giọng nói tự động đối với tên riêng và thuật ngữ (ví dụ: Amata bị ghi thành Amat/avatar, Đào Trí thành đầu chí/đoàn trí, IMEI/series thành email, match thành mát/mas) và một số trường thông tin chưa được thảo luận trực tiếp trên biểu mẫu.*  
STT,Tên trường / Thông tin cần nhập,Nội dung được đề cập trong file ghi âm,Ý nghĩa hoặc mục đích sử dụng,Định dạng / Đơn vị dữ liệu cần nhập,Bắt buộc hay không bắt buộc,Nguồn lấy dữ liệu,"Ghi chú, điều kiện hoặc điểm cần kiểm tra"  
1,Số phiếu (Số thông báo),"Được yêu cầu phải có số thông báo (kèm ngày) và mã phiếu để tránh trùng lặp và làm căn cứ quét trên PDA 17, 18.","Định danh duy nhất chứng từ, làm mã tham chiếu khi kế thừa sang Phiếu điều chuyển kho 17.","Chuỗi ký tự / Mã phiếu (tự động hoặc nhập theo quy tắc hệ thống) 17, 18.",Bắt buộc 18.,"Hệ thống WinForm tự sinh hoặc người lập nhập 17, 19.",Mọi phiếu đưa ra kho quét PDA đều phải có mã phiếu 18\.  
2,Ngày lập,"Có đề cập phải có ngày đi kèm số phiếu trên form thông báo 17, 19.",Ghi nhận thời điểm phát hành lệnh điều chuyển và tránh trùng số phiếu 17.,"Ngày/tháng/năm 17, 19.",Bắt buộc (suy ra từ yêu cầu chống trùng phiếu) 17.,"Hệ thống WinForm / Kế toán nhập 17, 19.",Chưa xác định có cho phép chỉnh sửa lùi ngày hay không.  
3,Kho xuất (Kho đi),"Xác định kho xuất hàng đi (ví dụ: kho Amata, kho Hồ Học Lãm, hoặc kho Đào Trí khi chuyển bảo hành) 1, 20, 21.","Chỉ định nơi tiếp nhận lệnh và thực hiện quét xuất hàng 1, 20.","Danh mục Kho 1, 20.",Bắt buộc 20.,Chọn từ Danh mục Kho trên WinForm 20.,Cần phân quyền để tài khoản thủ kho xuất nhìn thấy thông báo của kho mình 1\.  
4,Kho nhận (Kho đến),"Xác định kho tiếp nhận hàng về (ví dụ: kho Đào Trí, hoặc Kho bảo hành trung tâm) 1, 20, 21.",Chỉ định nơi quét nhập đối chiếu thực nhận 20.,Danh mục Kho 20.,Bắt buộc 20.,Chọn từ Danh mục Kho trên WinForm 20.,Trường hợp chuyển đi Kho bảo hành trung tâm thì kế toán nhập theo số xuất của Đào Trí chứ trung tâm không tự quét 21\.  
5,Đơn vị gửi / Đơn vị nhận,"Ghi âm nhắc kho Amata là kho thuê bên ngoài do một pháp nhân khác quản lý hàng, nhưng thao tác trên cùng một hệ thống phần mềm 1, 2, 22.",Chưa xác định là trường nhập liệu riêng biệt trên phiếu.,Chưa xác định.,Chưa xác định.,Chưa xác định.,Cần xác nhận xem có tách trường Đơn vị/Pháp nhân riêng hay gộp chung trong tên Kho.  
6,Loại điều chuyển,"Có đề cập phân biệt giữa ""điều hàng"" (điều chuyển kho nội bộ) và ""bảo hành"" (điều chuyển bảo hành) 23, 24.","Phân loại luồng xử lý và màn hình áp dụng trên App PDA 23, 24.","Danh mục chọn (Điều hàng / Bảo hành) 23, 24.",Chưa xác định rõ mức độ bắt buộc trên Thông báo.,"Kế toán chọn trên WinForm 23, 24.","Riêng luồng bảo hành có thảo luận phương án kế thừa thẳng từ Phiếu nhập bảo hành mà không cần qua Thông báo chuyển hàng 25, 26."  
7,Mã hàng,"Kế toán nhập mã hàng (ví dụ: mã bộ máy lạnh, tivi, máy giặt) 6, 7, 27.","Xác định mặt hàng cần điều chuyển để đẩy xuống PDA 6, 12.","Mã vật tư / Mã hàng hóa theo danh mục 6, 28.","Bắt buộc 6, 29.","Danh mục vật tư hàng hóa trên WinForm 6, 28.","Với máy lạnh, kế toán nhập mã Bộ chứ không nhập riêng mã cục nóng/cục lạnh 6, 28."  
8,Tên hàng,"Hiển thị theo mã hàng được chọn 6, 7.","Giúp kế toán và thủ kho nhận diện đúng sản phẩm cần chuyển 7, 30.",Chuỗi văn bản 7.,Tự động hiển thị theo Mã hàng (suy luận từ thao tác nhập mã).,Tự động lấy từ Danh mục vật tư khi chọn Mã hàng.,Chưa xác định có cho sửa tay tên hàng trên thông báo hay không.  
9,Đơn vị tính,"Kế toán lập lệnh theo đơn vị Bộ (ví dụ: 50 bộ, 300 bộ máy lạnh) 6-8, 31\. Có ý kiến kỹ thuật đề xuất ẩn cột đơn vị tính trên lưới nếu không cần hiển thị 32.","Thống nhất đơn vị giao nhận giữa kế toán và kho thuê ngoài 8, 33.","Bộ / Cái (theo danh mục) 7, 33.","Còn ý kiến khác nhau (kỹ thuật đề xuất ẩn, kế toán lập theo Bộ) 31, 32.",Tự động theo Mã hàng.,Cần chốt giao diện có hiển thị cột Đơn vị tính hay ẩn.  
10,Số lượng yêu cầu,"Số lượng cần chuyển do kế toán nhập (ví dụ: 50 bộ, 10 tivi, 20 máy giặt) 6, 7.",Làm hạn mức khống chế tối đa khi thủ kho xuất quét trên PDA 12.,"Số lượng (số nguyên theo đơn vị Bộ/Cái) 7, 12.","Bắt buộc 12, 29.",Kế toán nhập tay trên WinForm 29.,Kế toán đề xuất ràng buộc kiểm tra đủ tồn kho mới cho xuất thông báo 29; kỹ thuật ghi nhận để bổ sung rule sau 17\.  
11,Chi tiết thành phần (Lưới quy đổi),"Bàn về việc tách bộ máy lạnh ra cục nóng/cục lạnh ở lưới dưới để kế thừa cho kho quét 29, 30, 34.","Phục vụ hệ thống tự động quy đổi số lượng cần quét (1 bộ \= 1 nóng \+ 1 lạnh) 34, 35.","Bảng dữ liệu chi tiết cấu phần (ẩn bên trong hệ thống) 29, 36.","Tự động xử lý ngầm (kế toán không cần nhập tay) 29, 34, 36.","Hệ thống tự bóc tách từ Mã hàng bộ 30, 35.",Cần xác nhận quy tắc quy đổi với các sản phẩm mới (như máy giặt sấy có 3 cấu phần) 35\.  
12,Số serial (Serial / IMEI),"Trong Thông báo chuyển hàng lúc mới lập được bỏ qua/không cần nhập số series 32\. Số series do thủ kho xuất quét thực tế trên PDA 12, 20, 35.","Định danh chính xác từng sản phẩm thực tế xuất đi và đối chiếu lúc nhập 9, 20, 37.","Mã vạch / Chuỗi số series thực tế quét bằng PDA 12, 20.","Không bắt buộc lúc kế toán lập thông báo 32; Bắt buộc khi thủ kho quét xuất 12, 38.","Thủ kho quét trực tiếp từ hàng hóa thực tế bằng PDA (hoặc đối chiếu với danh sách IMEI tham chiếu đối với hàng tồn cũ) 12, 39, 40.","Nếu hàng chưa đủ số series chuẩn trước 2026 thì đối soát qua danh sách series tham chiếu 39, 40."  
13,Vị trí kho (Vị trí xuất / Vị trí nhập),"Bỏ vị trí trên Thông báo chuyển hàng lúc lập 32\. Khi quét thực tế: kho Amata không cần vị trí xuất, kho Đào Trí cần vị trí nhập 41.",Theo dõi vị trí lưu trữ tại kho chính (Đào Trí) 41.,Danh mục vị trí kho 41.,Không có trên Thông báo 32.,"Thủ kho nhập chọn trên PDA/phiếu điều chuyển 41, 42.",Chỉ áp dụng quản lý vị trí tại kho Đào Trí 41\.  
14,Lô hàng,Chưa được đề cập trong file ghi âm.,Chưa xác định.,Chưa xác định.,Chưa xác định.,Chưa xác định.,"Toàn bộ quy trình trong ghi âm quản lý theo số series/IMEI, không nhắc đến số lô."  
15,Phương tiện vận chuyển (Số xe),"Trong Thoại 261204\_142823.m4a, khi hỏi điều chuyển khác kho có thông tin số xe không thì xác nhận là có đẩy thông tin số xe, tài xế, giao nhận 43, 44.","Xác định phương tiện và người chịu trách nhiệm vận chuyển giữa hai kho 43, 44.","Biển số xe (chọn từ danh mục xe) 44, 45.","Có phát sinh trong luồng điều chuyển 43, 44 (chưa rõ bắt buộc ngay lúc lập Thông báo hay ở bước điều phối).","Bộ phận điều phối (anh Huy) nhập trên WinForm 44, 45.",Cho phép sửa nhanh thông tin xe nếu có thay đổi đột xuất 45\.  
16,Người giao (Tài xế / Giao nhận),"Xác nhận có thông tin tài xế và nhân viên giao nhận trong luồng điều chuyển khác kho 43, 44.","Quy trách nhiệm khi xảy ra mất mát hàng hóa trên đường vận chuyển 43, 46, 47.","Tên tài xế, tên giao nhận 43-45.","Có phát sinh trong luồng điều chuyển 43, 44 (chưa rõ thời điểm nhập chính xác trên Thông báo).","Bộ phận điều phối (anh Huy) nhập trên WinForm 44, 45.",Cho phép sửa nhanh khi tài xế/giao nhận nghỉ đột xuất 45\.  
17,Người nhận,"Thủ kho tại kho đến (ví dụ anh Lợi tại kho Đào Trí) thực hiện quét nhập đối chiếu 20, 37, 38.","Xác nhận hàng hóa đã về đến kho nhận và khớp số lượng 20, 37.","Tài khoản người dùng (User) đăng nhập PDA/WinForm 1, 48, 49.","Bắt buộc (khi thực hiện nhận hàng) 38, 49.",Hệ thống ghi nhận theo tài khoản đăng nhập PDA 49.,Quy định tài khoản nào quét thì người đó chịu trách nhiệm về số series quét 49\.  
18,Thời gian chuyển hàng,"Nghiệp vụ xác định hàng chuyển đi và về giải quyết trong ngày 3, 50-52.",Đảm bảo đối chiếu và xử lý chênh lệch tức thời trong ngày 52.,Chưa xác định trường giờ dự kiến cụ thể trên Thông báo.,Chưa xác định.,Chưa xác định.,"Chưa đề cập có trường ""Thời gian chuyển dự kiến"" trên form Thông báo chuyển hàng hay không."  
19,Lý do chuyển,Chưa được đề cập trường Lý do chuyển cụ thể trên Thông báo chuyển hàng.,Chưa xác định.,Chưa xác định.,Chưa xác định.,Chưa xác định.,"Chỉ đề cập phân biệt mục đích điều hàng thông thường hay chuyển bảo hành 23, 24."  
20,Chứng từ liên quan,"Phiếu điều chuyển kho bắt buộc tham chiếu số Thông báo chuyển hàng 17\. Nếu là bảo hành, có thể kế thừa từ Phiếu nhập kho hàng bán trả lại 25, 53.",Liên kết dữ liệu từ lệnh điều chuyển đến chứng từ hoàn tất tồn kho 17.,"Mã chứng từ tham chiếu 17, 54.",Bắt buộc khi chuyển sang Phiếu điều chuyển kho 17.,"Kế thừa tự động trên WinForm 17, 54.","Cần thống nhất luồng bảo hành có bỏ qua Thông báo để đi thẳng từ Phiếu nhập trả lại sang Phiếu điều chuyển hay không 25, 26."  
21,Trạng thái phê duyệt / xử lý,Chưa chốt danh sách trạng thái chính thức; chỉ xác định Thông báo chưa trừ kho xuất/nhập kho đến cho đến khi đối chiếu khớp và đẩy qua Phiếu điều chuyển 13-15.,"Kiểm soát tiến độ quét xuất, quét nhập và chặn hoàn tất khi chưa khớp số series 14, 15.","Trạng thái hệ thống 14, 15.","Tự động theo tiến trình xử lý 14, 15.","Hệ thống tự cập nhật theo thao tác của các bên 14, 15, 55.","Cần bổ sung định nghĩa rõ các trạng thái (Mới tạo, Đang xuất, Chờ đối chiếu, Hoàn tất, Hủy)."

### 3\. Phân công nhân sự nhập liệu

Dựa trên nội dung trao đổi trong các file ghi âm, việc nhập liệu và xác nhận xung quanh Thông báo chuyển hàng được phân công theo các vai trò sau:  
Nhân sự / Bộ phận phụ trách,Các trường cần nhập,Thời điểm thực hiện,Dữ liệu đầu vào cần sử dụng,Trách nhiệm kiểm tra / xác nhận,Người hoặc bộ phận phê duyệt cuối cùng  
"Bộ phận Kế toán (trong ghi âm có nhắc tên chị Hồng, chị Thanh, chị Chi)","Số thông báo, Ngày lập, Kho xuất, Kho nhận, Loại điều chuyển (nếu có), Mã hàng, Số lượng yêu cầu (theo Bộ) 6, 7, 17, 23, 27, 30.","Khi phát sinh nhu cầu điều hàng từ kho ngoài về kho chính hoặc chuyển đi bảo hành 1, 6, 21.","Nhu cầu điều phối hàng hóa thực tế; Danh mục vật tư hàng hóa; Tồn kho tại kho xuất 6, 29.","Kiểm tra đúng mã hàng bộ, số lượng cần điều chuyển; theo dõi đối chiếu và xử lý khi có mất mát hàng hóa cần đền bù 7, 29, 56, 57.","Kế toán chốt duyệt chuyển dữ liệu sang Phiếu điều chuyển kho chính thức (trên WinForm) 15, 58, 59."  
Bộ phận Điều phối vận chuyển (trong ghi âm nhắc tên anh Huy),"Biển số xe, Tên tài xế, Tên nhân viên giao nhận 43-45.","Trước khi xe xuất phát / khi phân công xe đi nhận và chuyển hàng 44, 45.","Danh mục số xe, danh sách tài xế, giao nhận và các phiếu điều chuyển cần đi 44, 45.","Kiểm tra đúng xe, đúng tài xế, giao nhận; thực hiện sửa nhanh nếu nhân sự/xe thay đổi đột xuất 44, 45.","Điều phối (hoặc Quản lý điều phối / chú Minh) nắm quyền chỉnh sửa thay đổi xe, tài xế 45, 60."  
"Nhân viên / Thủ kho xuất (kho đi, ví dụ: kho Amata)","Quét Số series thực tế của từng sản phẩm/cấu phần (cục nóng, cục lạnh) trên PDA theo Thông báo chuyển hàng 12, 20, 35.","Sau khi nhận được Thông báo chuyển hàng nổi trên hệ thống/PDA và tiến hành xuất hàng lên xe 20, 50.","Thông báo chuyển hàng từ Kế toán; hàng hóa thực tế tại kho xuất (và danh sách IMEI tham chiếu nếu là hàng tồn cũ) 20, 39.","Kiểm tra đủ số lượng theo hạn mức thông báo; phối hợp kiểm tra camera và xóa/điều chỉnh số series bị thiếu nếu kho nhập báo lệch 12, 14, 55, 61.","Xác nhận hoàn thành quét xuất trên PDA/hệ thống 15, 35."  
"Nhân viên / Thủ kho nhận (kho đến, ví dụ: anh Lợi tại kho Đào Trí)","Quét lại Số series thực nhận trên PDA để đối chiếu; chọn Vị trí nhập tại kho nhận 20, 37, 41.","Khi xe chở hàng về đến kho nhận trong ngày 3, 20, 37.","Danh sách số series kho xuất đã quét; hàng hóa thực tế trên xe đến 20, 37.","Bấm nút đối chiếu (match / nạp lại) trên hệ thống để kiểm tra khớp 100% giữa thực nhận và thực xuất; báo ngay cho kho xuất nếu thiếu/sai 15, 16, 55, 62.","Thủ kho nhận xác nhận khớp dữ liệu thực tế trên PDA/hệ thống 16, 55, 63."

### 4\. Quy trình nhập và kiểm tra dữ liệu

#### Trình tự các bước từ khi phát sinh nhu cầu đến khi hoàn tất phiếu

* **Bước 1 – Lập Thông báo chuyển hàng (WinForm):** Kế toán tạo Thông báo chuyển hàng, chọn Kho xuất, Kho nhận, nhập Mã hàng và Số lượng yêu cầu theo đơn vị **Bộ** 6, 7, 19\. Lúc này tồn kho của cả hai kho đều chưa thay đổi 14\.  
* **Bước 2 – Phân xe và nhân sự vận chuyển (WinForm):** Bộ phận điều phối nhập thông tin số xe, tài xế và giao nhận phụ trách chuyến hàng trên hệ thống WinForm 43-45.  
* **Bước 3 – Quét xuất hàng tại Kho đi (App PDA):** Thủ kho xuất mở Thông báo chuyển hàng trên PDA, tiến hành quét mã vạch/số series thực tế của từng sản phẩm (với máy lạnh thì quét chi tiết từng cục nóng, từng cục lạnh) 12, 20, 35\. Dữ liệu quét được đẩy về hệ thống 37\.  
* **Bước 4 – Vận chuyển hàng hóa:** Tài xế và giao nhận chở hàng từ kho xuất về kho nhận trong ngày 3, 20, 43\.  
* **Bước 5 – Quét nhập đối chiếu tại Kho đến (App PDA):** Khi hàng tới nơi, thủ kho nhận mở danh sách số series xuất từ thông báo trên PDA và quét lại toàn bộ số series thực nhận, đồng thời chọn vị trí nhập (tại kho Đào Trí) 20, 37, 41\.  
* **Bước 6 – Đối chiếu và xử lý chênh lệch (PDA & WinForm):** Thủ kho nhận bấm nút đối chiếu/so sánh (match) 15, 62\.  
* *Nếu khớp 100%:* Hệ thống tự động quy đổi số series chi tiết về đơn vị Bộ và đẩy dữ liệu sang **Phiếu điều chuyển kho** để ghi nhận giảm tồn kho xuất và tăng tồn kho nhận 15, 35, 36\.  
* *Nếu không khớp (thiếu hoặc lệch series):* Hai thủ kho phải liên hệ kiểm tra ngay trong ngày (xem camera, đối chiếu thực tế) để xử lý trước khi chốt phiếu 14, 52, 56\.

#### Điểm bàn giao trách nhiệm giữa các nhân sự / bộ phận

* **Kế toán → Điều phối & Kho xuất:** Bàn giao lệnh điều chuyển qua Thông báo chuyển hàng trên hệ thống 1, 3\.  
* **Kho xuất → Tài xế/Giao nhận:** Bàn giao hàng hóa vật lý đã quét đủ số series lên xe; nếu kho xuất chứng minh được đã quét và chất đủ hàng lên xe mà về kho nhận bị mất, trách nhiệm thuộc về bộ phận vận chuyển/tài xế 46, 47, 64\.  
* **Tài xế/Giao nhận → Kho nhận:** Bàn giao hàng thực tế tại kho đến để thủ kho nhận quét đối chiếu 20, 37\.  
* **Hai Thủ kho → Kế toán:** Mọi chênh lệch thừa/thiếu do sót hàng tại kho sẽ do hai thủ kho tự phối hợp xử lý lại dữ liệu xuất cho khớp 56, 63\. Chỉ khi phát sinh **mất hàng** cần lập biên bản hoặc xuất bán đền bù cho nhà xe/tài xế thì mới bàn giao sang Kế toán xử lý 46, 56, 57\.

#### Các bước kiểm tra để tránh sai sót

* **Tránh sai mã hàng & sai số lượng (quét dư):** App PDA đọc hạn mức từ Thông báo chuyển hàng để khống chế cứng, chỉ cho phép kho xuất quét số lượng nhỏ hơn hoặc bằng số lượng yêu cầu 12, 65\. Đối với hàng tồn cũ chưa quản lý series, hệ thống đối soát qua danh sách IMEI tham chiếu 39, 40\.  
* **Tránh sai kho / chỉnh sửa chéo dữ liệu:** Phân quyền rõ trên giao diện để kho xuất chỉ thao tác phần dữ liệu xuất của mình, kho nhận không được sửa dữ liệu xuất (chỉ quét nhập và đối chiếu) 66\.  
* **Tránh trùng phiếu:** Khi lập Thông báo chuyển hàng phải gắn cặp **Số thông báo \+ Ngày lập** để tránh trùng lặp chứng từ 17\.  
* **Tránh thiếu xác nhận / lệch dữ liệu giữa hai kho:** Bắt buộc kho nhận quét lại toàn bộ số series và bấm nút đối chiếu (match) 15, 38, 62\. Nếu phát hiện thiếu series, hệ thống thông báo không khớp và giữ trạng thái chưa trừ/chưa nhập kho chính thức cho đến khi hai bên xử lý xong 14, 15, 55\.

### 5\. Các điểm chưa rõ và câu hỏi cần xác nhận

Trong các file ghi âm, một số nội dung vẫn đang ở mức thảo luận, chưa chốt dứt điểm hoặc chưa được đề cập. Cần xác nhận thêm các câu hỏi sau:

* **Chốt phương án xử lý chênh lệch khi kho nhận quét thiếu số series:**  
* *Điểm mâu thuẫn/chưa chốt:* Có hai hướng được bàn: (a) Chặn ngay tại bước Thông báo chuyển hàng, bắt thủ kho xuất xóa bớt số series thiếu để hai bên khớp nhau rồi mới đẩy sang Phiếu điều chuyển kho 14, 15, 55; hoặc (b) Cho phép kho nhận nhập đủ số thực tế, số thiếu đẩy vào "vị trí ảo / chờ xử lý" để chốt phiếu trước, sau đó mới làm phiếu điều chuyển ngược hoặc xuất bán đền bù 46, 67, 68\.  
* *Câu hỏi xác nhận:* Hệ thống sẽ áp dụng cố định phương án (a) hay phương án (b) cho trường hợp hàng bị quên tại kho xuất và trường hợp hàng bị mất trên đường?  
* **Ràng buộc kiểm tra tồn kho khi lập Thông báo chuyển hàng:**  
* *Điểm chưa rõ:* Kế toán muốn khi nhập mã hàng và số lượng trên Thông báo chuyển hàng thì hệ thống phải kiểm tra đủ tồn kho mới cho lưu thông báo, nhưng bên kỹ thuật tạm gác lại để chốt quy trình trước 17, 29\.  
* *Câu hỏi xác nhận:* Có áp dụng bắt buộc kiểm tra đủ tồn kho tại kho xuất ngay khi Kế toán lưu Thông báo chuyển hàng hay không?  
* **Thông tin phương tiện vận chuyển và tài xế trên Thông báo chuyển hàng:**  
* *Điểm chưa rõ:* File ghi âm xác nhận luồng điều chuyển khác kho có đẩy thông tin số xe, tài xế, giao nhận 43, 44, nhưng không nói rõ các trường này nằm ngay trên màn hình *Thông báo chuyển hàng* lúc Kế toán tạo hay nằm ở màn hình phân xe riêng của bộ phận điều phối.  
* *Câu hỏi xác nhận:* Bộ phận điều phối nhập số xe, tài xế, giao nhận trực tiếp lên Thông báo chuyển hàng hay nhập qua màn hình gán xe giống luồng Lệnh bán hàng?  
* **Luồng Thông báo chuyển hàng đối với hàng bảo hành:**  
* *Điểm chưa rõ:* Có đoạn đề xuất kế thừa trực tiếp từ *Phiếu nhập kho hàng bán trả lại (dạng bảo hành)* sang *Phiếu điều chuyển kho* đi Trung tâm bảo hành mà không cần lập *Thông báo chuyển hàng* 25, 26, nhưng ở đoạn khác lại dùng phân loại "điều chuyển bảo hành" chung trên quy trình 23, 24\.  
* *Câu hỏi xác nhận:* Khi chuyển hàng đi Trung tâm bảo hành, kế toán có lập Thông báo chuyển hàng hay đi thẳng từ Phiếu nhập trả lại sang Phiếu điều chuyển kho?  
* **Quy tắc quy đổi cấu phần hàng bộ và hiển thị giao diện:**  
* *Điểm chưa rõ:* Kế toán không muốn thấy lưới chi tiết thành phần (cục nóng/cục lạnh) và từng đề xuất bỏ/ẩn cột đơn vị tính trên form Thông báo, trong khi kỹ thuật cần dữ liệu quy đổi để đẩy xuống PDA 29, 30, 32\. Ngoài ra, có nhắc đến loại hàng sắp tới có 3 cấu phần (như máy giặt sấy) 35\.  
* *Câu hỏi xác nhận:* Cần chốt cấu trúc hiển thị cuối cùng của lưới hàng hóa trên form Thông báo chuyển hàng và bảng quy tắc quy đổi chi tiết cho các mã hàng có từ 2–3 cấu phần.  
* **Các trường thông tin hành chính chưa được đề cập:**  
* *Điểm chưa rõ:* File ghi âm chưa đề cập đến **Số lô hàng, Hạn sử dụng, Lý do chuyển, Thời gian chuyển hàng dự kiến** và **Danh sách trạng thái phê duyệt/hủy phiếu** của Thông báo chuyển hàng.  
* *Câu hỏi xác nhận:* Doanh nghiệp có cần bổ sung các trường này lên biểu mẫu Thông báo chuyển hàng hay không, và ai có quyền hủy Thông báo chuyển hàng khi đã phát lệnh?

### 6\. Kết luận và đề xuất

#### Tóm tắt trách nhiệm nhập liệu theo từng bộ phận

* **Kế toán:** Khởi tạo Thông báo chuyển hàng (số phiếu, ngày, kho đi/đến, mã hàng bộ, số lượng) trên WinForm và chốt duyệt Phiếu điều chuyển kho ở cuối quy trình 6, 7, 17, 58\.  
* **Điều phối vận chuyển:** Cập nhật thông tin số xe, tài xế, giao nhận cho chuyến hàng điều chuyển và xử lý điều chỉnh khi có thay đổi 43-45.  
* **Kho xuất:** Quét số series thực tế trên App PDA theo đúng hạn mức thông báo; chịu trách nhiệm chỉnh/xóa số series trên hệ thống nếu phát hiện sót hàng tại kho xuất 12, 20, 55, 66\.  
* **Kho nhận:** Quét đối chiếu toàn bộ số series thực nhận trên App PDA, chọn vị trí lưu kho (tại kho chính) và xác nhận khớp dữ liệu 15, 20, 37, 41\.

#### Phân biệt mức độ xác thực của thông tin

* **Thông tin được nói trực tiếp trong file ghi âm:** Kế toán lập Thông báo chuyển hàng theo đơn vị Bộ 6, 7; PDA khống chế số lượng quét theo thông báo 12; không nhập trước số series và vị trí trên thông báo 32; kho xuất và kho nhận đều phải quét số series trên PDA để đối chiếu 20, 38; thông báo chưa làm thay đổi tồn kho 14; có thông tin số xe, tài xế, giao nhận trong luồng điều chuyển khác kho 43, 44; chênh lệch giữa hai kho phải xử lý trong ngày, khi mất hàng mới có kế toán tham gia đền bù 52, 56\.  
* **Thông tin được suy luận hợp lý từ ngữ cảnh:** Việc tự động điền Tên hàng và Đơn vị tính từ Danh mục vật tư khi chọn Mã hàng; trường Ngày lập là bắt buộc để kết hợp cùng Số thông báo chống trùng phiếu 17; tài khoản đăng nhập PDA là căn cứ ghi nhận người thực hiện quét nhận 49\.  
* **Thông tin chưa xác định:** Trường Đơn vị gửi/nhận tách biệt pháp nhân, Số lô hàng, Hạn sử dụng, Thời gian chuyển hàng dự kiến, Lý do chuyển, bộ trạng thái phê duyệt/hủy chi tiết trên Thông báo chuyển hàng, và phương án chốt cuối cùng cho việc xử lý chênh lệch tức thời.

#### Đề xuất chuẩn hóa quy trình và phân quyền

1. **Chuẩn hóa trạng thái Thông báo chuyển hàng:** Đề xuất thiết lập 5 trạng thái rõ ràng trên WinForm và PDA gồm: *Mới tạo (Chờ xuất) → Đang quét xuất → Đang vận chuyển / Chờ đối chiếu → Đã khớp (Đã chuyển sang Phiếu điều chuyển kho) → Đã hủy*.  
2. **Phân quyền khóa sửa chéo:** Giữ nguyên nguyên tắc kho xuất chỉ được thao tác trên danh sách xuất (và chỉ được xóa/sửa khi kho nhận chưa xác nhận hoàn tất), kho nhận chỉ được quét nhập đối chiếu và chọn vị trí nhập; mọi điều chỉnh sau khi đã chốt phiếu hoặc mất hàng đều phải qua quyền Kế toán/Quản lý trên WinForm.  
3. **Chốt một phương án xử lý chênh lệch duy nhất:** Nên ưu tiên chốt phương án **chặn đối chiếu tại bước Thông báo chuyển hàng** (kho xuất xóa số series bị sót nếu hàng còn ở kho) cho các sai sót nội bộ kho, và chỉ dùng cơ chế **nhập vị trí ảo \+ xuất bán đền bù** khi xác định chắc chắn hàng bị mất mát trong khâu vận chuyển.

