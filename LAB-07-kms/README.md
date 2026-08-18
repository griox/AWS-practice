# LAB 07 — AWS KMS: Key Management & Envelope Encryption

## Mục tiêu

Hiểu sâu về cơ chế quản lý khoá mã hoá của AWS: phân biệt **SSE-S3 vs SSE-KMS vs SSE-C**, hiểu nguyên lý **Envelope Encryption (Mã hoá phong bì)**, cách hoạt động của **Key Policy vs IAM Policy**, và thực hành kiểm soát quyền giải mã dữ liệu độc lập với quyền lưu trữ.

## Lý thuyết liên quan (Cloud Security Core Concept)

Mã hoá dữ liệu lúc nghỉ (Encryption at Rest) trên AWS có 3 cấp độ:

| Loại mã hoá | Quản lý khoá bởi | Quyền kiểm soát Key Policy? | Chi phí | Tách biệt quyền lưu trữ & giải mã? |
|---|---|---|---|---|
| **SSE-S3** | AWS (Key mặc định của S3) | ❌ Không | Miễn phí | ❌ Không (ai đọc được S3 là đọc được file) |
| **SSE-KMS** | **Bạn** (Customer Managed Key - CMK) | ✅ **Có toàn quyền** | $1/tháng/key + $0.03/10k request | ✅ **Có** (phải có cả quyền S3 + quyền KMS) |
| **SSE-C** | Khách hàng tự cung cấp key qua header | Khách hàng quản lý | Miễn phí | Khách hàng tự chịu trách nhiệm lưu key |

---

### Nguyên lý Envelope Encryption (Mã hoá phong bì)

AWS KMS không dùng khoá chính (KMS Key / CMK) để mã hoá trực tiếp file nặng (để tránh nghẽn băng thông KMS và bảo vệ KMS Key). Thay vào đó:

```
┌── Quá trình Mã hoá (Encryption) ────────────────────────────────────────────────────────┐
│ 1. S3 gửi request tới KMS: "Tạo cho tôi 1 Data Key"                                      │
│ 2. KMS dùng KMS CMK tạo ra 2 bản Data Key:                                               │
│    - Plaintext Data Key (Dùng để mã hoá file thực tế trên S3)                            │
│    - Encrypted Data Key (Được mã hoá bởi KMS CMK)                                        │
│ 3. S3 dùng Plaintext Data Key để mã hoá file dữ liệu.                                    │
│ 4. S3 LẬP TỨC XOÁ Plaintext Data Key khỏi bộ nhớ RAM.                                    │
│ 5. S3 lưu file đã mã hoá + Encrypted Data Key (metadata) vào Bucket.                     │
└──────────────────────────────────────────────────────────────────────────────────────────┘
```

```
┌── Quá trình Giải mã (Decryption) ────────────────────────────────────────────────────────┐
│ 1. Client gửi request tải file từ S3.                                                    │
│ 2. S3 gửi Encrypted Data Key sang KMS: "Hãy giải mã key này giúp tôi".                    │
│ 3. KMS kiểm tra Key Policy: Client/Role này có quyền `kms:Decrypt` không?                │
│    - Nếu KHÔNG: KMS trả về AccessDenied -> S3 từ chối tải file!                          │
│    - Nếu CÓ: KMS giải mã và trả về Plaintext Data Key cho S3.                            │
│ 4. S3 dùng Plaintext Data Key giải mã file và trả về cho Client.                         │
└──────────────────────────────────────────────────────────────────────────────────────────┘
```

---

### ⚠️ Quy tắc tối thượng: Key Policy vs IAM Policy

> **Key Policy là lớp kiểm soát quyền hạn bắt buộc số 1 của KMS:**
> - Nếu một User/Role có quyền `AdministratorAccess` hoặc `s3:*` nhưng **KHÔNG được khai báo trong Key Policy của KMS Key**, User/Role đó **KHÔNG THỂ giải mã được dữ liệu**.
> - IAM Policy chỉ có tác dụng khi Key Policy chứa statement uỷ quyền cho Root account (`"Principal": {"AWS": "arn:aws:iam::ACCOUNT_ID:root"}`).

