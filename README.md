# AWS Cloud Security — Hands-on Labs

Chuỗi 11 lab thực hành AWS dành cho người đã hoàn thành **AWS Cloud Practitioner Essentials** và muốn thực hành trên môi trường thật. Mỗi lab có hướng dẫn step-by-step Console (click-by-click) + CLI, starter files với TODO, verification checklist, cleanup commands và bonus challenge.

## Yêu cầu ban đầu

- ✅ Đã học xong AWS Cloud Practitioner Essentials (hoặc tương đương)
- ✅ AWS account cá nhân (không dùng account tổ chức)
- ✅ Trình duyệt web để thao tác trên AWS Console
- ✅ AWS CLI v2 đã cài — [Download](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)

## Lộ trình Lab

| LAB | Topic | Dịch vụ chính | Thời gian ước tính |
|---|---|---|---|
| [LAB 00](LAB-00-setup/README.md) | Account Setup | IAM, CloudTrail, Budgets | 30 phút |
| [LAB 01](LAB-01-iam/README.md) | IAM | Users, Groups, Policies, Roles, Policy Simulator | 60 phút |
| [LAB 02](LAB-02-ec2/README.md) | EC2 | EC2, SSM Session Manager, SG, CloudWatch | 45 phút |
| [LAB 03](LAB-03-vpc/README.md) | VPC | VPC, Subnet, IGW, NAT, SG Chaining, NACL | 60 phút |
| [LAB 04](LAB-04-s3/README.md) | S3 | S3, BPA, Versioning, Lifecycle, Encryption, Access Analyzer | 45 phút |
| [LAB 05](LAB-05-lambda/README.md) | Lambda | Lambda Python, IAM Execution Role, CloudWatch Logs | 40 phút |
| [LAB 06](LAB-06-rds/README.md) | RDS | RDS MySQL, Secrets Manager, Private Subnet | 60 phút |
| [LAB 07](LAB-07-monitoring/README.md) | Monitoring | CloudTrail, CloudWatch Logs, Metric Filter, Alarm, SNS | 45 phút |
| [LAB 08](LAB-08-security-controls/README.md) | Security Controls | AWS WAF, 3-Tier SG Chaining, Custom NACL | 45 phút |
| [LAB 09](LAB-09-threat-detection/README.md) | Threat Detection | GuardDuty, Security Hub, EventBridge Automation | 50 phút |
| [LAB 10](LAB-10-architecture-design/README.md) | Architecture Design | Well-Architected, Draw.io Diagram, Case Study, Fintech Portal | 60 phút |

**Tổng: ~9 giờ** | Có thể làm từng lab độc lập, nhưng nên theo thứ tự từ 00 đến 10.

---

## Dòng chảy học tập tổng thể (Full Roadmap)

$$\begin{matrix}
\text{\textbf{LAB-00 $\rightarrow$ LAB-09}} & \longrightarrow & \text{\textbf{LAB-10 (Architecture Design)}} & \longrightarrow & \text{\textbf{05-capstone-project}} & \longrightarrow & \text{\textbf{06-portfolio-integration}} \\
\text{\small (Thực hành từng service)} & & \text{\small (Thiết kế \& vẽ hệ thống)} & & \text{\small (Triển khai project hoàn chỉnh)} & & \text{\small (Đóng gói báo cáo CV)}
\end{matrix}$$

---

## Cấu trúc mỗi Lab

```
LAB-XX-topic/
├── README.md              ← Hướng dẫn chính: Objective, Steps Console, Checklist, Cleanup, Bonus
├── policies/              ← JSON với TODO để tự điền (nếu có)
│   └── *-todo.json
├── solution/              ← Đáp án để đối chiếu sau khi làm xong
│   └── *.json
├── scripts/               ← User-data scripts, helper scripts
│   └── *.sh
└── functions/             ← Lambda function code
    └── *.py
```

## Thư mục nộp bài thực hành

Mọi ảnh chụp màn hình kết quả thực hành và sơ đồ kiến trúc sẽ được lưu vào:
- **`work/LAB-00.md`** đến **`work/LAB-10.md`**

## Quy tắc bắt buộc

> **Naming**: Mọi resource PHẢI có prefix `csl-<topic>-` (ví dụ: `csl-iam-alice`, `csl-ec2-webserver`, `csl-s3-lab-123456789`)

> **Cleanup**: Xoá resource sau mỗi lab. Kiểm tra Cost Explorer và Billing định kỳ.

> **Chi phí cần chú ý**: NAT Gateway (~$0.045/giờ), RDS (~$0.017/giờ), GuardDuty (30 ngày free). Cleanup ngay sau lab!

## Tham khảo

Labs được thiết kế dựa trên:
- **AWS Foundation** (LAB 1-9): Nền tảng IAM, EC2, VPC, S3, RDS, ECS, Lambda, ELB
- **AWS Security** (LAB 1-8): SG/NACL, WAF, SSM, KMS, CloudTrail, GuardDuty, Security Hub, CloudWatch/Athena
