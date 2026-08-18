# LAB 04 — S3: Simple Storage Service

## Mục tiêu

Tạo S3 bucket, upload/download object, cấu hình versioning, lifecycle policy, Block Public Access, bucket policy, và server-side encryption. Phát hiện exposure bằng IAM Access Analyzer.

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học: S3 là object storage với 11 nines durability. Lab này thực hành các tính năng bảo mật — S3 là nguồn data breach phổ biến nhất nếu cấu hình sai.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| S3 Bucket | Lưu trữ object |
| Block Public Access (BPA) | Guardrail chống public bucket |
| S3 Versioning | Giữ nhiều phiên bản của object |
| S3 Lifecycle | Tự động chuyển storage tier / xoá object cũ |
| Bucket Policy | Kiểm soát ai được truy cập bucket |
| SSE-S3 | Mã hoá object khi lưu trữ |
| IAM Access Analyzer | Phát hiện bucket public / cross-account |

## Điều kiện cần có

- Hoàn thành [LAB 00](../LAB-00-setup/README.md)

---

## Thực hành

### Bước 1 — Tạo S3 Bucket với Block Public Access bật sẵn

1. Thanh tìm kiếm → **S3** → click **Create bucket**
2. Điền:
   - **Bucket name**: `csl-s3-lab-<account-id>` (thay bằng Account ID thực — phải unique toàn cầu)
   - **AWS Region**: `ap-southeast-1`
3. Phần **Block Public Access settings**:
   - ✅ Đảm bảo tất cả 4 ô đều được tick (mặc định đã tick)
4. Phần **Bucket Versioning**: chọn **Disable** (sẽ bật ở bước sau)
5. Click **Create bucket**

---

### Bước 2 — Upload và download objects

1. Click vào bucket vừa tạo → tab **Objects** → click **Upload**
2. Click **Add files** → tạo một file text bất kỳ trên máy và chọn (hoặc kéo thả):
   - Tạo file: mở Notepad/TextEdit → gõ "Hello from S3 Lab — file 1" → lưu thành `csl-file1.txt`
3. Click **Upload**

Tạo thêm file trong subfolder:

4. Click **Create folder** → tên `configs` → click **Create folder**
5. Click vào folder `configs` → **Upload** → upload file `csl-config.txt` (nội dung bất kỳ)

**Download object:**

6. Tick vào `csl-file1.txt` → **Actions** → **Download**
7. Kiểm tra file được download về máy

---

### Bước 3 — Bật Versioning

Versioning giữ lại tất cả phiên bản của object khi bị overwrite hoặc xoá:

1. Tab **Properties** → phần **Bucket Versioning** → click **Edit**
2. Chọn **Enable** → click **Save changes**

**Tạo version mới:**

3. Tab **Objects** → tick `csl-file1.txt` → click **Delete** → xác nhận xoá

Sau khi versioning bật, object bị xoá sẽ thêm **delete marker**, không mất thật:

4. Click **Show versions** (toggle ở trên danh sách objects)
5. Thấy `csl-file1.txt` vẫn còn với một entry "Delete marker" và phiên bản gốc
6. Tick vào **Delete marker** → **Delete** → xác nhận → object được khôi phục

---

### Bước 4 — Tạo Lifecycle Rule

Lifecycle tự động chuyển storage class để tiết kiệm chi phí:

1. Tab **Management** → phần **Lifecycle rules** → click **Create lifecycle rule**
2. Điền:
   - **Lifecycle rule name**: `csl-s3-archive-docs`
   - **Choose a rule scope**: chọn **Limit the scope of this rule using one or more filters**
   - **Prefix**: `configs/`
3. Phần **Lifecycle rule actions**:
   - ✅ Tick **Transition current versions of objects between storage classes**
4. **Transition** → click **Add transition**:
   - **Transition to**: `Standard-IA`
   - **Days after object creation**: `30`
5. Click **Add transition** lần nữa:
   - **Transition to**: `Glacier Flexible Retrieval`
   - **Days after object creation**: `90`
6. Click **Create rule**

---

### Bước 5 — Bật Default Encryption