---

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| AWS KMS | Tạo và quản lý Customer Managed Key (CMK) |
| S3 Bucket | Lưu trữ object mã hoá bằng SSE-KMS |
| IAM User / Role | Thử nghiệm phân tách quyền (Separation of Duties) |
| CloudTrail | Audit các lệnh gọi `kms:GenerateDataKey`, `kms:Decrypt` |

---

## Thực hành

### Bước 1 — Tạo Customer Managed Key (CMK) trong AWS KMS

1. Thanh tìm kiếm Console $\rightarrow$ **KMS** (Key Management Service)
2. Menu trái $\rightarrow$ **Customer managed keys** $\rightarrow$ Click **Create key**
3. **Key type**: chọn **Symmetric** (Mã hoá đối xứng AES-256)
4. **Key usage**: **Encrypt and decrypt** $\rightarrow$ Click **Next**
5. **Add labels**:
   - **Alias**: `csl-kms-s3-key`
   - **Description**: `Customer Managed Key for S3 Bucket Encryption — LAB 07`
   - Click **Next**
6. **Define key administrative permissions**:
   - Chọn `csl-admin` (user quản trị key)
   - Click **Next**
7. **Define key usage permissions**:
   - Tạm thời chỉ tick chọn `csl-admin`
   - Click **Next**
8. **Review and edit key policy**:
   - Xem cấu trúc JSON của Key Policy
   - Click **Finish**

Sao chép lại **Key ID** và **Key ARN** của key vừa tạo (dạng `arn:aws:kms:ap-southeast-1:123456789:key/xxx-xxx`).

---

### Bước 2 — Bật tính năng Tự động đảo khoá (Automatic Key Rotation)

Key Rotation tự động xoá bỏ rủi ro khi một khoá bị dùng quá lâu mà không cần bạn phải tự đi đổi key trong ứng dụng:

1. Click vào key `csl-kms-s3-key` vừa tạo
2. Chọn tab **Key rotation**
3. ✅ Tick chọn **Automatically rotate this KMS key every year**
4. Click **Save**

---

### Bước 3 — Tạo S3 Bucket sử dụng SSE-KMS với CMK

1. Thanh tìm kiếm $\rightarrow$ **S3** $\rightarrow$ Click **Create bucket**
2. **Bucket name**: `csl-s3-kms-lab-<account-id>` (điền Account ID của bạn)
3. **Region**: `ap-southeast-1`
4. **Block Public Access**: Đảm bảo bật tất cả 4 ô (**Block all public access**)
5. Phần **Default encryption**:
   - **Encryption type**: Chọn **Server-side encryption with AWS Key Management Service keys (SSE-KMS)**
   - **AWS KMS key**: Chọn **Choose from your AWS KMS keys** $\rightarrow$ Chọn `csl-kms-s3-key`
   - **Bucket Key**: Chọn **Enable** *(Giúp giảm tới 99% chi phí request KMS từ S3!)*
6. Click **Create bucket**

---

### Bước 4 — Upload file bí mật lên Bucket

1. Mở Notepad/TextEdit trên máy $\rightarrow$ Tạo file `confidential.txt` với nội dung:
   ```text
   CONFIDENTIAL: Du lieu toi mat duoc bao ve boi AWS KMS Customer Managed Key!
   ```
2. S3 $\rightarrow$ Click vào bucket `csl-s3-kms-lab-<account-id>` $\rightarrow$ Upload file `confidential.txt`
3. Click vào file `confidential.txt` $\rightarrow$ Tab **Properties** $\rightarrow$ Cuộn xuống mục **Server-side encryption settings**:
   - Thấy **Server-side encryption: AWS-KMS**
   - Thấy **KMS key ARN** chính là ARN của `csl-kms-s3-key` ✅

---

### Bước 5 — Thí nghiệm Phân tách Quyền (Separation of Duties)

Ta sẽ tạo một IAM User tên `csl-kms-intern` có toàn quyền S3 (`AmazonS3FullAccess`), nhưng **KHÔNG được thêm vào KMS Key Policy**.

**Tạo user `csl-kms-intern`:**
1. IAM $\rightarrow$ **Users** $\rightarrow$ **Create user** $\rightarrow$ Tên: `csl-kms-intern`
2. Cấp Console access hoặc tạo Access Key CLI
3. Gắn policy: `AmazonS3FullAccess`
4. Click **Create user**

