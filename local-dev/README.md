# Local development only

Emulator/local stack được phép dùng để code nhanh, unit test và thử integration application. Nó **không dùng cho security learning** và không xác thực được IAM, trust policy, VPC/Security Group/NACL, CloudTrail, Config, GuardDuty, Security Hub, AWS billing hay service behaviour thực tế. Security verification phải chạy trong AWS lab account đã harden, với tài nguyên `csl-*` và Cleanup/Teardown.

