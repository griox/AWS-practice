# AWS Cloud Security — Hands-on Labs & Architecture

Chuỗi 12 bài thực hành AWS Cloud Security chuyên sâu dành cho người đã hoàn thành **AWS Cloud Practitioner Essentials** và muốn thực hành trên môi trường thật theo tiêu chuẩn doanh nghiệp. 

Mỗi bài lab được thiết kế theo phương pháp **Console-First (hướng dẫn click-by-click trên AWS Management Console)** kèm lệnh CLI/Script đối soát, bài tập TODO tự điền, checklist xác minh, hướng dẫn dọn dẹp (cleanup) tránh phát sinh chi phí và thử thách mở rộng (bonus challenge).

---

## Yêu cầu ban đầu

- ✅ Đã học xong AWS Cloud Practitioner Essentials (hoặc tương đương)
- ✅ AWS account cá nhân (không dùng account tổ chức để tránh ảnh hưởng)
- ✅ Trình duyệt web để thao tác trên AWS Management Console
- ✅ AWS CLI v2 đã cài đặt — [Hướng dẫn cài đặt](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)

---

## 🗺️ Lộ trình Học tập Toàn diện (Full Curriculum Roadmap)

$$\begin{matrix}
\text{\textbf{Phase A: Nền Tảng (LAB-00 $\rightarrow$ LAB-11)}} & \longrightarrow & \text{\textbf{Phase B: Dự Án (PHASE-B-capstone)}} & \longrightarrow & \text{\textbf{Phase C: Báo Cáo (PHASE-C-portfolio)}} \\
\text{\small (Luyện từng service \& Security Controls)} & & \text{\small (Triển khai hệ thống hoàn chỉnh)} & & \text{\small (Đóng gói hồ sơ Portfolio \& CV)}
\end{matrix}$$

---

## Danh mục 12 Bài Lab Thực Hành (Phase A)

| LAB | Chủ đề | Dịch vụ AWS chính | Nội dung cốt lõi |
|---|---|---|---|
| [LAB 00](LAB-00-setup/README.md) | **Account Setup & Guardrails** | IAM, CloudTrail, Budgets | MFA Root, IAM Admin `csl-admin`, CLI Profile, Budget $10, CloudTrail Trail |
| [LAB 01](LAB-01-iam/README.md) | **IAM & Access Control** | IAM, STS, Policy Simulator | Users, Groups, Policies, Roles, Privilege Escalation fix, Cross-Account (`ExternalId`), SCP concept |
| [LAB 02](LAB-02-ec2/README.md) | **Compute Security** | EC2, SSM, Security Groups | Launch Web Server, kết nối không cần SSH key qua SSM Session Manager, CloudWatch Metrics |
| [LAB 03](LAB-03-vpc/README.md) | **Network Segmentation** | VPC, Subnets, IGW, NAT | Custom VPC Multi-AZ, Public vs Private Subnets, Route Tables, SG (Stateful) vs NACL (Stateless) |
| [LAB 04](LAB-04-s3/README.md) | **Storage Security** | S3, Access Analyzer | Block Public Access (BPA), S3 Versioning, Lifecycle transitions, SSE-S3, Bucket Policy |
| [LAB 05](LAB-05-lambda/README.md) | **Serverless Security** | Lambda, IAM, CloudWatch Logs | Python Function, IAM Execution Role least privilege, CloudWatch Logs, sửa lỗi AccessDenied |
| [LAB 06](LAB-06-rds/README.md) | **Database Security** | RDS MySQL, Secrets Manager | DB trong Private Subnet (`PubliclyAccessible: No`), Secrets Manager (không hardcode password), SG Chaining |
| [LAB 07](LAB-07-kms/README.md) | **KMS & Envelope Encryption** | AWS KMS, S3 SSE-KMS | Customer Managed Key (CMK), Key Policy vs IAM Policy, Envelope Encryption, Phân tách quyền giải mã |
| [LAB 08](LAB-08-monitoring/README.md) | **Telemetry & Monitoring** | CloudTrail, CloudWatch, SNS | CloudTrail $\rightarrow$ CloudWatch Logs $\rightarrow$ Metric Filter $\rightarrow$ Alarm In-Alarm $\rightarrow$ Gửi email SNS, Logs Insights |
| [LAB 09](LAB-09-security-controls/README.md) | **Network Defense & WAF** | AWS WAF, SG Chaining, NACL | AWS WAF (SQLi, CommonRuleSet, IP Set block), 3-Tier SG Chaining (Web $\rightarrow$ App $\rightarrow$ DB), Custom NACL |
| [LAB 10](LAB-10-threat-detection-ir/README.md) | **Threat Detection & IR** | GuardDuty, Security Hub, EventBridge | Triage Findings, **Incident Response**: Cô lập EC2 (`Isolation-SG`), Chụp EBS Forensics Snapshot, Revoke Session, Deactivate Key |
| [LAB 11](LAB-11-architecture-design/README.md) | **Cloud Architecture Design** | Draw.io, Well-Architected | Quy tắc đóng khung 5 lớp, Case Study Upload System, Thực hành tự vẽ hệ thống Fintech Customer Portal |

---

## Dự án Capstone & Hồ sơ Portfolio

* **[PHASE B — Secure Cloud Capstone Project](PHASE-B-capstone/README.md)**: Xây dựng hệ thống *Secure Document Processing Architecture* hoàn chỉnh (WAF $\rightarrow$ Multi-AZ ALB $\rightarrow$ Private EC2/Lambda $\rightarrow$ S3 SSE-KMS $\rightarrow$ Secrets Manager & RDS).
* **[PHASE C — Security Portfolio Integration](PHASE-C-portfolio/README.md)**: Đóng gói toàn bộ kết quả thành bài viết phân tích tấn công (*Attack Writeup*), bảng lỗi (*Findings*), giải pháp khắc phục (*Remediation*) và báo cáo an ninh tổng kết (*Final Report*).

---

## 📝 Thư mục Nộp Bài Thực Hành

Toàn bộ ảnh chụp màn hình kết quả và sơ đồ kiến trúc của học viên được lưu trữ trực tiếp tại:
* [`work/LAB-00.md`](work/LAB-00.md) đến [`work/LAB-11.md`](work/LAB-11.md)

---

## ⚠️ Quy tắc bắt buộc

> **Naming**: Mọi resource tạo ra PHẢI có prefix `csl-<topic>-` (ví dụ: `csl-iam-alice`, `csl-ec2-webserver`, `csl-s3-lab-123456789`).

> **Cleanup**: Xoá resource sau mỗi bài lab theo hướng dẫn cuối mỗi file README. Kiểm tra Cost Explorer & Billing định kỳ.

> **Chi phí cần chú ý**: NAT Gateway (~$0.045/giờ), RDS (~$0.017/giờ), KMS ($1/tháng/key). Xoá hoặc lên lịch xoá ngay sau khi thực hành xong!
