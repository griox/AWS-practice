# AWS Cloud Security — Hands-on Labs

Chuỗi 10 lab thực hành AWS dành cho người đã hoàn thành **AWS Cloud Practitioner Essentials** và muốn thực hành trên môi trường thật. Mỗi lab có hướng dẫn step-by-step CLI + Console, starter files với TODO, verification checklist, cleanup commands và bonus challenge.

## Yêu cầu ban đầu

- ✅ Đã học xong AWS Cloud Practitioner Essentials (hoặc tương đương)
- ✅ AWS account cá nhân (không dùng account tổ chức)
- ✅ AWS CLI v2 đã cài — [Download](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- ✅ Python 3.x (dùng trong một số lab)

## Lộ trình Lab

| LAB | Topic | Dịch vụ | Thời gian ước tính |
|---|---|---|---|
| [LAB 00](LAB-00-setup/README.md) | Account Setup | IAM, CloudTrail, Budgets | 30 phút |
| [LAB 01](LAB-01-iam/README.md) | IAM | Users, Groups, Policies, Roles, STS | 60 phút |
| [LAB 02](LAB-02-ec2/README.md) | EC2 | EC2, SSM, Security Groups, CloudWatch | 45 phút |
| [LAB 03](LAB-03-vpc/README.md) | VPC | VPC, Subnet, IGW, NAT, NACL | 60 phút |
| [LAB 04](LAB-04-s3/README.md) | S3 | S3, BPA, Bucket Policy, Encryption | 45 phút |
| [LAB 05](LAB-05-lambda/README.md) | Lambda | Lambda, IAM Role, CloudWatch Logs | 40 phút |
| [LAB 06](LAB-06-rds/README.md) | RDS | RDS, Secrets Manager, Private Subnet | 60 phút |
| [LAB 07](LAB-07-monitoring/README.md) | Monitoring | CloudTrail, CloudWatch, SNS Alarm | 45 phút |
| [LAB 08](LAB-08-security-controls/README.md) | Security Controls | WAF, SG Chaining, NACL | 45 phút |
| [LAB 09](LAB-09-threat-detection/README.md) | Threat Detection | GuardDuty, Security Hub, EventBridge | 50 phút |

**Tổng: ~8 giờ** | Có thể làm từng lab độc lập, nhưng nên theo thứ tự.

## Cấu trúc mỗi Lab

```
LAB-XX-topic/
├── README.md              ← Hướng dẫn chính: Objective, Steps, Checklist, Cleanup, Bonus
├── policies/              ← JSON với TODO để tự điền
│   └── *-todo.json
├── solution/              ← Đáp án để đối chiếu sau khi làm xong
│   └── *.json
├── scripts/               ← User-data scripts, helper scripts
│   └── *.sh
└── functions/             ← Lambda function code
    └── *.py
```

## Quy tắc bắt buộc

> **Naming**: Mọi resource PHẢI có prefix `csl-<topic>-` (ví dụ: `csl-iam-alice`, `csl-ec2-webserver`, `csl-s3-lab-123456789`)

> **Cleanup**: Xoá resource sau mỗi lab. Kiểm tra Cost Explorer và Billing hàng tuần.

> **Scope**: Chỉ thao tác trên resource của bạn trong account lab. Không test trên account khác.

> **Chi phí cần chú ý**: NAT Gateway (~$0.045/giờ), RDS (~$0.017/giờ), GuardDuty (30 ngày free). Cleanup ngay sau lab!

## Tham khảo

Labs được thiết kế dựa trên:
- **AWS Foundation** (LAB 1-9): Nền tảng IAM, EC2, VPC, S3, RDS, ECS, Lambda, ELB
- **AWS Security** (LAB 1-8): SG/NACL, WAF, SSM, KMS, CloudTrail, GuardDuty, Security Hub, CloudWatch/Athena
