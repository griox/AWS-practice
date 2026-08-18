# LAB 09 — Security Controls: WAF & Network Defense

## Mục tiêu

Thực hành các lớp bảo vệ mạng nâng cao: Security Group chaining 3 tier, custom Network ACL, và AWS WAF WebACL để chặn traffic theo IP và pattern SQL injection.

## Lý thuyết liên quan

Sau LAB 03, bạn đã biết cơ bản về SG và NACL. Lab này đi sâu hơn: SG chaining (không dùng CIDR), NACL stateless rules, và WAF layer 7.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| Security Groups | Stateful firewall — source SG reference (không phải CIDR) |
| Network ACL | Stateless firewall tại subnet level |
| AWS WAF | Layer 7 — filter HTTP requests theo rule |
| IP Set | Danh sách IP để WAF block |

## Điều kiện cần có

- Hoàn thành [LAB 03 — VPC](../LAB-03-vpc/README.md)
- Có VPC với ít nhất 1 subnet

---

## Thực hành

### Phần A — Security Group 3-Tier Chaining

Thay vì cấp quyền theo CIDR (địa chỉ IP), cấp theo SG — chỉ instance gắn đúng SG mới kết nối được.

#### Bước 1 — Tạo 3 Security Groups

1. EC2 → **Security Groups** → **Create security group**

**SG tầng Web** (nhận HTTP từ internet):
- **Name**: `csl-sec-web-tier-sg`
- **VPC**: chọn VPC của bạn
- **Inbound**: Type `HTTP`, Source `My IP`
- **Create security group**

**SG tầng App** (chỉ nhận từ Web SG):
- **Name**: `csl-sec-app-tier-sg`
- **VPC**: cùng VPC
- **Inbound** → Add rule:
  - **Type**: Custom TCP
  - **Port**: `8080`
  - **Source**: Custom → tìm và chọn `csl-sec-web-tier-sg`
- **Create security group**

**SG tầng DB** (chỉ nhận từ App SG):
- **Name**: `csl-sec-db-tier-sg`
- **VPC**: cùng VPC
- **Inbound** → Add rule:
  - **Type**: `MySQL/Aurora`
  - **Source**: Custom → chọn `csl-sec-app-tier-sg`
- **Create security group**

#### Bước 2 — Xác minh SG chaining đúng

1. Click vào `csl-sec-db-tier-sg` → tab **Inbound rules**
2. Xem cột **Source**: phải hiển thị **sg-xxxx** (SG ID của app tier)
3. **Không có** bất kỳ rule nào với Source `0.0.0.0/0` hoặc IP cụ thể từ internet

> 💡 Đây là **Defense in depth**: ngay cả khi kẻ tấn công biết endpoint DB, họ vẫn không thể kết nối trực tiếp — phải đi qua web tier → app tier → mới đến được DB tier.

---

### Phần B — Custom Network ACL

NACL là stateless — phải viết cả inbound VÀ outbound để traffic hoạt động.

#### Bước 3 — Tạo Custom NACL

1. VPC → menu trái → **Network ACLs** → **Create network ACL**
2. Điền:
   - **Name**: `csl-sec-custom-nacl`
   - **VPC**: chọn VPC của bạn
3. Click **Create network ACL**

**Thêm Inbound rules:**

4. Tab **Inbound rules** → **Edit inbound rules**
5. Click **Add new rule**:
   - Rule 100 | Type: `HTTP (80)` | Source: `0.0.0.0/0` | Allow
6. Click **Add new rule**:
   - Rule 200 | Type: `Custom TCP` | Port range: `1024-65535` | Source: `0.0.0.0/0` | Allow
   
   > ℹ️ Rule 200 là cho **ephemeral ports** — response traffic về client. NACL stateless nên phải cho phép tường minh.

7. Click **Save changes**

**Thêm Outbound rules:**

8. Tab **Outbound rules** → **Edit outbound rules**
9. Thêm 2 rules giống Inbound (cho HTTP outbound + ephemeral)
10. **Save changes**

#### Bước 4 — So sánh với NACL mặc định

1. Xem NACL mặc định của VPC: rule 100 `Allow All *`
2. Xem NACL custom vừa tạo: phải viết từng rule rõ ràng

