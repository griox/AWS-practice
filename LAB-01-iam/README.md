# LAB 01 — IAM: Identity and Access Management

## Mục tiêu

Thực hành toàn bộ mô hình IAM của AWS: tạo User, Group, Policy tùy chỉnh, Role; kiểm soát quyền truy cập bằng Policy Simulator; nhận diện lỗ hổng **Privilege Escalation**; hiểu cơ chế **Cross-Account Role & chống Confused Deputy (`sts:ExternalId`)**; và nắm vững khái niệm **AWS Organizations & SCP**.

## Lý thuyết liên quan (Cloud Security Core)

IAM là cánh cổng bảo mật đầu tiên trên AWS. Để làm việc trong môi trường doanh nghiệp, bạn cần nắm 3 khái niệm nâng cao:

### 1. Phân biệt Identity-Based Policy vs Resource-Based Policy vs Trust Policy

| Loại Policy | Gắn vào đâu | Ai là người đánh giá |
|---|---|---|
| **Identity-Based Policy** | Gắn vào User, Group, Role | Định nghĩa người dùng/role này **được làm gì** |
| **Trust Policy** | Gắn vào Role (AssumeRolePolicyDocument) | Định nghĩa **ai (Principal nào) được phép đóng vai (Assume)** role này |
| **Resource-Based Policy** | Gắn vào Resource (S3, KMS, SQS...) | Định nghĩa **ai được tương tác trực tiếp** với resource này |

---

### 2. Cross-Account Role & Vấn Nạn Confused Deputy (Kẻ Thay Thế Bị Lừa)

Khi một bên thứ 3 (ví dụ: công cụ SaaS giám sát Datadog/CrowdStrike) cần truy cập vào tài khoản AWS của bạn, họ yêu cầu bạn tạo một IAM Role uỷ quyền.

```
┌── Kịch bản Tấn công Confused Deputy (Khi KHÔNG có ExternalId) ───────────────────────────┐
│ 1. Nạn nhân A tạo Role `csl-audit-role` uỷ quyền cho SaaS App (Account ID: 999999999).  │
│ 2. Attacker B cũng đăng ký tài khoản trên SaaS App đó.                                  │
│ 3. Attacker B lừa SaaS App: "Hãy phân tích tài khoản giùm tôi, ARN Role là của A!"     │
│ 4. SaaS App ngây thơ dùng quyền của mình assume role của Nạn nhân A                      │
│    -> Attacker B đọc trộm toàn bộ dữ liệu của Nạn nhân A qua giao diện SaaS!            │
└──────────────────────────────────────────────────────────────────────────────────────────┘
```

> **Giải pháp bảo vệ**: Luôn thêm điều kiện `sts:ExternalId` trong **Trust Policy**. SaaS App bắt buộc phải cung cấp một chuỗi bí mật (Secret External ID) khi gọi `AssumeRole`. Attacker không thể biết chuỗi này để mạo danh.

---

### 3. AWS Organizations & Service Control Policies (SCP)

Trong doanh nghiệp lớn với hàng trăm tài khoản AWS:
- **AWS Organizations**: Cây thư mục quản lý tập trung nhiều tài khoản AWS (Root $\rightarrow$ OU Core / OU Production / OU Sandbox).
- **Service Control Policy (SCP)**: Guardrails cấp cao nhất do Security Admin đặt tại Root/OU.
  * **Nguyên tắc**: SCP **KHÔNG cấp quyền**, mà nó đặt ra **ranh giới tối đa (Guardrail)**. Nếu SCP chặn `s3:DeleteBucket`, thì ngay cả tài khoản `root` hoặc User có `AdministratorAccess` bên trong tài khoản con cũng **KHÔNG THỂ xoá Bucket**!
  * Ví dụ SCP phổ biến: *Chặn vô hiệu hoá CloudTrail*, *Chặn tạo tài nguyên ngoài Region Singapore*, *Chặn tắt GuardDuty*.

---

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| IAM Users & Groups | Quản lý identity nhân viên |
| IAM Policies | Định nghĩa JSON permissions |
| IAM Roles & Trust Policy | Cấp quyền cho Service và Cross-Account |
| STS (Security Token Service) | Cấp temporary credentials khi AssumeRole |
| IAM Policy Simulator | Kiểm tra và chứng minh allow/deny |

## Điều kiện cần có

- Hoàn thành [LAB 00](../LAB-00-setup/README.md)
- Đang đăng nhập Console bằng `csl-admin`

---

## Thực hành

### Bước 1 — Tạo IAM Group

1. Thanh tìm kiếm $\rightarrow$ **IAM** $\rightarrow$ menu trái $\rightarrow$ **User groups** $\rightarrow$ Click **Create group**
2. **User group name**: `csl-iam-developers`
3. **Attach permissions policies**: tìm `AmazonEC2ReadOnlyAccess` $\rightarrow$ tick chọn
4. Click **Create user group**

---

### Bước 2 — Tạo IAM Users và thêm vào Group

**Tạo user Alice:**
1. Menu trái $\rightarrow$ **Users** $\rightarrow$ Click **Create user**
2. **User name**: `csl-iam-alice` $\rightarrow$ Click **Next**
3. **Set permissions** $\rightarrow$ Chọn **Add user to group** $\rightarrow$ Tick `csl-iam-developers`
4. Click **Next** $\rightarrow$ Click **Create user**

**Tạo user Bob:** Lặp lại các bước trên với tên `csl-iam-bob`.

---

### Bước 3 — Tạo Custom Policy

1. Mở file `policies/01-developer-policy-todo.json` $\rightarrow$ điền phần `# TODO`
2. IAM $\rightarrow$ **Policies** $\rightarrow$ Click **Create policy** $\rightarrow$ Tab **JSON**
3. Dán nội dung file JSON đã điền vào $\rightarrow$ Click **Next**
4. **Policy name**: `csl-iam-developer-policy`
5. Click **Create policy**

