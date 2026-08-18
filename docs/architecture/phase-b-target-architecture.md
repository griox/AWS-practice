# Phase B target architecture

```mermaid
flowchart LR
U[User] --> E[Entry point]
E --> C[Upload compute]
C --> S[(Private S3)]
C --> I[IAM role]
C --> L[CloudTrail / CloudWatch]
L --> D[Detection]
```

Trust boundaries: user-facing entry point; application role; private data boundary; audit/detection plane. Start intentionally weak only inside the lab account, collect evidence, remediate, retest, then teardown. Select low-cost services from existing Foundation Labs rather than deploying all of EC2/RDS/ECS/Lambda/ELB.

