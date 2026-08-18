# LAB 09 — Threat Detection: GuardDuty & Security Hub

## Mục tiêu

Bật GuardDuty detector, tạo sample findings an toàn để thực hành triage, tích hợp với Security Hub để có dashboard tổng hợp, và tạo automated alert qua EventBridge + SNS.

## Lý thuyết liên quan

GuardDuty là managed threat detection — phân tích CloudTrail, VPC Flow Logs, DNS logs để phát hiện pattern bất thường. Security Hub tổng hợp findings từ nhiều tool vào một dashboard.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| GuardDuty | Threat detection tự động |
| Security Hub | Dashboard tổng hợp security findings |
| EventBridge | Route findings đến Lambda/SNS |
| SNS | Gửi email alert |

## Điều kiện cần có

- Hoàn thành tất cả lab trước (đặc biệt LAB 07 — CloudTrail đang logging)
- SNS topic và email confirmed từ LAB 07

> ⚠️ **Chi phí**: GuardDuty Free Tier 30 ngày. Sau đó tính phí theo volume. Disable sau lab.

---

## Thực hành

### Bước 1 — Bật GuardDuty

1. Thanh tìm kiếm → **GuardDuty** → click **Get started**
2. Trang Overview → click **Enable GuardDuty**
3. Đợi vài giây → **Detector ID** xuất hiện → copy và lưu lại

**Xem data sources đang được monitor:**

4. Menu trái → **Settings** → phần **Data sources**
5. Thấy các nguồn đang **Enabled**: CloudTrail, VPC Flow Logs, DNS Logs, S3 Logs

---

### Bước 2 — Tạo Sample Findings

AWS cho phép tạo findings giả lập an toàn — không tạo traffic malicious thật:

1. GuardDuty → menu trái → **Settings**
2. Cuộn xuống phần **Sample findings** → click **Generate sample findings**
3. Đợi 1-2 phút → menu trái → **Findings**
4. Thấy danh sách ~50 sample findings với nhiều loại khác nhau

---

### Bước 3 — Phân tích và Triage Findings

**Lọc theo severity:**

1. Findings → click **Add filter criteria** → chọn **Severity** → chọn **High**
2. Xem danh sách findings severity 7.0+

**Đọc chi tiết một finding:**

3. Click vào finding severity High bất kỳ
4. Panel bên phải hiển thị chi tiết — đọc và xác định:
   - **Finding type** (ví dụ: `UnauthorizedAccess:IAMUser/MaliciousIPCaller`)
   - **Severity**: High/Medium/Low
   - **Resource**: loại resource bị ảnh hưởng (IAM User, EC2, S3...)
   - **Description**: mô tả hành vi bất thường phát hiện được
   - **Recommendation**: hành động khuyến nghị

**Điền Triage Matrix:**

| Severity | Finding Type | Resource bị ảnh hưởng | Priority | Hành động khuyến nghị |
|---|---|---|---|---|
| High (7+) | | IAMUser | P1 — Xử lý ngay | |
| Medium (4-7) | | S3 | P2 — Xử lý trong ngày | |
| Low (1-4) | | EC2 | P3 — Log và monitor | |

---

### Bước 4 — Bật Security Hub

Security Hub tổng hợp findings từ GuardDuty và các tool khác:

1. Thanh tìm kiếm → **Security Hub** → click **Go to Security Hub**
2. Click **Enable Security Hub**
3. Trang **Security standards**: giữ nguyên tick `AWS Foundational Security Best Practices` → **Enable Security Hub**
4. Đợi 1-2 phút → Dashboard hiển thị Security score

**Xem GuardDuty findings trong Security Hub:**

5. Menu trái → **Findings**
6. **Add filter** → **Product name** → nhập `GuardDuty` → Enter
7. Thấy findings từ GuardDuty xuất hiện trong Security Hub (ASFF format)

---

### Bước 5 — Tạo Automated Alert cho High Severity Findings

**Tạo EventBridge Rule:**

1. Thanh tìm kiếm → **EventBridge** → menu trái → **Rules** → click **Create rule**
2. **Name**: `csl-guardduty-high-alert`
3. **Event bus**: default
4. Click **Next**

