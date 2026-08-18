# Phase B — Secure cloud project

## Mục tiêu
Xây upload workflow nhỏ: entry point → Lambda → private S3, IAM role hẹp, CloudTrail/CloudWatch/GuardDuty evidence, teardown.

## Dựa trên bài nguồn
Foundation Labs 5, 8, 9 và Security Labs 4–8 tại /Users/huyngo/Cloud Security/.

## Thành phần
- infrastructure: IaC plan và checklist review trước deploy.
- application: upload-handler contract, validation, no secrets.
- security: threat model, control matrix, verification.
- documentation: runbook/cost/teardown.

Không deploy cho đến khi review resource, region, IAM, public endpoint và cost; mọi resource prefix csl-capstone-*.
