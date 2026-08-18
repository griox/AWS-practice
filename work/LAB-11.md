# Kết quả thực hành — LAB 11: Cloud Architecture Design

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bản vẽ Sơ đồ Kiến trúc Hệ thống (Architecture Diagram)
*Đề bài: Thiết kế hệ thống Cổng thông tin Khách hàng (Fintech Customer Portal) bảo mật cao theo chuẩn AWS Well-Architected.*

<!-- 
Dán ảnh sơ đồ kiến trúc bạn đã vẽ từ Draw.io / Diagrams.net / Lucidchart vào đây:
![Architecture Diagram](duong-dan-toi-anh-hoac-paste-anh-truc-tiep)
-->


---

## 2. Bảng kê khai Danh mục Tài nguyên AWS (Resource Inventory)

| Tầng (Layer) | Dịch vụ AWS sử dụng | Vị trí Subnet / Scope | Mục đích bảo mật / Vận hành |
|---|---|---|---|
| **Border / Edge** | AWS WAF | Regional | Chặn SQLi, XSS, DDoS trước khi vào VPC |
| **Ingress** | Application Load Balancer | Public Subnet (AZ A & B) | Cân bằng tải HTTPS ra internet |
| **Compute** | EC2 / Auto Scaling Group | Private Subnet (AZ A & B) | Không có Public IP, chỉ mở port từ ALB |
| **Storage** | Amazon S3 | Regional | Private, SSE-KMS, Lifecycle 90 ngày |
| **Database** | Amazon RDS MySQL Multi-AZ | Database Subnet (AZ A & B) | Private, chỉ mở port 3306 cho App SG |
| **Secrets / Key** | AWS Secrets Manager + KMS | Regional | Quản lý khoá mã hoá & credentials DB |
| **Monitoring** | CloudTrail + CloudWatch + GuardDuty | Regional | Audit log, Metric Alarm & Threat Detection |

---

## 3. Thuyết minh Luồng Dữ liệu (Data Flow Walkthrough)

*Mô tả các bước từ khi người dùng gửi request cho đến khi tải file sao kê PDF thành công:*

1. **Bước 1:** Khách hàng gửi request truy cập qua HTTPS $\rightarrow$ ...
2. **Bước 2:** Traffic đi qua AWS WAF để kiểm tra $\rightarrow$ ...
3. **Bước 3:** ALB điều hướng request vào EC2 trong Private Subnet $\rightarrow$ ...
4. **Bước 4:** EC2 đọc dữ liệu giao dịch từ RDS Database $\rightarrow$ ...
5. **Bước 5:** File sao kê PDF được tạo và lưu vào Amazon S3 Bucket $\rightarrow$ ...
6. **Bước 6:** ...

---

## ⭐ 4. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Bổ sung phương án Disaster Recovery (Multi-Region S3 Replication & RDS Cross-Region Read Replica).*
<!-- Dán ảnh sơ đồ kiến trúc có bổ sung giải pháp Disaster Recovery hoặc thuyết minh phương án DR vào đây -->

