# PHASE B — Secure Cloud Capstone Project

## Mục tiêu

Sau khi hoàn thành chuỗi bài lab nền tảng (`LAB-00` $\rightarrow$ `LAB-11`), bạn sẽ tự tay xây dựng một **Hệ thống Upload và Xử lý Tệp Tin Bảo mật (Secure Document Ingestion & Processing Architecture)** hoàn chỉnh trên AWS theo chuẩn **Zero Trust** và **AWS Well-Architected Framework**.

---

## Kiến trúc Hệ thống Capstone (Target Architecture)

```
[Khách hàng / Web Client]
        │
        │ 1. HTTPS Upload Request
        ▼
   [AWS WAF] (Chặn SQLi, XSS, Bad Bots, Rate Limiting)
        │
        ▼
[Application Load Balancer] (Public Subnet Multi-AZ: ap-southeast-1a & 1b)
        │
        │ 2. Forward Traffic (Port 8080)
        ▼
[EC2 Ingestion Server / Auto Scaling] (Private Subnet - No Public IP)
        │
        │ 3. Lưu trữ tệp an toàn (qua IAM Role)
        ▼
[Amazon S3 Private Bucket] (Mã hoá SSE-KMS với CMK, Block Public Access: ON)
        │
        │ 4. S3 Event Notification
        ▼
[AWS Lambda Function] (Xử lý, scan metadata, gắn watermark tài liệu)
        │
        │ 5. Lưu thông tin giao dịch & Audit
        ├──→ [Amazon RDS Database] (Database Subnet - Secrets Manager auth)
        └──→ [Amazon CloudWatch Logs & SNS] (Gửi thông báo hoàn tất)
```

---

## Các Yêu cầu Kỹ thuật Cốt lõi (Security & Engineering Requirements)

### 1. Network & Compute Security
- VPC tuỳ chỉnh (`csl-capstone-vpc` - `10.100.0.0/16`) chia 3 tầng: *Public, Private App, Database*.
- Máy chủ Compute (EC2) **tuyệt đối không có Public IP**, kết nối quản trị chỉ qua **SSM Session Manager**.
- Thiết lập **3-Tier Security Group Chaining**: *Internet $\rightarrow$ ALB SG $\rightarrow$ App SG $\rightarrow$ DB SG*.

### 2. Storage & Key Management
- S3 Bucket đặt tên `csl-capstone-storage-<account-id>` bật toàn bộ **Block Public Access**.
- Mã hoá dữ liệu bắt buộc dùng **AWS KMS Customer Managed Key (CMK)** với Key Rotation bật hàng năm.
- Bucket Policy có điều kiện enforce HTTPS (`"aws:SecureTransport": "false" $\rightarrow$ Deny`).

### 3. Identity & Access Management (Least Privilege)
- Mọi service (EC2, Lambda, CloudTrail) sử dụng **Dedicated IAM Role** độc lập.
- Không hardcode bất kỳ Access Key, Secret Key hoặc Database Password nào trong mã nguồn. Mật khẩu DB được quản lý tự động bởi **AWS Secrets Manager**.

### 4. Telemetry & Incident Response Readiness
- Bật **CloudTrail** ghi log toàn bộ API calls trong VPC.
- Bật **Amazon GuardDuty** quét phát hiện mã độc và hành vi bất thường.
- Cấu hình **CloudWatch Alarm + SNS Topic** để tự động gửi email khi phát hiện lỗi hoặc hành vi truy cập trái phép.

---

## Cấu trúc Thư mục Capstone

```
PHASE-B-capstone/
├── README.md                  ← Bản hướng dẫn tổng thể (File này)
├── infrastructure/            ← Thiết kế hạ tầng mạng, VPC, Security Groups
│   └── README.md
├── application/               ← Mã nguồn xử lý ứng dụng (Lambda/EC2 script)
│   └── README.md
├── security/                  ← Bảng Threat Model, Control Matrix, IAM Policies
│   └── threat-model.md
└── documentation/             ← Runbook vận hành, quy trình kiểm thử và Teardown
    └── runbook.md
```

---

## Tiêu chí Đánh giá Hoàn thành (Completion Checklist)

- [ ] Sơ đồ kiến trúc đã được hoàn thiện tại [LAB-11](../LAB-11-architecture-design/README.md).
- [ ] Hạ tầng mạng VPC Multi-AZ, Subnets và Security Groups được tạo thành công với prefix `csl-capstone-*`.
- [ ] S3 Bucket được bảo vệ bởi SSE-KMS và Block Public Access.
- [ ] Lambda Function xử lý event upload và ghi log ra CloudWatch thành công.
- [ ] Secrets Manager lưu trữ credentials và EC2/Lambda đọc secret thành công không hardcode password.
- [ ] Kiểm thử luồng upload file thành công từ client đến S3 và database.
- [ ] Teardown toàn bộ tài nguyên theo hướng dẫn trong [runbook.md](documentation/runbook.md) để tránh phát sinh chi phí.

---

## Tiếp theo

Sau khi hoàn thành Capstone Project, bạn sẽ chuyển sang đóng gói báo cáo và hoàn thiện hồ sơ Portfolio cá nhân:  
→ **[PHASE C — Portfolio Integration](../PHASE-C-portfolio/README.md)**
