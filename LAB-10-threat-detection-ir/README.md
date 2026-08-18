# LAB 10 — Threat Detection & Incident Response (IR)

## Mục tiêu

Không chỉ dừng lại ở việc đọc cảnh báo, lab này huấn luyện quy trình **Ứng cứu Sự cố Bảo mật (Incident Response - IR)** thực chiến trên AWS: phát hiện nguy cơ bằng **GuardDuty**, tổng hợp qua **Security Hub**, kích hoạt cảnh báo qua **EventBridge**, và thực hiện 4 hành động cô lập/khắc phục khẩn cấp: **Isolate EC2**, **Chụp EBS Forensics Snapshot**, **Revoke Active IAM Sessions**, và **Vô hiệu hoá Access Key rò rỉ**.

## Lý thuyết liên quan (NIST Incident Response Lifecycle trên Cloud)

Quy trình phản ứng sự cố tiêu chuẩn gồm 4 giai đoạn:

$$\text{1. Preparation} \longrightarrow \text{2. Detection \& Analysis} \longrightarrow \text{3. Containment, Eradication \& Recovery} \longrightarrow \text{4. Post-Incident Activity}$$

```
┌── Quy trình Phản ứng Sự cố Thực tế (Containment Workflow) ──────────────────────────────┐
│ [Cảnh báo GuardDuty]                                                                    │
│         │                                                                               │
│         ▼                                                                               │
│ 1. Cô lập máy chủ (EC2 Isolation) ──→ Thay Security Group sang Isolation SG (Deny All) │
│         │                                                                               │
│         ▼                                                                               │
│ 2. Đóng băng chứng cứ (Forensics) ──→ Chụp Snapshot ổ đĩa EBS để điều tra offline      │
│         │                                                                               │
│         ▼                                                                               │
│ 3. Cắt đứt phiên truy cập (Revoke) ─→ Thu hồi IAM Session & Deactivate Access Key      │
│         │                                                                               │
│         ▼                                                                               │
│ 4. Rà soát vết tích (Blast Radius) ─→ Query CloudTrail phân tích phạm vi thiệt hại     │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| Amazon GuardDuty | Phát hiện mã độc, C2 beaconing, credential misuse |
| AWS Security Hub | Dashboard tổng hợp findings & đánh giá compliance |
| Amazon EventBridge | Tự động hoá điều hướng sự cố tới đội phản ứng |
| EC2 & EBS | Thực hành cô lập mạng và chụp snapshot chứng cứ số |
| IAM & CloudTrail | Thu hồi token, vô hiệu hoá key, truy vết lịch sử tấn công |

## Điều kiện cần có

- Hoàn thành các lab trước (đặc biệt LAB 07, LAB 08)
- Đang đăng nhập Console bằng `csl-admin`

---

## Thực hành

### Phần A — Cấu hình Phát hiện Tự động (Detection Pipeline)

#### Bước 1 — Bật Amazon GuardDuty

1. Thanh tìm kiếm Console $\rightarrow$ **GuardDuty** $\rightarrow$ Click **Get started** $\rightarrow$ **Enable GuardDuty**
2. Menu trái $\rightarrow$ **Settings** $\rightarrow$ Kiểm tra các nguồn dữ liệu đang **Enabled**: *CloudTrail, VPC Flow Logs, DNS Logs, S3 Logs*.

#### Bước 2 — Tạo Sample Findings

1. GuardDuty $\rightarrow$ **Settings** $\rightarrow$ Cuộn xuống mục **Sample findings** $\rightarrow$ Click **Generate sample findings**
2. Menu trái $\rightarrow$ **Findings** $\rightarrow$ Thấy danh sách các phát hiện mẫu (ví dụ: `Backdoor:EC2/C&CActivity.B`, `UnauthorizedAccess:IAMUser/MaliciousIPCaller`).

#### Bước 3 — Tích hợp Security Hub

1. Thanh tìm kiếm $\rightarrow$ **Security Hub** $\rightarrow$ Click **Enable Security Hub**
2. Menu trái $\rightarrow$ **Findings** $\rightarrow$ Lọc theo Product `GuardDuty` để thấy toàn bộ cảnh báo được tập trung tại một nơi duy nhất.

---

### Phần B — Thực Hành Ứng Cứu Sự Cố Khẩn Cấp (Incident Containment)

> 🚨 **Tình huống Giả định:**
> Đội SOC nhận được cảnh báo:
> 1. Máy chủ `csl-web-instance` đang gửi traffic tới máy chủ điều khiển mã độc (C2 Server).
> 2. Access Key của IAM User `csl-developer-temp` bị rò rỉ trên GitHub và đang bị kẻ xấu khai thác.
> 
> **Nhiệm vụ:** Tiến hành cô lập và dập tắt nguy cơ ngay lập tức!

---

#### Bước 4 — Hành động 1: Cô lập máy chủ EC2 (EC2 Isolation)

Thay vì tắt nguồn máy chủ (làm mất sạch dữ liệu trong bộ nhớ RAM và swap), ta cách ly kết nối mạng bằng một Security Group đặc biệt:

1. EC2 $\rightarrow$ **Security Groups** $\rightarrow$ Click **Create security group**
2. Điền:
   - **Name**: `csl-ir-isolation-sg`
   - **Description**: `Incident Response Isolation SG — Deny all traffic`
   - **VPC**: chọn VPC của bạn
3. **Inbound rules**: Xoá hết (không có bất kỳ rule nào)
4. **Outbound rules**: Xoá rule mặc định `All traffic 0.0.0.0/0` (để trống hoàn toàn)
5. Click **Create security group**

**Áp dụng cô lập cho máy chủ bị nhiễm:**
6. EC2 $\rightarrow$ **Instances** $\rightarrow$ Chọn instance bị nghi ngờ
7. **Actions** $\rightarrow$ **Security** $\rightarrow$ **Change security groups**
8. Bỏ chọn các SG cũ $\rightarrow$ Chỉ tick chọn duy nhất `csl-ir-isolation-sg` $\rightarrow$ **Save**

> 🎯 **Kết quả:** Máy chủ lập tức bị cắt đứt hoàn toàn kết nối với internet và các máy chủ khác trong mạng nội bộ, chặn đứng mã độc lây lan hoặc truyền dữ liệu ra ngoài!

---

#### Bước 5 — Hành động 2: Đóng băng chứng cứ số (EBS Forensics Snapshot)

Để bảo toàn hiện trường phục vụ phân tích nguyên nhân gốc rễ (Root Cause Analysis):

1. EC2 $\rightarrow$ **Instances** $\rightarrow$ Chọn instance bị cô lập $\rightarrow$ Tab **Storage**
2. Click vào **Volume ID** của ổ cứng gốc (Root Volume)
3. **Actions** $\rightarrow$ **Create snapshot**
4. **Description**: `Forensics Snapshot — Case IR-2026-001`
5. **Tags**: Key `Investigation`, Value `csl-compromised-ec2`
6. Click **Create snapshot**

> 💡 Snapshot này có thể được chuyển sang tài khoản Security riêng biệt (Forensics Account) để gắn vào máy chủ điều tra mã độc mà không làm thay đổi ổ cứng gốc của nạn nhân.

---

#### Bước 6 — Hành động 3: Vô hiệu hoá Access Key bị lộ

1. IAM $\rightarrow$ **Users** $\rightarrow$ Chọn user bị lộ key (ví dụ: `csl-developer-temp`)
2. Tab **Security credentials** $\rightarrow$ Phần **Access keys**
3. Tìm key bị lộ $\rightarrow$ Click **Actions** $\rightarrow$ Chọn **Deactivate**
4. Xác nhận Deactivate $\rightarrow$ Key chuyển sang trạng thái **Inactive** (lập tức không thể dùng để gọi API).

---

#### Bước 7 — Hành động 4: Thu hồi toàn bộ phiên đăng nhập đang hoạt động (Revoke Active Sessions)

> ⚠️ **Lưu ý hiểm hoạ:** Dù bạn đã đổi mật khẩu hoặc deactivate Access Key, các **Temporary Credentials (STS token)** mà kẻ tấn công đã tạo trước đó vẫn có thể còn hiệu lực tới 12-36 giờ!

Để huỷ bỏ ngay lập tức mọi phiên STS đang tồn tại:

1. IAM $\rightarrow$ **Users** $\rightarrow$ Chọn user bị tấn công
2. Tab **Permissions** $\rightarrow$ Click **Add permissions** $\rightarrow$ **Create inline policy**
3. Chọn tab **JSON** $\rightarrow$ Dán policy huỷ token trước thời điểm hiện tại:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "Action": "*",
      "Resource": "*",
      "Condition": {
        "DateLessThan": {
          "aws:TokenIssueTime": "2026-08-18T23:59:59Z"
        }
      }
    }
  ]
}
```
*(Thay giá trị `aws:TokenIssueTime` bằng timestamp UTC hiện tại của bạn)*

