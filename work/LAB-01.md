# Kết quả thực hành — LAB 01: IAM

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bằng chứng tạo User Group & Users (Alice, Bob)
<!-- Dán ảnh chụp màn hình Console: IAM -> User groups -> csl-iam-developers có Alice và Bob -->


---

## 2. Bằng chứng Policy Simulator — Test quyền hợp lệ và bị từ chối
<!-- Dán ảnh chụp màn hình Policy Simulator: DescribeInstances (Allowed) và RunInstances (Denied) -->


---

## 3. Bằng chứng tạo IAM Role cho EC2 (`csl-iam-ec2-s3-read-role`)
<!-- Dán ảnh chụp màn hình Console: IAM -> Roles -> Trust Relationship với ec2.amazonaws.com -->


---

## 4. Bằng chứng phát hiện & khắc phục lỗ hổng Privilege Escalation
<!-- Dán ảnh chụp màn hình Policy Simulator: UpdateAssumeRolePolicy bị Deny sau khi sửa policy -->


---

## 5. Bằng chứng cấu hình Account Password Policy
<!-- Dán ảnh chụp màn hình Console: IAM -> Account settings -> Password policy -->


---

## ⭐ 6. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Tạo Permission Boundary giới hạn chỉ được dùng S3 & EC2, xác minh chặn AdministratorAccess.*
<!-- Dán ảnh chụp màn hình Policy Simulator: User có AdministratorAccess nhưng bị Permission Boundary chặn các service khác -->