**Gắn policy vào group:**
6. **User groups** $\rightarrow$ `csl-iam-developers` $\rightarrow$ Tab **Permissions** $\rightarrow$ **Add permissions** $\rightarrow$ **Attach policies**
7. Tìm `csl-iam-developer-policy` $\rightarrow$ Tick chọn $\rightarrow$ Click **Attach policies**

---

### Bước 4 — Test quyền bằng IAM Policy Simulator

1. Mở [IAM Policy Simulator](https://policysim.aws.amazon.com)
2. Chọn **csl-iam-alice** $\rightarrow$ Service **EC2** $\rightarrow$ Action `DescribeInstances` $\rightarrow$ **Run Simulation**: **allowed** ✅
3. Đổi action sang `RunInstances` $\rightarrow$ **Run Simulation**: **implicitly denied** ❌
4. Đổi service sang **IAM** $\rightarrow$ Action `UpdateAssumeRolePolicy` $\rightarrow$ **Run Simulation**: **allowed** ⚠️ *(Lỗ hổng leo thang đặc quyền!)*

---

### Bước 5 — Tạo IAM Role cho EC2

1. IAM $\rightarrow$ **Roles** $\rightarrow$ Click **Create role**
2. **Trusted entity type**: **AWS service** $\rightarrow$ Use case: **EC2** $\rightarrow$ Click **Next**
3. Tìm và tick: `AmazonS3ReadOnlyAccess` $\rightarrow$ Click **Next**
4. **Role name**: `csl-iam-ec2-s3-read-role`
5. Click **Create role**

---

### Bước 6 — Phát hiện & Vá Lỗ Hổng Privilege Escalation

Policy hiện tại cho phép `iam:UpdateAssumeRolePolicy`. Alice có thể sửa Trust Policy của `csl-iam-ec2-s3-read-role` để tự gán quyền cho chính mình assume role này, chiếm đoạt quyền đọc S3.

**Vá lỗ hổng:**
1. IAM $\rightarrow$ **Policies** $\rightarrow$ Click `csl-iam-developer-policy` $\rightarrow$ Tab **JSON** $\rightarrow$ Click **Edit**
2. Xoá bỏ toàn bộ statement có Sid `DangerousPermission`
3. Click **Next** $\rightarrow$ Click **Save changes**
4. Quay lại **Policy Simulator** $\rightarrow$ Test lại `UpdateAssumeRolePolicy` $\rightarrow$ Kết quả: **implicitly denied** ✅

---

### Bước 7 — Tạo Cross-Account Role an toàn chống Confused Deputy (`ExternalId`)

Giả lập tạo Role cho đối tác kiểm toán/SaaS bên ngoài:

1. IAM $\rightarrow$ **Roles** $\rightarrow$ Click **Create role**
2. **Trusted entity type**: Chọn **Custom trust policy**
3. Dán đoạn Trust Policy chuẩn sau:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::111122223333:root"
      },
      "Action": "sts:AssumeRole",
      "Condition": {
        "StringEquals": {
          "sts:ExternalId": "CSL-SECRET-EXTERNAL-ID-98765"
        }
      }
    }
  ]
}
```

4. Click **Next** $\rightarrow$ Gắn policy `SecurityAudit` $\rightarrow$ Click **Next**
5. **Role name**: `csl-iam-secure-partner-role`
6. Click **Create role**

> 💡 Nhờ có `"sts:ExternalId": "CSL-SECRET-EXTERNAL-ID-98765"`, đối tác thứ 3 bắt buộc phải gửi đúng chuỗi bí mật này mới có thể assume role, ngăn chặn hoàn toàn nguy cơ Confused Deputy!

---

### Bước 8 — Đặt Password Policy cho Account

1. IAM $\rightarrow$ menu trái $\rightarrow$ **Account settings**
2. Phần **Password policy** $\rightarrow$ Click **Edit**
3. Cấu hình:
   - ✅ Minimum length: `12`
   - ✅ Yêu cầu đủ: Chữ hoa, chữ thường, số, ký tự đặc biệt
   - ✅ Password expiration: `90` days | Prevent reuse: `5`
4. Click **Save changes**

---

## Kiểm tra kết quả

- [ ] Group `csl-iam-developers` chứa Alice và Bob với quyền EC2/S3 Read
- [ ] Policy Simulator: `DescribeInstances` allowed, `RunInstances` denied
- [ ] Role `csl-iam-ec2-s3-read-role` có trust cho `ec2.amazonaws.com`
- [ ] Sau khi vá: `UpdateAssumeRolePolicy` bị **implicitly denied**
- [ ] Role `csl-iam-secure-partner-role` có Trust Policy chứa `sts:ExternalId`
- [ ] Password policy account áp dụng tối thiểu 12 ký tự

## Cleanup

1. IAM $\rightarrow$ Users $\rightarrow$ Xoá `csl-iam-alice`, `csl-iam-bob`
2. User groups $\rightarrow$ Xoá `csl-iam-developers`
3. Policies $\rightarrow$ Xoá `csl-iam-developer-policy`
4. Roles $\rightarrow$ Xoá `csl-iam-ec2-s3-read-role` và `csl-iam-secure-partner-role`

## Bonus challenge

Tạo một **Permission Boundary** giới hạn group developers chỉ được dùng S3 và EC2 — ngay cả khi ai đó gắn thêm `AdministratorAccess` vào user, boundary sẽ chặn. Xác minh bằng Policy Simulator.

## Tiếp theo

→ [LAB 02 — EC2](../LAB-02-ec2/README.md)
