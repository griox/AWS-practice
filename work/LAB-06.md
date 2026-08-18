# Kết quả thực hành — LAB 06: RDS

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bằng chứng lưu Credentials trong Secrets Manager
<!-- Dán ảnh chụp màn hình Console: Secrets Manager -> csl-rds/mysql-credentials -->


---

## 2. Bằng chứng DB Subnet Group & Security Group Chaining
<!-- Dán ảnh chụp màn hình Console: RDS Subnet group và DB SG chỉ nhận từ App SG -->


---

## 3. Bằng chứng tạo RDS MySQL trong Private Subnet (`Publicly Accessible: No`)
<!-- Dán ảnh chụp màn hình Console: RDS -> Databases -> Connectivity & Security -->


---

## 4. Bằng chứng kiểm tra kết nối từ Internet bị chặn (Timeout/Refused)
<!-- Dán ảnh chụp màn hình Terminal: Lệnh nc hoặc telnet đến DB Endpoint từ máy local -->


---

## 5. Bằng chứng kết nối thành công từ EC2 qua SSM
<!-- Dán ảnh chụp màn hình Terminal SSM: mysql SHOW DATABASES thành công lấy secret từ Secrets Manager -->


---

## ⭐ 6. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Bật RDS IAM Database Authentication và kết nối bằng IAM token không dùng mật khẩu tĩnh.*
<!-- Dán ảnh chụp màn hình Console/Terminal: IAM Database authentication enabled và kết nối thành công bằng token -->