Tất cả object upload lên bucket sẽ được mã hoá tự động:

1. Tab **Properties** → phần **Default encryption** → click **Edit**
2. **Encryption type**: chọn **Server-side encryption with Amazon S3 managed keys (SSE-S3)**
3. ✅ Tick **Enable** → click **Save changes**

**Xác minh encryption:**

4. Upload một file mới lên bucket → click vào file đó
5. Phần **Server-side encryption**: hiển thị `SSE-S3` ✅

---

### Bước 6 — Viết Bucket Policy đúng chuẩn

Bucket policy kiểm soát ai được làm gì với bucket/object:

**Tạo IAM Role cho app (role sẽ được phép truy cập bucket):**

1. IAM → **Roles** → **Create role**
2. **Trusted entity**: AWS service → **EC2** → **Next**
3. Click **Next** (không cần gắn policy vội)
4. **Role name**: `csl-s3-app-role` → **Create role**
5. Ghi lại **Role ARN** của role này (dạng `arn:aws:iam::123456789:role/csl-s3-app-role`)

**Áp dụng Bucket Policy:**

6. Mở file `policies/bucket-policy-todo.json` → điền phần `# TODO`
   - Thay `APP_ROLE_ARN_TODO` bằng ARN của `csl-s3-app-role`
   - Thay `BUCKET_NAME_TODO` bằng tên bucket thực

7. S3 → click vào bucket → tab **Permissions**
8. Phần **Bucket policy** → click **Edit**
9. Dán nội dung JSON đã điền → click **Save changes**

**Xác minh policy hoạt động:**

10. Cùng trang Permissions → phần **Block Public Access** → xem tất cả đang **On**
11. Không ai có thể truy cập bucket này public, chỉ có `csl-s3-app-role`

---

### Bước 7 — Phát hiện exposure bằng IAM Access Analyzer

1. Thanh tìm kiếm → **IAM** → menu trái → **Access analyzer**
2. Click **Create analyzer**
3. Điền:
   - **Name**: `csl-s3-analyzer`
   - **Zone of trust**: `Current account`
4. Click **Create analyzer**
5. Sau khi tạo, xem tab **Findings**

Nếu bucket được cấu hình đúng (BPA bật, không có public policy): **Findings sẽ trống** ✅

**Thử tạo exposure để xem Analyzer hoạt động:**

6. S3 → bucket → tab **Permissions** → **Block Public Access** → click **Edit**
7. Bỏ tick `Block public policy` → **Save changes** → xác nhận
8. Đợi 2-3 phút → quay lại Access Analyzer → **Findings** → thấy finding về bucket
9. **Vá lại**: Edit BPA → bật lại tất cả tick → Save

---

## Kiểm tra kết quả

- [ ] Bucket tạo với Block Public Access tất cả `On`
- [ ] Versioning bật — thấy ít nhất 1 version và 1 delete marker của `csl-file1.txt`
- [ ] Lifecycle rule tồn tại với transition STANDARD_IA sau 30 ngày
- [ ] Object mới upload có encryption `SSE-S3`
- [ ] Bucket policy chỉ allow `csl-s3-app-role` và deny non-TLS
- [ ] Access Analyzer không có active findings (sau khi restore BPA)

## Cleanup

1. S3 → bucket → tab **Objects**
2. Click **Empty** → xác nhận xoá tất cả objects (kể cả versions)
3. Quay lại danh sách buckets → tick bucket → **Delete** → nhập tên bucket xác nhận
4. IAM → **Roles** → xoá `csl-s3-app-role`
5. IAM → **Access analyzer** → tick `csl-s3-analyzer` → **Delete** → xác nhận

## Bonus challenge

Bật **S3 Access Logging** — ghi mọi request vào bucket vào một bucket log riêng `csl-s3-access-log-<account-id>`. Upload/download vài object rồi đọc access log để thấy requestor IP, action, HTTP status. Đây là data plane audit log khác với CloudTrail (control plane).

## Tiếp theo

→ [LAB 05 — Lambda](../LAB-05-lambda/README.md)