**Quan sát điểm quan trọng:**
- NACL mặc định: 1 rule "Allow All" là đủ (stateless nhưng allow tất cả)
- NACL custom với whitelist: phải nhớ **cả ephemeral ports** không thì response bị block

---

### Phần C — AWS WAF WebACL

WAF hoạt động ở Layer 7 (HTTP) — có thể filter theo URL, header, body, IP.

#### Bước 5 — Tạo IP Set để block

1. Thanh tìm kiếm → **WAF & Shield** → menu trái → **IP sets** → **Create IP set**
2. Điền:
   - **IP set name**: `csl-sec-blocked-ips`
   - **Region**: `Asia Pacific (Singapore)`
   - **IP version**: IPv4
   - **IP addresses**: `203.0.113.0/24` ← đây là IP range dành cho documentation (không phải IP thật)
3. Click **Create IP set**

#### Bước 6 — Tạo WAF WebACL

1. Menu trái → **Web ACLs** → click **Create web ACL**
2. **Resource type**: **Regional resources**
3. **Region**: `Asia Pacific (Singapore)`
4. **Name**: `csl-sec-waf-acl`
5. Click **Next**

**Thêm rules:**

6. Click **Add rules** → **Add managed rule groups**
7. Expand **AWS managed rule groups** → tìm và toggle ON:
   - `AWSManagedRulesCommonRuleSet` ← rules phổ biến (XSS, path traversal...)
   - `AWSManagedRulesSQLiRuleSet` ← chống SQL injection
8. Click **Add rules**

**Thêm IP-based block rule:**

9. Click **Add rules** → **Add my own rules and rule groups** → **IP set**
10. Điền:
    - **Name**: `BlockKnownBadIPs`
    - **IP set**: chọn `csl-sec-blocked-ips`
    - **Action**: **Block**
11. Click **Add rule**

12. **Priority**: kéo để `BlockKnownBadIPs` ở priority 1 (chặn trước)
13. Click **Next** → **Default action**: Allow
14. Click **Next** → **Next** → **Create web ACL**

#### Bước 7 — Xem WAF rules đã tạo

1. Click vào `csl-sec-waf-acl`
2. Tab **Rules**: thấy 3 rules — BlockKnownBadIPs, CommonRuleSet, SQLiRuleSet
3. Tab **Overview**: xem Request count (sẽ có data khi associate với ALB/CloudFront)

> ℹ️ Để WAF hoạt động thật sự, cần associate với Application Load Balancer hoặc CloudFront distribution. Trong lab này chỉ tạo và cấu hình để hiểu structure.

---

## Kiểm tra kết quả

- [ ] DB SG chỉ có inbound từ App SG — không có CIDR `0.0.0.0/0`
- [ ] App SG chỉ có inbound từ Web SG trên port 8080
- [ ] Custom NACL có cả inbound VÀ outbound rules với ephemeral ports 1024-65535
- [ ] WAF WebACL có 3 rules: IP block, CommonRuleSet, SQLiRuleSet
- [ ] IP Set `csl-sec-blocked-ips` chứa `203.0.113.0/24`

## Cleanup

1. WAF → **Web ACLs** → tick `csl-sec-waf-acl` → **Delete** → xác nhận
2. WAF → **IP sets** → tick `csl-sec-blocked-ips` → **Delete**
3. VPC → **Network ACLs** → tick `csl-sec-custom-nacl` → **Actions** → **Delete**
4. EC2 → **Security Groups** → xoá `csl-sec-db-tier-sg`, `csl-sec-app-tier-sg`, `csl-sec-web-tier-sg`
   (xoá db trước, rồi app, rồi web vì dependency)

## Bonus challenge

Associate WAF WebACL với một **Application Load Balancer** (tạo ALB đơn giản, gắn WAF, dùng `curl` với header SQLi như `' OR 1=1 --`). Xem WAF Metrics → **Sampled requests** để thấy request bị block với lý do `SQLi`.

## Tiếp theo

→ [LAB 10 — Threat Detection & IR](../LAB-10-threat-detection-ir/README.md)
