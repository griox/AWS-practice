# Kết quả thực hành — LAB 03: VPC

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bằng chứng tạo VPC (`csl-vpc-lab` - 10.0.0.0/16)
<!-- Dán ảnh chụp màn hình Console: VPC -> Your VPCs -->


---

## 2. Bằng chứng tạo Public & Private Subnets
<!-- Dán ảnh chụp màn hình Console: VPC -> Subnets -->


---

## 3. Bằng chứng cấu hình Route Tables (IGW cho Public, NAT cho Private)
<!-- Dán ảnh chụp màn hình Console: VPC -> Route tables -> Tab Routes của cả 2 RT -->


---

## 4. Bằng chứng so sánh 2 EC2 Instances (Public có Public IP vs Private không có)
<!-- Dán ảnh chụp màn hình Console: Danh sách 2 EC2 instances -->


---

## 5. Bằng chứng Security Group Chaining (App SG chỉ nhận từ Web SG)
<!-- Dán ảnh chụp màn hình Console: Inbound rules của csl-vpc-private-sg có source là SG ID của Web SG -->


---

## ⭐ 6. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Cấu hình Custom Network ACL cho Private Subnet chặn port 80 và viết đầy đủ Inbound/Outbound ephemeral ports.*
<!-- Dán ảnh chụp màn hình Console: Network ACL Inbound/Outbound rules và kết quả test curl bị block -->

