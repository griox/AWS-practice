# Cloud Security Learning Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a safe Vietnamese documentation repository that connects existing AWS Foundation/AWS Security course labs to a complete A → B → C cloud-security learning path, with all Phase A lab guides and Phase B/C delivery artifacts.

**Architecture:** Markdown is the product: the root roadmap directs learners to guarded setup, chapter-level course linkage, and self-contained lab guides. Lab guides use a shared twelve-section contract and only refer to learner-owned, `csl-*`-prefixed resources. Phase B and Phase C are honest future scaffolds, not runnable infrastructure.

**Tech Stack:** Git repository (when filesystem permits), Markdown, Mermaid, AWS Console/AWS CLI references; no runtime application or cloud deployment.

## Global Constraints

- All learner-facing content is in Vietnamese with AWS product names retained in English where clearer.
- Each chapter/lab states the relevant source materials under `/Users/huyngo/Cloud Security/AWS Foundation` and `/Users/huyngo/Cloud Security/AWS Security`.
- Every lab README contains: Objective, Prerequisites, Architecture, Setup, Vulnerable configuration, Attack / investigation, Expected results, Root cause, Remediation, Verification, Cleanup, Self-check questions.
- No task deploys AWS infrastructure, creates credentials, enables billable services, or targets resources outside a learner-created lab boundary.
- AWS resource examples use the `csl-*` prefix and cleanup deletes only that prefix.
- `local-dev` explicitly cannot validate AWS security controls.
- `git init` is attempted in the project root; if sandbox policy blocks `.git`, retain the working files and report the limitation without bypassing the sandbox.

---

### Task 1: Establish the roadmap and safety baseline

**Files:**
- Create: `README.md`
- Create: `00-setup/README.md`
- Create: `00-setup/aws-account-hardening.md`
- Create: `00-setup/iac-bootstrap/README.md`

**Interfaces:**
- Consumes: source mapping in `docs/superpowers/specs/2026-08-17-cloud-security-learning-design.md`.
- Produces: the safety and navigation requirements all chapter/lab READMEs link back to.

- [ ] **Step 1: Write the failing documentation-contract check**

Run: `rg --files-without-match 'AWS Foundation|AWS Security|Teardown|chi phí|local-dev' README.md 00-setup/*.md`

Expected: the files do not yet exist or the check reports missing required language.

- [ ] **Step 2: Write the root roadmap and setup guides**

Include the A → B → C path, source-lab mapping, cost warning, dedicated-account recommendation, MFA/root guidance, budget alarm guidance, CLI profile naming, and `csl-*` naming convention. Mark bootstrap as future/disposable and prohibit using it for security conclusions.

- [ ] **Step 3: Run the documentation-contract check**

Run: `rg --files-without-match 'AWS Foundation|AWS Security|Teardown|chi phí|local-dev' README.md 00-setup/*.md`

Expected: no output.

- [ ] **Step 4: Verify the safety baseline**

Run: `rg -n 'root|MFA|Budget|csl-|không.*public|Cleanup|teardown' README.md 00-setup`

Expected: each safety concept appears in the root/setup documentation.

- [ ] **Step 5: Commit**

Run: `git add README.md 00-setup && git commit -m "docs: add cloud security learning safety baseline"`

Expected: commit succeeds when Git metadata can be created; otherwise record the sandbox block.

### Task 2: Deliver the Phase A IAM chapter

**Files:**
- Create: `01-iam/README.md`
- Create: `01-iam/lab-privilege-escalation/README.md`
- Create: `01-iam/lab-least-privilege-fix/README.md`

**Interfaces:**
- Consumes: Task 1 safety baseline and AWS Foundation Lab 2 / AWS Security IAM concepts.
- Produces: two guided IAM learning labs, where the remediation lab can be completed after the investigation lab.

- [ ] **Step 1: Write the failing README-shape check**

Run: `for f in 01-iam/lab-*/README.md; do test -f "$f" || continue; rg -q '## 12. Câu hỏi tự kiểm tra' "$f" || printf 'missing contract: %s\\n' "$f"; done`

Expected: missing files or contract failures before the lab READMEs are written.

- [ ] **Step 2: Write the chapter and controlled privilege-escalation investigation guide**

Document only a learner-owned low-privilege principal, a learner-created target role, clearly named `csl-iam-*`, and inspection/audit actions. State stop conditions, CloudTrail evidence to collect, and prohibition on pre-existing or third-party identities.

- [ ] **Step 3: Write the least-privilege remediation guide**

Document the before/after permission matrix, narrow policy scope, policy conditions/permission-boundary rationale, IAM Policy Simulator verification, and prefix-limited teardown.

- [ ] **Step 4: Run the README-shape check**

Run: `for f in 01-iam/lab-*/README.md; do for s in '1. Mục tiêu' '2. Điều kiện tiên quyết' '3. Kiến trúc' '4. Setup' '5. Cấu hình có lỗ hổng' '6. Attack / Investigation' '7. Kết quả mong đợi' '8. Root cause' '9. Remediation' '10. Verification' '11. Cleanup' '12. Câu hỏi tự kiểm tra'; do rg -q "## $s" "$f" || printf '%s: %s\\n' "$f" "$s"; done; done`

Expected: no output.

- [ ] **Step 5: Verify the safety boundary**

Run: `rg -n 'csl-iam-|không.*tài nguyên|CloudTrail|Policy Simulator|Cleanup' 01-iam`

Expected: both labs document scoped resources, evidence, verification, and cleanup.

- [ ] **Step 6: Commit**

