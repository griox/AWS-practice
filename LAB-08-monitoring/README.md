# LAB 08 — Monitoring: CloudTrail & CloudWatch

## Mục tiêu

Xây dựng monitoring pipeline hoàn chỉnh: CloudTrail → CloudWatch Logs → Metric Filter → Alarm → SNS email. Query security events bằng CloudWatch Logs Insights để điều tra.

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học: CloudTrail ghi log API calls, CloudWatch monitor metrics. Lab này kết hợp cả hai thành pipeline phát hiện và cảnh báo tự động cho security events.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| CloudTrail | Audit log mọi API call trong account |
| CloudWatch Logs | Lưu và tìm kiếm log từ CloudTrail |
| Metric Filter | Đếm pattern trong log (ví dụ: số lần DeleteTrail) |
| CloudWatch Alarm | Cảnh báo khi metric vượt ngưỡng |
| SNS | Gửi email notification |

## Điều kiện cần có

- Hoàn thành [LAB 00](../LAB-00-setup/README.md) — CloudTrail trail đang Logging

---

## Thực hành

### Bước 1 — Cấu hình CloudTrail gửi log vào CloudWatch Logs

Mặc định CloudTrail lưu log vào S3. Lab này bổ sung thêm CloudWatch Logs để query real-time:

1. Thanh tìm kiếm → **CloudTrail** → menu trái → **Trails** → click vào `csl-trail`
2. Phần **CloudWatch Logs** → click **Edit**
3. ✅ Tick **Enabled**
4. **Log group**: gõ `/csl/cloudtrail`
5. **IAM Role**: chọn **New** → tên `csl-cloudtrail-cw-role`
6. Click **Save changes**

Đợi vài giây → xem phần CloudWatch Logs đã hiển thị Log group `/csl/cloudtrail`.

---

### Bước 2 — Tạo SNS Topic để nhận email alerts

1. Thanh tìm kiếm → **SNS** → menu trái → **Topics** → click **Create topic**
2. **Type**: **Standard**
3. **Name**: `csl-security-alerts`
4. Click **Create topic**

**Tạo email subscription:**

5. Trang topic vừa tạo → tab **Subscriptions** → click **Create subscription**
6. **Protocol**: **Email**
7. **Endpoint**: điền email của bạn
8. Click **Create subscription**
9. Mở email → nhấp link **Confirm subscription** (phải xác nhận trước khi nhận được alert)

---

### Bước 3 — Tạo Metric Filter và Alarm cho IAM changes

**Tạo Metric Filter:**

1. Thanh tìm kiếm → **CloudWatch** → menu trái → **Logs** → **Log groups**
2. Click vào `/csl/cloudtrail`
3. Tab **Metric filters** → click **Create metric filter**
4. **Filter pattern** — dán vào:
   ```
   { ($.eventName = CreateUser) || ($.eventName = DeleteUser) || ($.eventName = AttachUserPolicy) || ($.eventName = UpdateAssumeRolePolicy) }
   ```
5. Click **Next**
6. Điền:
   - **Filter name**: `csl-detect-iam-changes`
   - **Metric namespace**: `CSLSecurity`
   - **Metric name**: `IAMChangesCount`
   - **Metric value**: `1`
   - **Default value**: `0`
7. Click **Next** → click **Create metric filter**

**Tạo Alarm từ Metric Filter:**

8. Tab **Metric filters** → tick `csl-detect-iam-changes` → click **Create alarm**
9. Phần **Conditions**:
   - **Threshold type**: Static
   - **Whenever IAMChangesCount is...**: **Greater/Equal**
   - **than...**: `1`
10. Click **Next**
11. Phần **Notification**:
    - **Alarm state trigger**: **In alarm**
    - **Send notification to**: chọn `csl-security-alerts` (SNS topic)
12. Click **Next**
13. **Alarm name**: `csl-alarm-iam-changes`
14. Click **Next** → click **Create alarm**