**Event pattern:**

5. **Event source**: chọn **AWS services**
6. **AWS service**: `GuardDuty`
7. **Event type**: `GuardDuty Finding`
8. Chọn **Custom pattern (JSON editor)** → dán:

```json
{
  "source": ["aws.guardduty"],
  "detail-type": ["GuardDuty Finding"],
  "detail": {
    "severity": [{"numeric": [">=", 7]}]
  }
}
```

9. Click **Next**

**Target — SNS:**

10. **Target type**: **AWS service**
11. **Select a target**: `SNS topic`
12. **Topic**: chọn `csl-security-alerts` (từ LAB 07, hoặc tạo SNS topic mới)
13. Click **Next** → **Next** → **Create rule**

---

### Bước 6 — Archive Findings đã Triage

Sau khi triage xong, archive findings để dọn sạch dashboard:

1. GuardDuty → **Findings**
2. Tick tất cả sample findings (hoặc tick theo từng nhóm)
3. **Actions** → **Archive**
4. Xác nhận → findings biến khỏi Current view

**Xem archived findings:**

5. Click toggle **Current** → chọn **Archived** → thấy findings đã archive
6. Findings có thể unarchive nếu cần reopen

---

### Bước 7 — Xem Security Hub Compliance Score

1. Security Hub → menu trái → **Summary**
2. Xem **Security score** cho AWS Foundational Security Best Practices
3. Phần **Failed controls** → xem các control đang thất bại

**Đọc một failed control:**

4. Click vào bất kỳ failed control → xem **Description** và **Remediation**
5. Đây là danh sách việc cần làm để đạt compliance trong account

---

## Kiểm tra kết quả

- [ ] GuardDuty detector `Enabled` với tất cả data sources
- [ ] Sample findings xuất hiện: ít nhất 5 finding types khác nhau
- [ ] Triage matrix điền đủ các cột severity, resource, priority
- [ ] Security Hub bật và nhận findings từ GuardDuty
- [ ] EventBridge rule `csl-guardduty-high-alert` tồn tại với pattern HIGH severity
- [ ] Tất cả sample findings đã được archive

## Cleanup

1. GuardDuty → **Findings** → switch sang **Archived** → archive hết còn lại
2. GuardDuty → **Settings** → cuộn xuống cuối → **Suspend GuardDuty** (hoặc **Disable GuardDuty**)
   - Suspend: tạm dừng detect nhưng giữ lại settings
   - Disable: xoá hoàn toàn (không thể undo findings cũ)
3. EventBridge → **Rules** → xoá `csl-guardduty-high-alert`
4. Security Hub → **Settings** → **Disable Security Hub** (nếu không dùng tiếp)
5. SNS → xoá topic `csl-security-alerts` nếu đã tạo trong lab này

## Tổng kết khoá học

Bạn vừa hoàn thành toàn bộ 10 lab AWS Cloud Security:

| LAB | Học được |
|---|---|
| 00 | Account setup an toàn, MFA, CLI, Budget, CloudTrail |
| 01 | IAM: Users, Groups, Policies, Roles, privilege escalation |
| 02 | EC2: Launch, SSM connect, Security Group, CloudWatch metrics |
| 03 | VPC: Custom network, subnet, IGW, NAT, Route Table, SG vs NACL |
| 04 | S3: BPA, bucket policy, versioning, lifecycle, encryption, Access Analyzer |
| 05 | Lambda: Execution role, least privilege, CloudWatch Logs |
| 06 | RDS: Private subnet, Secrets Manager, SG chaining |
| 07 | Monitoring: CloudTrail→CloudWatch→Metric Filter→Alarm→SNS |
| 08 | Security Controls: WAF, 3-tier SG chaining, custom NACL |
| 09 | GuardDuty, Security Hub, EventBridge automation |

## Bonus challenge

Thiết kế **Security Incident Response Runbook** cho một GuardDuty finding bạn đã triage: mô tả nguồn evidence (CloudTrail, Flow Logs), bước điều tra (ai làm, từ đâu, lúc nào), bước containment (revoke credentials, isolate SG), và bước remediation + retest. Đây là bài tập chuẩn bị cho vai trò Cloud Security Engineer.
