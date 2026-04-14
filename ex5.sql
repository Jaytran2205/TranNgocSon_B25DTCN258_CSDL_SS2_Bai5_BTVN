/*
BÀI 5: KỊCH BẢN CHỐNG SẬP APP THỦ CÔNG - (ZERO-DOWNTIME MIGRATION)
(Vì File Hình bạn gửi "Ảnh 5" lặp lại toàn phần "Ảnh 4". Nên EX5 này mình bổ trợ viết Kịch bản thiết kế SQL cho Phương Án an toàn nhất của bài 4 dành cho các CSDL cũ không hỗ trợ tham số khóa ALGORITHM/LOCK xịn kia nhé!)

Để thay dữ liệu 2 Triệu thành viên mà tuyệt đối không một giây đồng hồ người dùng bị Loading quá lâu thì tuân theo kịch bản này:
*/

-- BƯỚC 1 (Khởi Tạo Bóng): Thêm 1 cột ảo cực nhanh, Lệnh này không copy dữ liệu và chỉ nháy 1 giây.
ALTER TABLE USERS ADD COLUMN new_Phone_varchar VARCHAR(15);

-- BƯỚC 2 (Sync Dữ Liệu Ngầm Background): Đội ngũ lập trình cho 1 dòng Cron-job chạy Update nhấm nháp 5000 / dòng 1 phát mỗi phút để che giấu tiến trình mà CPU không bị nghẹn.
/* DML Lặp Lại bằng vòng lặp ở App Backend Script:
   UPDATE USERS 
   SET new_Phone_varchar = CONCAT('0', Phone) -- Chuyển int qua varchar bù luôn số 0 
   WHERE new_Phone_varchar IS NULL 
   LIMIT 5000;
*/

-- BƯỚC 3 (Hoán Đổi Định Mệnh): Sau khi App đã chạy 100% cột bóng. Chúng ta phế trút vị trị cột cũ để cột mới soán ngôi thật nhanh (Xóa / Kế nhiệm Rename).
ALTER TABLE USERS DROP COLUMN Phone; 
ALTER TABLE USERS RENAME COLUMN new_Phone_varchar TO Phone;

-- Hoàn tất! Quá trình dọn dẹp số 0 đã lấp đầy mà Website của Khách Của Bạn không bị Block treo Server.