**Thực nghiệm:**
5. Đăng nhập Console bằng `csl-kms-intern` (hoặc cấu hình CLI profile cho user này)
6. Vào S3 $\rightarrow$ Mở bucket `csl-s3-kms-lab-<account-id>` $\rightarrow$ User **nhìn thấy danh sách file bình thường** (vì có quyền S3)
7. Tick vào `confidential.txt` $\rightarrow$ Click **Download** hoặc **Open**

**Kết quả quan sát được:**
```
<Error>
  <Code>KMS.AccessDeniedException</Code>
  <Message>The ciphertext refers to a customer master key that does not exist, does not exist in this region, or you are not allowed to access.</Message>
</Error>
```

> 🎯 **Kết luận bảo mật quan trọng:** Dù có full quyền quản trị S3, kẻ tấn công hoặc nhân viên không có quyền KMS vẫn **HOÀN TOÀN KHÔNG THỂ ĐỌC ĐƯỢC NỘI DUNG FILE**! Đây là lý do mọi dữ liệu nhạy cảm của doanh nghiệp bắt buộc phải dùng **SSE-KMS**.

---

### Bước 6 — Cấp quyền giải mã trong Key Policy và Xác minh

1. Đăng nhập lại bằng tài khoản admin (`csl-admin`)
2. KMS $\rightarrow$ **Customer managed keys** $\rightarrow$ Click `csl-kms-s3-key`
3. Tab **Key policy** $\rightarrow$ Cuộn xuống phần **Key users** $\rightarrow$ Click **Add**
4. Tìm và tick chọn `csl-kms-intern` $\rightarrow$ Click **Add**
5. Đăng nhập lại bằng `csl-kms-intern` $\rightarrow$ Download lại file `confidential.txt`
6. Tải về và mở file thành công! ✅

---

### Bước 7 — Kiểm tra Audit Trail trên CloudTrail

1. CloudTrail $\rightarrow$ **Event history**
2. **Lookup attributes**: Chọn **Event name** $\rightarrow$ Nhập `Decrypt` hoặc `GenerateDataKey`
3. Quan sát các sự kiện ghi lại:
   - Ai đã gọi lệnh giải mã (`userIdentity`)
   - Thời gian gọi (`eventTime`)
   - Kết quả: Thất bại (`AccessDenied` ở Bước 5) vs Thành công ở Bước 6.

---

## Kiểm tra kết quả

- [ ] Customer Managed Key `csl-kms-s3-key` được tạo với Key Rotation bật
- [ ] S3 Bucket cấu hình Default Encryption là SSE-KMS với CMK `csl-kms-s3-key`
- [ ] File `confidential.txt` upload lên được mã hoá bằng KMS CMK
- [ ] User chỉ có quyền S3 bị lỗi `KMS.AccessDeniedException` khi tải file
- [ ] Sau khi thêm vào KMS Key Policy, User tải và đọc được file bình thường
- [ ] CloudTrail ghi nhận đầy đủ các sự kiện `GenerateDataKey` và `Decrypt`

## Cleanup

1. S3 $\rightarrow$ Bucket `csl-s3-kms-lab-<account-id>` $\rightarrow$ Empty bucket $\rightarrow$ Delete bucket
2. IAM $\rightarrow$ Users $\rightarrow$ Xoá user `csl-kms-intern`
3. KMS $\rightarrow$ Customer managed keys $\rightarrow$ Tick `csl-kms-s3-key` $\rightarrow$ **Key actions** $\rightarrow$ **Schedule key deletion** $\rightarrow$ Chọn thời gian chờ tối thiểu (7 days) $\rightarrow$ Confirm

> ℹ️ AWS KMS không cho phép xoá key ngay lập tức mà yêu cầu thời gian chờ 7-30 ngày để chống lỡ tay xoá mất key mã hoá dữ liệu quan trọng.

---

## ⭐ Bonus Challenge

Tạo một **KMS Grant** tạm thời cho một Lambda function để giải mã file trong vòng 1 giờ, sau đó thu hồi (Revoke Grant). So sánh sự khác nhau giữa cấp quyền qua **Key Policy** (cố định) và **KMS Grants** (tạm thời, linh hoạt theo session).

---

## Tiếp theo

→ [LAB 08 — Monitoring](../LAB-08-monitoring/README.md)