---

### Bước 4 — Trigger Alarm để test

Tạo IAM action nhỏ để kích hoạt alarm:

1. IAM → **Users** → **Create user** → tên `csl-monitor-test-user` → skip permissions → **Create user**
2. Ngay lập tức: IAM → **Users** → click `csl-monitor-test-user` → **Delete** → xác nhận

**Đợi ~5 phút** rồi kiểm tra:

3. CloudWatch → **Alarms** → **All alarms** → xem `csl-alarm-iam-changes`
4. State chuyển từ `OK` → `In alarm` ✅
5. Kiểm tra email — nhận được SNS notification

---

### Bước 5 — Query logs bằng CloudWatch Logs Insights

1. CloudWatch → menu trái → **Logs** → **Logs Insights**
2. **Select log groups**: chọn `/csl/cloudtrail`
3. **Time range**: 24 hours
4. Mở file `queries/cloudwatch-insights.txt` → điền phần `# TODO` → dán query vào editor
5. Click **Run query**

Kết quả hiển thị security events từ 24 giờ qua.

**Xem solution nếu cần:** `solution/cloudwatch-insights.txt`

---

### Bước 6 — Tạo Metric Filter cho xoá Trail (critical)

Đây là detection quan trọng nhất — kẻ tấn công thường xoá CloudTrail trước để xoá bằng chứng:

1. CloudWatch → **Log groups** → `/csl/cloudtrail` → tab **Metric filters** → **Create metric filter**
2. **Filter pattern**:
   ```
   { $.eventName = "DeleteTrail" }
   ```
3. **Next**:
   - **Filter name**: `csl-detect-delete-trail`
   - **Metric namespace**: `CSLSecurity`
   - **Metric name**: `DeleteTrailCount`
   - **Metric value**: `1`
   - **Default value**: `0`
4. **Create metric filter**

5. Tạo Alarm tương tự Bước 3 → **Alarm name**: `csl-alarm-delete-trail` → threshold = `1` → SNS alert

---

### Bước 7 — (Optional) Query bằng Athena

Nếu muốn query lịch sử dài hạn bằng SQL:

1. Mở file `queries/athena-cloudtrail.sql` → điền phần `# TODO`
2. Thanh tìm kiếm → **Athena** → **Query editor**
3. Cần setup Glue Crawler trước (xem Bonus challenge)

---

## Kiểm tra kết quả

- [ ] CloudTrail trail gửi log vào CloudWatch Log Group `/csl/cloudtrail`
- [ ] SNS subscription confirmed (email đã xác nhận)
- [ ] 2 Metric Filters tồn tại: `IAMChangesCount` và `DeleteTrailCount`
- [ ] Alarm `csl-alarm-iam-changes` chuyển sang **In alarm** sau khi tạo/xoá user test
- [ ] Email SNS nhận được notification
- [ ] CloudWatch Insights query trả về events từ 24h qua

## Cleanup

1. CloudWatch → **Alarms** → xoá `csl-alarm-iam-changes` và `csl-alarm-delete-trail`
2. CloudWatch → **Log groups** → `/csl/cloudtrail` → tab **Metric filters** → xoá cả 2 filters
3. SNS → **Topics** → xoá `csl-security-alerts`
4. CloudWatch → **Log groups** → xoá `/csl/cloudtrail`
5. IAM → **Roles** → xoá `csl-cloudtrail-cw-role`

> CloudTrail trail giữ lại — cần cho LAB 10

## Bonus challenge

Cài đặt **AWS Glue Crawler** để index CloudTrail logs trong S3 thành Glue table, sau đó dùng **Athena** query SQL để phân tích. So sánh tốc độ và khả năng query giữa CloudWatch Insights và Athena. Khi nào dùng cái nào?

## Tiếp theo

→ [LAB 09 — Security Controls](../LAB-09-security-controls/README.md)
