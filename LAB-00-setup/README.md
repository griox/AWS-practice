# LAB 00 — AWS Account Setup

## Mục tiêu

Thiết lập môi trường làm việc an toàn trước khi thực hành bất kỳ lab nào: tạo admin identity, cấu hình AWS CLI, bật Budget alert và đảm bảo CloudTrail đang ghi log.

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học về Shared Responsibility Model — AWS bảo vệ infrastructure, **bạn** chịu trách nhiệm bảo vệ account, dữ liệu và cấu hình. Lab này thiết lập ba lớp bảo vệ nền tảng trước khi chạm vào bất kỳ service nào khác.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| IAM | Tạo admin user, tránh dùng root hàng ngày |
| AWS Budgets | Cảnh báo chi phí — không bị bill bất ngờ |
| CloudTrail | Audit log mọi API call trong account |
| AWS CLI v2 | Giao tiếp với AWS từ terminal (dùng từ LAB 02 trở đi) |

## Điều kiện cần có

- AWS account đã tạo (Free Tier)
- Máy tính có trình duyệt web
- AWS CLI v2 đã cài: [Hướng dẫn cài đặt](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)

---

## Thực hành

### Bước 1 — Bật MFA cho root account

Root account là chìa khoá tối thượng của account. Phải khoá nó bằng MFA trước mọi thứ khác.

1. Đăng nhập vào [AWS Console](https://console.aws.amazon.com) bằng root email và password
2. Click vào **tên account** ở góc trên phải → chọn **Security credentials**
3. Cuộn xuống phần **Multi-factor authentication (MFA)** → click **Assign MFA device**
4. Nhập tên thiết bị (ví dụ: `root-mfa`) → chọn **Authenticator app** → click **Next**
5. Mở app Authenticator (Google Authenticator / Authy) → quét QR code
6. Nhập 2 mã OTP liên tiếp (MFA code 1 và MFA code 2) → click **Add MFA**

> ⚠️ Sau bước này, **không tạo Access Key cho root** và không dùng root cho công việc thường ngày.

---

### Bước 2 — Tạo IAM admin user

Thay vì dùng root, tạo một user riêng cho công việc hàng ngày:

1. Mở thanh tìm kiếm phía trên → gõ **IAM** → click **IAM**
2. Menu trái → **Users** → click **Create user**
3. Điền vào form:
   - **User name**: `csl-admin`
   - ✅ Tick **Provide user access to the AWS Management Console**
   - Chọn **I want to create an IAM user**
   - **Console password**: chọn **Custom password** → đặt password mạnh
4. Click **Next**
5. Trang **Set permissions** → chọn **Attach policies directly**
6. Tìm và tick **AdministratorAccess** → click **Next** → click **Create user**
7. Trang xác nhận → click **Download .csv** để lưu thông tin đăng nhập

> ℹ️ AdministratorAccess chỉ phù hợp cho account lab cá nhân — không dùng trong môi trường production.

**Bật MFA cho `csl-admin`:**

1. IAM → **Users** → click **csl-admin**
2. Tab **Security credentials** → phần **Multi-factor authentication (MFA)** → click **Assign MFA device**
3. Làm tương tự như bước 1 với root

**Đăng xuất root và đăng nhập bằng `csl-admin`** cho tất cả lab tiếp theo.

---

### Bước 3 — Tạo Access Key cho CLI

Để dùng AWS CLI từ terminal, `csl-admin` cần Access Key:

1. IAM → **Users** → click **csl-admin**
2. Tab **Security credentials** → phần **Access keys** → click **Create access key**
3. Chọn **Command Line Interface (CLI)** → tick xác nhận → click **Next**
4. **Description tag**: `csl-lab-cli` → click **Create access key**
5. Trang xác nhận: **Download .csv** — lưu ngay, **không thể xem lại Secret Access Key**

**Cấu hình AWS CLI trong terminal:**

```bash
aws configure --profile csl-lab
# AWS Access Key ID:     <AccessKeyId từ .csv>
# AWS Secret Access Key: <SecretAccessKey từ .csv>
# Default region name:   ap-southeast-1
# Default output format: json
```

**Xác minh CLI hoạt động:**

```bash
aws sts get-caller-identity --profile csl-lab
```

Kết quả phải hiển thị Account ID lab của bạn và `"Arn"` chứa `user/csl-admin`.

---

### Bước 4 — Tạo Budget alert

Đặt cảnh báo khi chi phí vượt $10/tháng:

1. Click vào **tên account** góc trên phải → **Billing and Cost Management**
2. Menu trái → **Budgets** → click **Create budget**
3. Chọn **Use a template (simplified)** → chọn **Monthly cost budget** → click **Next**
4. Điền:
   - **Budget name**: `csl-lab-budget`
   - **Budgeted amount ($)**: `10`
   - **Email recipients**: địa chỉ email của bạn
5. Click **Create budget**

Kiểm tra email — bạn sẽ nhận confirmation từ AWS Budgets.

---

### Bước 5 — Kiểm tra CloudTrail

CloudTrail phải bật trước khi làm bất kỳ lab nào — để có evidence cho mọi action.

1. Thanh tìm kiếm → gõ **CloudTrail** → click **CloudTrail**
2. Menu trái → **Trails** → xem danh sách trail hiện có

**Nếu đã có trail**: xác minh cột **Logging** đang là **On** ✅

**Nếu chưa có trail — tạo mới:**

1. Click **Create trail**
2. Điền:
   - **Trail name**: `csl-trail`
   - **Storage location**: chọn **Create new S3 bucket**
   - **S3 bucket**: `csl-cloudtrail-<account-id>` (điền account ID thực của bạn)
3. Phần **CloudWatch Logs**: bật **Enabled**
   - **Log group**: `/csl/cloudtrail`
   - **IAM Role**: chọn **New** → tên `csl-cloudtrail-role`
4. Phần **Events**: giữ nguyên **Management events** với **Read** và **Write**
5. Click **Create trail**
6. Xác minh cột **Logging** → **On**

---

## Kiểm tra kết quả

- [ ] MFA đã bật cho root account
- [ ] User `csl-admin` tồn tại, có `AdministratorAccess`, có MFA
- [ ] Đang đăng nhập Console bằng `csl-admin` (không phải root)
- [ ] `aws sts get-caller-identity --profile csl-lab` trả về Account ID lab và user `csl-admin`
- [ ] Budget `csl-lab-budget` tồn tại, email confirmation đã nhận
- [ ] CloudTrail trail đang **Logging: On**

## Lưu ý quan trọng

> **Naming convention**: Mọi resource trong khoá học phải có prefix `csl-<lab>-`  
> Ví dụ: `csl-iam-alice`, `csl-ec2-webserver`, `csl-s3-lab-123456789`

> **Cleanup**: Cuối mỗi lab, xoá resource theo hướng dẫn. Kiểm tra **Cost Explorer** định kỳ.

## Tiếp theo

→ [LAB 01 — IAM](../LAB-01-iam/README.md)
