# LAB 11 — Cloud Architecture Design: Thiết Kế & Vẽ Kiến Trúc AWS

## Mục tiêu

Hiểu và thành thạo kỹ năng **thiết kế sơ đồ kiến trúc (Cloud Architecture Diagram)** cho một hệ thống thực tế trên AWS: biết cách phân vùng Network, đặt Security Controls đúng vị trí, chọn đúng dịch vụ theo từng tầng (Tier), và tự vẽ được bản thiết kế hoàn chỉnh đáp ứng các yêu cầu bảo mật.

## Lý thuyết liên quan (Cloud Practitioner & Solutions Architect)

Trước khi bắt tay vào tạo tài nguyên trên AWS, một kỹ sư Cloud/Security luôn phải vẽ và bảo vệ bản thiết kế kiến trúc trước team. Bản vẽ kiến trúc không chỉ là hình minh hoạ, mà là **kim chỉ nam cho bảo mật, vận hành và chi phí**.

---

## Phần 1 — Nguyên Tắc Thiết Kế Kiến Trúc Chuẩn AWS (Best Practices)

### 1.1. Công cụ vẽ sơ đồ khuyên dùng
- **[Draw.io / Diagrams.net](https://app.diagrams.net)** *(Miễn phí, có sẵn thư viện AWS 2024)*
  * Cách mở bộ icon AWS: `More Shapes` ở góc dưới trái $\rightarrow$ Tick chọn `AWS 2024` $\rightarrow$ `Apply`.
- **[Lucidchart](https://www.lucidchart.com)** *(Chuyên nghiệp, có template AWS sẵn)*
- **[Excalidraw](https://excalidraw.com)** *(Phù hợp vẽ phác thảo nhanh trong sprint)*

---

### 1.2. Quy tắc 5 Lớp Đóng Khung (Layering Rules)

Khi vẽ sơ đồ AWS, luôn tuân thủ thứ tự đóng khung từ ngoài vào trong:

```
┌── 1. AWS Cloud ─────────────────────────────────────────────────────────────┐
│ ┌── 2. Region (ví dụ: ap-southeast-1 - Singapore) ────────────────────────┐ │
│ │ ┌── 3. VPC (ví dụ: 10.0.0.0/16) ──────────────────────────────────────┐ │ │
│ │ │                                                                     │ │ │
│ │ │ ┌── 4. Availability Zone A ────────┐ ┌── 4. Availability Zone B ──┐ │ │ │
│ │ │ │ ┌── Public Subnet (10.0.1.0/24)┐ │ │ ┌── Public Subnet ────────┐│ │ │ │
│ │ │ │ │  - ALB (Public-facing)       │ │ │ │  - NAT Gateway           ││ │ │ │
│ │ │ │ └──────────────────────────────┘ │ │ └──────────────────────────┘│ │ │ │
│ │ │ │ ┌── Private Subnet (10.0.2.0)──┐ │ │ ┌── Private Subnet ────────┐│ │ │ │
│ │ │ │ │  - EC2 App Server / Lambda   │ │ │ │  - EC2 App Server (Standby││ │ │
│ │ │ │ └──────────────────────────────┘ │ │ └──────────────────────────┘│ │ │ │
│ │ │ │ ┌── Database Subnet (10.0.3.0)─┐ │ │ ┌── Database Subnet ───────┐│ │ │ │
│ │ │ │ │  - RDS MySQL (Primary)       │ │ │ │  - RDS MySQL (Replica)   ││ │ │ │
│ │ │ │ └──────────────────────────────┘ │ │ └──────────────────────────┘│ │ │ │
│ │ │ └──────────────────────────────────┘ └────────────────────────────┘ │ │ │
│ │ └─────────────────────────────────────────────────────────────────────┘ │ │
│ │                                                                         │ │
│ │ ┌── 5. Regional Services (Nằm ngoài VPC) ─────────────────────────────┐ │ │
│ │ │  - S3 Bucket (Private Storage + SSE Encryption)                     │ │ │
│ │ │  - CloudWatch & CloudTrail (Logging & Auditing)                      │ │ │
│ │ │  - AWS WAF (Web Application Firewall)                               │ │ │
│ │ │  - AWS Secrets Manager / KMS                                        │ │ │
│ │ └─────────────────────────────────────────────────────────────────────┘ │ │
│ └─────────────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 1.3. Bảng Kiểm Tra An Toàn Kiến Trúc (Security Architecture Checklist)

| Vị trí | Nguyên tắc bảo mật | Giải thích |
|---|---|---|
| **Internet Gateway** | Chỉ gắn vào Public Subnet | Không cho phép Private/DB Subnet trỏ thẳng ra IGW |
| **Tầng Web/API** | Được bảo vệ bởi **AWS WAF** | Chặn SQLi, XSS, DDoS, Bad Bots trước khi packet chạm tới App |
| **Tầng Compute** | Đặt trong **Private Subnet** | EC2/Container **không có Public IP** $\rightarrow$ Quản trị qua **SSM Session Manager** |
| **Tầng Database** | Đặt trong **Database Subnet riêng** | Chỉ mở port DB cho App Security Group (SG Chaining), cấm `0.0.0.0/0` |
| **Tầng Storage** | **S3 Block Public Access: ON** | Mã hoá SSE-S3/KMS, enforce HTTPS qua Bucket Policy |
| **Quản lý Mật khẩu** | Dùng **AWS Secrets Manager** | Tuyệt đối không hardcode DB password vào code EC2 hay Lambda |
| **Audit & Detection** | Bật **CloudTrail + GuardDuty** | Giám sát mọi hành vi bất thường 24/7 |

---

## Phần 2 — Bài Toán Mẫu: Hệ Thống Upload & Xử Lý Tài Liệu Bảo Mật

### 2.1. Đề bài thực tế
> *"Doanh nghiệp E-Commerce cần xây dựng hệ thống cho phép khách hàng upload hoá đơn và file hợp đồng PDF. Hệ thống cần bảo vệ chống mã độc/SQLi, tự động kiểm tra định dạng file, lưu trữ an toàn lâu dài và thông báo cho người dùng khi hoàn tất."*

### 2.2. Phân tích bóc tách thành phần

1. **Khách hàng truy cập**:
   - Truy cập qua HTTPS Domain $\rightarrow$ Được lọc qua **AWS WAF** (chặn IP xấu, quét SQL Injection).
2. **Tiếp nhận & Cân bằng tải**:
   - Traffic đi vào **Application Load Balancer (ALB)** đặt tại **Public Subnet (Multi-AZ)**.
3. **Xử lý Upload (Compute Tier)**:
   - ALB chuyển request vào **EC2 Web Server** hoặc **API Gateway/Lambda** đặt trong **Private Subnet**.
   - Server kiểm tra kích thước và loại file hợp lệ.
4. **Lưu trữ tệp (Storage Tier)**:
   - File hợp lệ được lưu vào **Amazon S3 Bucket (Private, SSE-KMS Encrypted)**.
   - S3 kích hoạt sự kiện (*S3 Event Notification*) gửi tín hiệu sang **Lambda Function** để tự động gắn watermark/scan virus.
5. **Lưu trữ thông tin giao dịch (Database Tier)**:
   - Metadata (tên file, người tải, thời gian) được lưu vào **Amazon RDS MySQL Multi-AZ** (chỉ mở port 3306 cho EC2 App).
   - Password DB được lấy từ **AWS Secrets Manager**.
6. **Giám sát & Cảnh báo (Monitoring & Threat Detection)**:
   - **CloudTrail**: Ghi log API.
   - **GuardDuty**: Tự động phát hiện nếu có S3 Bucket bị truy cập từ IP lạ.
   - **CloudWatch Alarm**: Bắn thông báo qua **SNS (Email)** nếu có lỗi hệ thống.

---

### 2.3. Sơ đồ kiến trúc mẫu (Architecture Diagram)

```mermaid
flowchart TD
    User([fa:fa-user Khách hàng / Internet]) -->|1. HTTPS Request| WAF[AWS WAF]
    WAF -->|2. Filtered Traffic| IGW[Internet Gateway]
    IGW --> ALB[Application Load Balancer\nPublic Subnet Multi-AZ]
    
    subgraph VPC ["VPC: 10.0.0.0/16 (Region: ap-southeast-1)"]
        subgraph PublicZone ["Public Subnets (10.0.1.0/24 & 10.0.2.0/24)"]
            ALB
            NAT[NAT Gateway]
        end
        
        subgraph PrivateZone ["Private App Subnets (10.0.3.0/24 & 10.0.4.0/24)"]
            EC2[EC2 App Instances\nAuto Scaling Group\nNo Public IP]
        end
        
        subgraph DBZone ["Database Subnets (10.0.5.0/24 & 10.0.6.0/24)"]
            RDS[(RDS MySQL Multi-AZ\nPrimary & Standby)]
        end
    end
    
    ALB -->|3. Forward HTTP:8080| EC2
    EC2 -->|4. Lưu file qua IAM Role| S3[Amazon S3 Bucket\nPrivate + SSE-KMS]
    EC2 -->|5. Lưu metadata: 3306| RDS
    EC2 -.->|Outbound Internet qua NAT| NAT
    NAT --> IGW
    
    subgraph SecurityServices ["Quản trị, Giám sát & Bảo mật"]
        SM[AWS Secrets Manager] -.->|Cấp DB credentials| EC2
        S3 -->|Trigger Event| Lambda[AWS Lambda\nScan & Process File]
        CloudTrail[AWS CloudTrail] --> CloudWatch[CloudWatch Logs & Alarms]
        CloudWatch --> SNS[Amazon SNS\nEmail Alert]
        GuardDuty[Amazon GuardDuty] --> SNS
    end
```

---

## Phần 3 — Bài Tập Thực Hành: Tự Thiết Kế Kiến Trúc

### 3.1. Đề bài thực hành (Hands-on Challenge)

> **Tình huống bài toán:**
> Một công ty Fintech (Tài chính công nghệ) cần triển khai hệ thống **Cổng Thông Tin Khách Hàng (Customer Portal Web App)** với các yêu cầu sau:
> 
> 1. **Khách hàng** có thể đăng nhập bằng tài khoản và xem lịch sử giao dịch.
> 2. Khách hàng có thể nhấn nút **"Xuất sao kê giao dịch PDF"** để tải file sao kê về máy.
> 3. **Yêu cầu bảo mật ngân hàng:**
>    - Web Server và Database tuyệt đối **không được lộ Public IP** ra ngoài internet.
>    - Hệ thống phải có khả năng chịu lỗi (**High Availability**) trên ít nhất 2 Availability Zones.
>    - Phải có lớp tường lửa chặn tấn công Web (**SQL Injection, DDoS, Bad Bots**).
>    - Mọi tệp sao kê PDF lưu trên Cloud phải được **mã hoá tự động** và **tự động xoá sau 90 ngày** để tiết kiệm chi phí và tuân thủ dữ liệu.
>    - Khi có sự cố đăng nhập thất bại hàng loạt hoặc tài khoản admin bị can thiệp, hệ thống phải **tự động gửi email cảnh báo** cho đội SOC.

---

### 3.2. Nhiệm vụ của học viên

Hãy sử dụng [Draw.io](https://app.diagrams.net) (hoặc bất kỳ công cụ vẽ nào) để hoàn thành các bước sau:

1. **Bóc tách danh sách tài nguyên AWS cần sử dụng:**
   - Chọn Region, cấu hình CIDR cho VPC và các Subnets (Public, Private, Database).
   - Chọn các dịch vụ Compute, Storage, Database, Security, Monitoring phù hợp.
2. **Vẽ sơ đồ kiến trúc hoàn chỉnh:**
   - Thể hiện rõ các đường viền: *Region, VPC, AZ A, AZ B, Public Subnets, Private Subnets, DB Subnets*.
   - Đặt các icon AWS đúng vị trí từng tầng.
   - Vẽ các mũi tên luồng dữ liệu (Data Flow) có đánh số thứ tự từ $1 \rightarrow N$.
3. **Thuyết minh kiến trúc:**
   - Viết giải thích ngắn gọn: *Request từ người dùng đi qua những bước nào để tải được file sao kê PDF?*
4. **Nộp bài:**
   - Xuất file ảnh sơ đồ (`.png` hoặc `.jpg`) và dán vào tệp **[`work/LAB-11.md`](../work/LAB-11.md)**.

---

## Kiểm tra kết quả

- [ ] Sơ đồ có đầy đủ khung: Region $\rightarrow$ VPC $\rightarrow$ Ít nhất 2 Availability Zones.
- [ ] Phân chia rõ ràng 3 tầng Subnet: Public (ALB, NAT), Private (App), Database (RDS).
- [ ] Có WAF đứng trước Application Load Balancer.
- [ ] Database và Compute không có Public IP.
- [ ] S3 Bucket có cấu hình Lifecycle (90 ngày) và Encryption.
- [ ] Có đầy đủ cụm giám sát: CloudTrail, CloudWatch Alarm, SNS.

---

## ⭐ Bonus Challenge

Vẽ thêm **kịch bản Disaster Recovery (DR)** cho hệ thống trên:
- S3 Cross-Region Replication (CRR) sang một Region dự phòng (ví dụ: `ap-southeast-1` $\rightarrow$ `ap-northeast-1`).
- RDS Cross-Region Read Replica để sẵn sàng failover khi có thảm hoạ toàn bộ 1 Region.

---

## Tiếp theo

Chúc mừng bạn đã hoàn thành trọn bộ 12 bài LAB (`LAB-00` $\rightarrow$ `LAB-11`)!  
Bây giờ bạn đã sẵn sàng chuyển sang phần **Dự án thực tế hoàn chỉnh**:  
→ **[PHASE B — Capstone Project](../PHASE-B-capstone/README.md)**
