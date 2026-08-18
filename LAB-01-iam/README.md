# LAB 01 — IAM: Identity and Access Management

## Mục tiêu

Thực hành toàn bộ mô hình IAM của AWS: tạo User, Group, Policy tùy chỉnh, Role; kiểm soát quyền truy cập bằng Policy Simulator; và nhận diện một lỗ hổng **privilege escalation** thường gặp.

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học: IAM là dịch vụ Global, miễn phí, kiểm soát ai được làm gì với service nào. Lab này đưa lý thuyết đó vào thực tế.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| IAM Users | Identity cho người dùng |
| IAM Groups | Nhóm user để gán policy chung |
| IAM Policies | JSON document định nghĩa Allow/Deny |
| IAM Roles | Identity cho services và users tạm thời |
| IAM Policy Simulator | Test allow/deny không cần thực thi thật |

## Điều kiện cần có

- Hoàn thành [LAB 00](../LAB-00-setup/README.md)
- Đang đăng nhập Console bằng `csl-admin`

---

## Thực hành

### Bước 1 — Tạo IAM Group

Group cho phép gán policy một lần, áp dụng cho nhiều user:

1. Thanh tìm kiếm → **IAM** → menu trái → **User groups** → click **Create group**
2. Điền:
   - **User group name**: `csl-iam-developers`
3. Phần **Attach permissions policies**: tìm `AmazonEC2ReadOnlyAccess` → tick
4. Click **Create user group**

---

### Bước 2 — Tạo IAM Users và thêm vào Group

**Tạo user Alice:**

1. Menu trái → **Users** → click **Create user**
2. **User name**: `csl-iam-alice` → click **Next**
3. Trang **Set permissions** → chọn **Add user to group** → tick `csl-iam-developers`
4. Click **Next** → click **Create user**

**Tạo user Bob** — lặp lại các bước trên với tên `csl-iam-bob`.

**Xác minh:**

1. Menu trái → **User groups** → click `csl-iam-developers`
2. Tab **Users** → thấy cả Alice và Bob trong group

---

### Bước 3 — Tạo Custom Policy

Policy của group hiện tại chỉ có EC2 ReadOnly. Bạn sẽ tạo một policy tùy chỉnh có thêm quyền S3 — nhưng cũng chứa một **lỗ hổng ẩn** để phát hiện ở bước sau.

1. Mở file `policies/01-developer-policy-todo.json` → điền phần `# TODO`
2. IAM → menu trái → **Policies** → click **Create policy**
3. Chọn tab **JSON** → dán nội dung file JSON đã điền vào
4. Click **Next**
5. **Policy name**: `csl-iam-developer-policy`
6. **Description**: `Developer read access — LAB 01`
7. Click **Create policy**

**Gắn policy vào group:**

1. Menu trái → **User groups** → click `csl-iam-developers`
2. Tab **Permissions** → click **Add permissions** → **Attach policies**
3. Tìm `csl-iam-developer-policy` → tick → click **Attach policies**

---

### Bước 4 — Test quyền bằng IAM Policy Simulator

Policy Simulator cho phép kiểm tra allow/deny mà không cần thực thi thật:

