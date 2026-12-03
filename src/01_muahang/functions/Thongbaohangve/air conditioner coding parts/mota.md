-- Quy trình phân phối giá trị theo vòng tròn

-- ## 1. Xác định bài toán

-- - Bảng nguồn: chứa các dòng có giá trị cần phân phối (ví dụ: partitemid)
-- - Bảng đích: chứa các dòng chưa có giá trị, cần nhận giá trị từ nguồn
-- - Nhóm: các dòng được phân phối riêng biệt theo một hoặc nhiều cột (ví dụ: (itemid, parentrowid))
-- - Thứ tự: cột xác định thứ tự xử lý trong mỗi nhóm (ví dụ: builtinorder)
-- - Mục tiêu: phân phối đều giá trị từ nguồn cho đích theo thứ tự, khi hết nguồn thì quay lại đầu (vòng tròn)

-- ## 2. Thay vì dùng vòng lặp FOR lồng nhau

-- Cách sai (dùng FOR lồng nhau):

-- FOR _rec IN SELECT ... FROM Tmp_Dest WHERE value IS NULL LOOP
--     FOR _rec1 IN SELECT ... FROM Tmp_Source WHERE condition LOOP
--         UPDATE Tmp_Dest SET value = _rec1.value WHERE value IS NULL;
--     END LOOP;
-- END LOOP;

-- Lỗi: vòng trong gán cho tất cả dòng chưa có giá trị, dòng cuối cùng thắng -> tất cả nhận cùng một giá trị.

-- ## 3. Cách đúng: dùng CTE + UPDATE với modulo

-- WITH source_ranked AS (
--     SELECT các_cần_thiết
--           ,ROW_NUMBER() OVER (PARTITION BY nhóm ORDER BY thứ_tự) AS rn_src
--           ,COUNT(*) OVER (PARTITION BY nhóm) AS cnt_src
--     FROM bảng_nguồn
--     WHERE điều_kiện_có_giá_trị
-- ),
-- dest_ranked AS (
--     SELECT các_cần_thiết
--           ,ROW_NUMBER() OVER (PARTITION BY nhóm ORDER BY thứ_tự) AS rn_dest
--     FROM bảng_đích
--     WHERE điều_kiện_chưa_có_giá_trị
-- )
-- UPDATE bảng_đích t
-- SET cần_cập_nhật = s.giá_trị
-- FROM dest_ranked d
-- JOIN source_ranked src ON d.nhóm = src.nhóm
--                     AND src.rn_src = ((d.rn_dest - 1) % src.cnt_src) + 1
-- WHERE t.khóa_định_danh = d.khóa_định_danh;

-- ## 4. Công thức then chốt

-- src.rn_src = ((d.rn_dest - 1) % src.cnt_src) + 1

-- Giải thích:
-- - rn_dest: thứ tự của dòng đích trong nhóm (1, 2, 3, 4, ...)
-- - cnt_src: số lượng dòng nguồn trong nhóm
-- - (rn_dest - 1) % cnt_src: lấy phần dư, cho giá trị từ 0 đến cnt_src - 1
-- - + 1: chuyển về 1-based, khớp với rn_src (cũng 1-based)

-- Ví dụ với 3 dòng nguồn, 7 dòng đích:
-- rn_dest | (rn_dest-1) % 3 | +1 | rn_src
-- 1       | 0               | 1  | 1
-- 2       | 1               | 2  | 2
-- 3       | 2               | 3  | 3
-- 4       | 0               | 1  | 1
-- 5       | 1               | 2  | 2
-- 6       | 2               | 3  | 3
-- 7       | 0               | 1  | 1

-- ## 5. Các điểm cần lưu ý

-- - PARTITION BY phải giống nhau ở cả 2 CTE, xác định nhóm phân phối độc lập
-- - ORDER BY trong ROW_NUMBER() phải xác định thứ tự rõ ràng, tránh không xác định
-- - cnt_src phải > 0, nếu không sẽ lỗi chia cho 0
-- - UPDATE ... FROM trong PostgreSQL: bảng đích (t) không được xuất hiện trong FROM trực tiếp, phải thông qua CTE
-- - Nếu bảng đích cần cập nhật nhiều cột, thêm vào SET tương ứng
-- - Nếu có nhiều nhóm (ví dụ: thêm bizdocid), thêm vào PARTITION BY và JOIN condition

-- ## 6. Ví dụ thực tế đã làm

-- Dữ liệu:
-- - Tmp_IdList_BizDocDetailPart: 2 dòng có partitemid (2521, 2481), cùng nhóm (itemid=2441, parentrowid=A010002957DO)
-- - Tmp_IdList_Ct10: 4 dòng không có partitemid, cùng nhóm, builtinorder = 1, 2, 3, 4

-- Kết quả sau khi phân phối:
-- - builtinorder=1 -> partitemid=2521
-- - builtinorder=2 -> partitemid=2481
-- - builtinorder=3 -> partitemid=2521
-- - builtinorder=4 -> partitemid=2481