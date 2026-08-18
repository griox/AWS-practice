# Threat model

Assets: uploads, IAM credentials, audit logs. Boundaries: internet→entry point; compute→S3; operator→audit plane. Threats: overly broad IAM, public bucket, unvalidated upload, missing telemetry. Controls: scoped role, BPa/encryption, validation, CloudTrail/CloudWatch/GuardDuty, teardown.
