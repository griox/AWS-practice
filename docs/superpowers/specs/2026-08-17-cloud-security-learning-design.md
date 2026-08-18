# Cloud Security Learning — Design Specification

## Purpose

Create a Vietnamese, hands-on AWS Cloud Security learning repository for a learner with basic networking knowledge and AWS Cloud Practitioner Essentials. The learning sequence is **A → B → C**:

1. **Phase A — Security Lab / attack-first:** understand a deliberately weak configuration, investigate its AWS evidence, explain the root cause, remediate it, and verify the result.
2. **Phase B — Cloud Security Project:** apply the isolated lessons to a small, intentionally vulnerable AWS workload.
3. **Phase C — Portfolio integration:** package the project into a clear architecture, attack narrative, detections, remediation evidence, and professional write-up.

This implementation creates the repository foundation, all Phase A lab guides, and complete documentation/artifact skeletons for Phases B and C. It does not deploy AWS resources or provide active credentials; every operational step remains scoped to a learner-owned lab account.

The repository is a companion to the learner's existing **AWS Cloud Foundation** and **AWS Security** learning materials. It does not replace them: each chapter states the exact foundation/security topics to complete first and turns those concepts into a controlled attack → investigate → remediate exercise.

## Audience and assumptions

- The learner knows IP networking concepts and has completed AWS Cloud Practitioner Essentials.
- The learner can use the AWS Console and AWS CLI, but is not assumed to have security-specialist experience.
- Every AWS action is performed in a dedicated learning account or isolated learning environment controlled by the learner.

## Source materials in the current Cloud Security project

The existing material is located at `/Users/huyngo/Cloud Security/` and is the authoritative prerequisite/reference set for this repository:

| Learning area | Source material | How this repository extends it |
| --- | --- | --- |
| AWS account and CLI | `AWS Foundation/LAB 1/LAB 1 - AWS Introduction - Report.docx` | Adds account hardening, budget, MFA, and cleanup discipline. |
| IAM | `AWS Foundation/LAB 2/LAB 2 - IAM - Report.docx` | Adds controlled privilege-escalation analysis, audit evidence, and least-privilege remediation. |
| Network | `AWS Foundation/LAB 4/LAB 4 - VIRTUAL PRIVATE CLOUD (VPC) - Report.docx`; `AWS Security/LAB 1/LAB01-SG-NACLs-Report.docx`; `AWS Security/LAB 2/LAB 2 - AWS WAF, AWS Route53 Resolver DNS Firewall.docx` | Moves from constructing/troubleshooting network controls to identifying unsafe exposure, observing traffic, and applying defense in depth. |
| Storage and data protection | `AWS Foundation/LAB 5/LAB 5 - SIMPLE STORAGE SERVICE (S3) - Report.docx`; `AWS Security/LAB 4/Day04_AWS-KMS-Secret-Manager-Certificate-Manager.docx` | Adds public-access risk analysis, bucket-policy remediation, encryption and secrets-management context. |
| Detection and logging | `AWS Security/LAB 5/LAB 5 - AWS Config and AWS CloudTrail - Report.docx`; `AWS Security/LAB 6/LAB 6 - Amazon GuardDuty - Report.docx`; `AWS Security/LAB 7/LAB 7 - AWS Security Hub - Report.docx`; `AWS Security/LAB 8/LAB 8 - Amazon CloudWatch & Athena.docx` | Adds attack-to-evidence investigation, detection triage, and verification after remediation. |
| Phase B workload building blocks | AWS Foundation Labs 3 (EC2), 6 (RDS), 7 (ECS), 8 (Lambda), and 9 (ELB/CloudFront/Route 53) | Supplies the compute and edge-service choices for the small workload; Phase B selects a low-cost subset rather than recreating every service. |

The linked CloudFormation/YAML files are reference material, not defaults to deploy. Before any reuse, their resources, regions, IAM grants, public endpoints, and teardown behaviour must be reviewed against this repository's safety constraints.

## Project structure

```text
cloud-security-learning/
├── README.md
├── 00-setup/
│   ├── README.md
│   ├── aws-account-hardening.md
│   └── iac-bootstrap/README.md
├── 01-iam/
│   ├── README.md
│   ├── lab-privilege-escalation/README.md
│   └── lab-least-privilege-fix/README.md
├── 02-network/
│   ├── README.md
│   ├── lab-open-security-group/README.md
│   └── lab-vpc-flow-logs-analysis/README.md
├── 03-storage/
│   ├── README.md
│   ├── lab-public-s3-bucket/README.md
│   └── lab-s3-bucket-policy-fix/README.md
├── 04-detection-logging/
│   ├── README.md
│   ├── lab-cloudtrail-analysis/README.md
│   └── lab-guardduty-findings/README.md
├── 05-capstone-project/README.md
├── 06-portfolio-integration/README.md
├── local-dev/README.md
└── docs/
    ├── architecture/phase-b-target-architecture.md
    └── superpowers/
        └── specs/2026-08-17-cloud-security-learning-design.md
```

## Documentation contract

Every chapter README provides context, prerequisite knowledge, lab order, cost/safety notes, and links to its labs. Every lab README must include exactly these learner-facing sections:

1. Objective
2. Prerequisites
3. Architecture
4. Setup
5. Vulnerable configuration
6. Attack / investigation
7. Expected results
8. Root cause
9. Remediation
10. Verification
11. Cleanup
12. Self-check questions

Every chapter and lab README also begins with a **Course linkage** block containing:

- AWS Cloud Foundation concepts to revisit before the lab;
- AWS Security concepts to revisit before the lab;
- a short explanation of how the lab operationalises those concepts;
- a learner-editable source reference field, populated with the exact local file path, lesson URL, or lesson identifier when the existing materials are available.

Commands must be explicitly scoped to named lab resources in the learner's own account. They must never target a wildcard account, a third-party system, or internet-discovered resources.

## Phase A

### Account setup

`00-setup` establishes the mandatory guardrails before any lab: root MFA, root credential non-use, a separate administrative identity, billing access, a small budget and alerts, region awareness, a resource naming prefix, CloudTrail awareness, and a fixed cleanup habit. `iac-bootstrap` is a later convenience for disposable lab infrastructure, not a way to bypass safety review.

Course linkage: Cloud Foundation account basics, IAM basics, billing, regions, and shared-responsibility; AWS Security identity protection, monitoring foundations, and incident readiness.

### IAM: privilege escalation lab

The lab uses a purpose-created low-privilege principal and a purpose-created target role with a predictable `csl-iam-*` prefix. The weak policy demonstrates an IAM permission pattern that lets that principal alter a role relationship inside the lab boundary. The investigation is limited to inspecting the learner-owned policies and reviewing the CloudTrail event generated by the lab action. It explicitly prohibits using the technique against pre-existing identities or resources.

Course linkage: Cloud Foundation IAM users, roles, policies, and STS concepts; AWS Security IAM policy evaluation, privilege escalation risk, CloudTrail audit trails, and least privilege.

### IAM: least-privilege fix lab

The fix replaces the weak grant with a narrowly scoped policy, conditions where appropriate, and a permission boundary as a defense-in-depth control. Verification uses IAM Policy Simulator and a deny/allow matrix: approved lab actions still work; role-assumption mutation no longer does. Cleanup removes only resources created under the lab prefix.

Course linkage: Cloud Foundation IAM policy and role concepts; AWS Security least privilege, policy conditions, permission boundaries, policy simulation, and auditability.

## Network, Storage, and Detection/Logging labs

Network → VPC, subnet, route table, and security-group fundamentals plus AWS Security network controls and VPC Flow Logs. Storage → S3 fundamentals plus block-public-access, bucket policy, encryption, and access analysis. Detection/Logging → CloudTrail/CloudWatch foundations plus GuardDuty, investigation, and alert triage. Each lab has the same complete documentation contract, a learner-owned `csl-*` resource boundary, a documented cost note, and teardown.

The source-material mapping is concrete: Network uses Foundation Lab 4 and Security Labs 1–2; Storage uses Foundation Lab 5 and Security Lab 4; Detection/Logging uses Security Labs 5–8. Each corresponding README must cite these paths in its Course linkage block and describe the new security objective that follows the source exercise.

## Phase B target

The capstone is a small upload workflow: an internet-facing entry point, application compute, an upload-processing function, an S3 bucket, narrowly scoped IAM roles, CloudTrail/CloudWatch observability, and an intentionally weak initial configuration. It will reuse lessons from IAM, network exposure, S3 policies, and detection. It should default to a low-cost serverless design and include a complete teardown.

## Phase C target

Phase C turns the capstone into portfolio evidence: architecture diagram, threat model, attack path, CloudTrail/CloudWatch/GuardDuty evidence, before/after policy comparison, remediation rationale, validation results, cleanup evidence, and a concise security report.

## Safety, cost, and scope constraints

- Use a dedicated AWS account when possible; otherwise use a dedicated, clearly labelled lab boundary.
- Enable MFA before creating lab identities. Never use root credentials for routine actions.
- Give each lab a unique, documented naming prefix and delete only resources bearing that prefix.
- Prefer free-tier/low-cost services. Document potentially billable services before setup and turn them off during cleanup.
- No scanning, enumeration, exploitation, or changes against resources the learner does not own and intentionally create for the lab.
- Do not expose a resource publicly merely to demonstrate a finding. If a public configuration is later required for a storage/network lab, constrain it to non-sensitive, disposable data and reverse it promptly.
- `local-dev` is for emulator-backed development speed only. It cannot be used to validate AWS IAM, networking, logging, or detection behavior.

## Acceptance criteria for this delivery

- The root roadmap makes the A → B → C sequence and prerequisites clear.
- Setup documentation covers account hardening, cost control, lab naming, and teardown discipline.
- Six Phase A lab READMEs satisfy the documentation contract and safety constraints.
- Phase B includes a target architecture, workload/IaC/application/security directory skeleton, threat model, deployment safety constraints, verification matrix, and teardown plan.
- Phase C includes a vulnerable-app boundary, attack write-up, findings template, remediation plan, evidence checklist, and final report template.
- No AWS resource, credential, infrastructure deployment, or live attack is created by this repository setup.

## Non-goals

- No AWS account creation, credentials, infrastructure deployment, public exposure, or live exploitation is performed during repository setup.
- No claim that local emulators replicate AWS security behavior.
- No production-ready capstone implementation in this delivery.