4. Đặt tên policy: `csl-revoke-old-sessions` $\rightarrow$ Click **Create policy**

> 🎯 **Kết quả:** Mọi token được phát hành trước thời điểm này sẽ bị Explicit Deny ngay lập tức khi gửi request lên AWS API!

---

#### Bước 8 — Hành động 5: Điều tra phạm vi ảnh hưởng (Blast Radius) qua CloudTrail

Dùng CloudWatch Logs Insights để tìm tất cả các lệnh API mà identity bị lộ đã thực hiện trong 24 giờ qua:

```
fields @timestamp, eventName, sourceIPAddress, errorCode, errorMessage
| filter userIdentity.userName = "csl-developer-temp"
| sort @timestamp desc
| limit 100
```

Phân tích xem kẻ tấn công đã kịp:
- Tạo thêm User/Access Key phụ nào không? (`CreateUser`, `CreateAccessKey`)
- Tải những object nào từ S3? (`GetObject`)
- Thay đổi Security Group nào không? (`AuthorizeSecurityGroupIngress`)

---

## Kiểm tra kết quả

- [ ] GuardDuty và Security Hub đã được bật và ghi nhận findings
- [ ] Isolation Security Group `csl-ir-isolation-sg` không chứa bất kỳ Inbound/Outbound rule nào
- [ ] Đã tạo thành công EBS Snapshot bảo toàn chứng cứ số của instance
- [ ] Access Key bị lộ đã chuyển trạng thái sang **Inactive**
- [ ] Inline Policy chứa điều kiện `aws:TokenIssueTime` được áp dụng để revoke active sessions
- [ ] Đã thực hiện truy vết lịch sử API của đối tượng qua CloudTrail

## Cleanup

1. EC2 $\rightarrow$ Xoá EBS Snapshot vừa tạo
2. EC2 $\rightarrow$ Xoá Security Group `csl-ir-isolation-sg`
3. IAM $\rightarrow$ Xoá inline policy `csl-revoke-old-sessions`
4. GuardDuty $\rightarrow$ Settings $\rightarrow$ Suspend/Disable nếu không dùng tiếp

---

## ⭐ Bonus Challenge

Xây dựng **kịch bản tự động cô lập (Automated Isolation)**: Khi GuardDuty phát hiện finding `Backdoor:EC2/C&CActivity.B` $\rightarrow$ EventBridge kích hoạt **AWS Lambda** $\rightarrow$ Lambda tự động gọi API `ec2:ModifyInstanceAttribute` để gán `csl-ir-isolation-sg` vào EC2 mà không cần con người thao tác thủ công!

---

## Tiếp theo

→ [LAB 11 — Architecture Design](../LAB-11-architecture-design/README.md)