1. Mở [IAM Policy Simulator](https://policysim.aws.amazon.com)
2. **Users, Groups, and Roles** → chọn **csl-iam-alice**
3. Phần **Policy Simulator** → **Select service**: chọn `EC2`
4. **Select All Actions** → bỏ tick hết → tick chỉ `DescribeInstances`
5. Click **Run Simulation** → kết quả phải là **allowed** ✅
6. Thay đổi action → chọn `RunInstances` → **Run Simulation** → phải là **implicitly denied** ❌

**Test quyền nguy hiểm:**

7. Chọn service **IAM** → action `UpdateAssumeRolePolicy` → **Run Simulation**
8. Kết quả là **allowed** ⚠️ — đây là vấn đề sẽ xử lý ở Bước 6

---

### Bước 5 — Tạo IAM Role cho EC2

Role cho phép EC2 instance gọi AWS API mà không cần Access Key cứng:

1. Menu trái → **Roles** → click **Create role**
2. **Trusted entity type**: chọn **AWS service**
3. **Use case**: chọn **EC2** → click **Next**
4. Tìm `AmazonS3ReadOnlyAccess` → tick → click **Next**
5. **Role name**: `csl-iam-ec2-s3-read-role`
6. **Description**: `Allows EC2 to read S3 — LAB 01`
7. Click **Create role**

**Xem role vừa tạo:**

1. Menu trái → **Roles** → click `csl-iam-ec2-s3-read-role`
2. Tab **Trust relationships** → xem `ec2.amazonaws.com` trong **Trusted entities**
3. Tab **Permissions** → xem `AmazonS3ReadOnlyAccess`

---

### Bước 6 — Phát hiện và vá lỗ hổng Privilege Escalation

Policy `csl-iam-developer-policy` có Sid `DangerousPermission` cho phép `iam:UpdateAssumeRolePolicy`. Đây là **privilege escalation vector**: Alice có thể sửa trust policy của `csl-iam-ec2-s3-read-role` để tự assume role đó, leo thang lên quyền S3 mà policy gốc không cho phép.

**Vá lỗ hổng:**

1. IAM → **Policies** → tìm `csl-iam-developer-policy` → click vào
2. Tab **JSON** → click **Edit**
3. Xóa toàn bộ phần **Sid "DangerousPermission"** (xem solution trong `solution/01-developer-policy.json` để đối chiếu)
4. Click **Next** → click **Save changes**

**Verify sau khi vá:**

1. Quay lại [IAM Policy Simulator](https://policysim.aws.amazon.com)
2. Chọn **csl-iam-alice** → service **IAM** → action `UpdateAssumeRolePolicy`
3. **Run Simulation** → kết quả phải là **implicitly denied** ✅

---

### Bước 7 — Đặt Password Policy cho Account

1. Menu trái → **Account settings**
2. Phần **Password policy** → click **Edit**
3. Cấu hình:
   - ✅ **Enforce minimum password length**: `12`
   - ✅ **Require at least one uppercase letter**
   - ✅ **Require at least one lowercase letter**
   - ✅ **Require at least one number**
   - ✅ **Require at least one non-alphanumeric character**
   - ✅ **Enable password expiration**: `90` days
   - ✅ **Prevent password reuse**: `5`
4. Click **Save changes**

---

## Kiểm tra kết quả

- [ ] Group `csl-iam-developers` có 2 members: Alice và Bob
- [ ] Policy Simulator: Alice được `ec2:DescribeInstances`, bị từ chối `ec2:RunInstances`
- [ ] Role `csl-iam-ec2-s3-read-role` có Trusted entity là `ec2.amazonaws.com`
- [ ] Sau khi vá: Policy Simulator `iam:UpdateAssumeRolePolicy` → **implicitly denied**
- [ ] Password policy: minimum 12 ký tự, expire 90 ngày

## Cleanup

1. IAM → **Users** → tick `csl-iam-alice` → **Delete** → xác nhận
2. Lặp lại xoá `csl-iam-bob`
3. **User groups** → `csl-iam-developers` → **Delete** → xác nhận
4. **Policies** → `csl-iam-developer-policy` → **Actions** → **Delete** → xác nhận
5. **Roles** → `csl-iam-ec2-s3-read-role` → **Delete** → xác nhận

## Bonus challenge

Tạo thêm một **Permission Boundary** giới hạn group developers chỉ được dùng S3 và EC2 — ngay cả khi ai đó gắn thêm `AdministratorAccess` vào user, boundary sẽ chặn. Xác minh bằng Policy Simulator.

## Tiếp theo

→ [LAB 02 — EC2](../LAB-02-ec2/README.md)