Run: `git add 01-iam && git commit -m "docs: add IAM attack-first learning labs"`

Expected: commit succeeds when Git metadata can be created; otherwise record the sandbox block.

### Task 3: Scaffold the remaining Phase A chapters

**Files:**
- Create: all chapter/lab `README.md` files under `02-network`, `03-storage`, and `04-detection-logging` listed in the approved design spec.

**Interfaces:**
- Consumes: Task 1 safety baseline and exact source-material references from the design spec.
- Produces: stable navigation and explicit prerequisites for later implementation cycles.

- [ ] **Step 1: Write the failing planned-status check**

Run: `rg --files-without-match 'Planned|chưa triển khai' 02-network/lab-*/README.md 03-storage/lab-*/README.md 04-detection-logging/lab-*/README.md`

Expected: missing files or files without planned status.

- [ ] **Step 2: Write complete chapter and lab READMEs**

For each, include Course linkage with exact source paths, learner-owned setup, vulnerable configuration, investigation, expected evidence, remediation, verification, cost/safety notes, cleanup, and the complete twelve-section contract.

- [ ] **Step 3: Run the planned-status and source-linkage checks**

Run: `rg --files-without-match 'Planned|chưa triển khai' 02-network/lab-*/README.md 03-storage/lab-*/README.md 04-detection-logging/lab-*/README.md; rg --files-without-match '/Users/huyngo/Cloud Security/' 02-network 03-storage 04-detection-logging`

Expected: no output.

- [ ] **Step 4: Commit**

Run: `git add 02-network 03-storage 04-detection-logging && git commit -m "docs: scaffold remaining phase A chapters"`

Expected: commit succeeds when Git metadata can be created; otherwise record the sandbox block.

### Task 4: Prepare Phases B/C and the local-development boundary

**Files:**
- Create: `05-capstone-project/README.md`
- Create: `06-portfolio-integration/README.md`
- Create: `docs/architecture/phase-b-target-architecture.md`
- Create: `local-dev/README.md`

**Interfaces:**
- Consumes: chapter outcomes from Tasks 1–3 and source workload-building labs.
- Produces: a low-cost capstone target and portfolio evidence checklist, without infrastructure or application code.

- [ ] **Step 1: Write the failing boundary check**

Run: `rg --files-without-match 'không.*security learning|không.*xác thực|emulator' local-dev/README.md`

Expected: missing file or missing boundary language.

- [ ] **Step 2: Write Phase B architecture and Phase C portfolio documentation**

Specify a small serverless upload workflow, source lessons used, trust boundaries, evidence path, intentionally vulnerable starting state, remediation destination, cost constraints, and full teardown. Define Phase C deliverables: threat model, attack narrative, findings, before/after comparison, evidence, retest, and final report.

- [ ] **Step 3: Write the local-development boundary**

Allow emulator use for application coding only; explicitly disallow claims about IAM, VPC/security-group, CloudTrail, GuardDuty, Config, or AWS billing behaviour based on emulator results.

- [ ] **Step 4: Run the final documentation inventory**

Run: `find . -name README.md -not -path './.git/*' | sort; rg --files-without-match 'Course linkage|Liên kết khóa học' 01-iam 02-network 03-storage 04-detection-logging; rg --files-without-match 'không.*security learning|không.*xác thực|emulator' local-dev/README.md`

Expected: the README inventory matches the design structure; both `rg -L` checks return no output.

- [ ] **Step 5: Commit**

Run: `git add 05-capstone-project 06-portfolio-integration docs/architecture local-dev && git commit -m "docs: prepare capstone and portfolio roadmap"`

Expected: commit succeeds when Git metadata can be created; otherwise record the sandbox block.

### Task 5: Repository-level quality review

**Files:**
- Verify: all learner-facing Markdown files created by Tasks 1–4.

**Interfaces:**
- Consumes: the complete documentation tree.
- Produces: structural/safety verification and an accurate handoff note.

- [ ] **Step 1: Verify the required lab-section contract**

Run: `for f in {01-iam,02-network,03-storage,04-detection-logging}/lab-*/README.md; do for s in '1. Mục tiêu' '2. Điều kiện tiên quyết' '3. Kiến trúc' '4. Setup' '5. Cấu hình có lỗ hổng' '6. Attack / Investigation' '7. Kết quả mong đợi' '8. Root cause' '9. Remediation' '10. Verification' '11. Cleanup' '12. Câu hỏi tự kiểm tra'; do rg -q "## $s" "$f" || printf '%s: %s\\n' "$f" "$s"; done; done`

Expected: no output.

- [ ] **Step 2: Verify no secrets or unsafe generic targeting was introduced**

Run: `rg -n -i '(AKIA[0-9A-Z]{16}|aws_secret_access_key|BEGIN (RSA |OPENSSH )?PRIVATE KEY|\\*:\\*)' --glob '*.md' . || true`

Expected: no credential-shaped strings; any policy wildcard occurrence requires a clearly labelled explanatory context and is reviewed before handoff.

- [ ] **Step 3: Verify source integration and safety coverage**

Run: `rg --files-without-match '/Users/huyngo/Cloud Security/' 01-iam 02-network 03-storage 04-detection-logging; rg --files-without-match 'Cleanup|Teardown' README.md 00-setup/*.md 01-iam/lab-*/README.md`

Expected: no output.

- [ ] **Step 4: Inspect Git state**

Run: `git status --short && git log -1 --oneline`

Expected: commits are present if Git initialization was permitted; otherwise status reports the known `.git` sandbox limitation.
