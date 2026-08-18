# LAB 06 — RDS: Managed Relational Database

## Mục tiêu

Tạo RDS MySQL trong private subnet, lưu database credentials vào Secrets Manager (không hardcode), kết nối từ EC2 qua Security Group chaining, và xác minh DB không thể truy cập từ internet.

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học: RDS là managed DB — AWS lo patching, backup, Multi-AZ. Lab này tập trung vào **bảo mật DB**: private subnet, Secrets Manager, và kiểm soát kết nối qua SG chaining.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| RDS MySQL | Managed relational database |
| Secrets Manager | Lưu DB credentials an toàn, không hardcode |
| VPC / Private Subnet | DB không expose ra internet |
| Security Groups | SG chaining: chỉ EC2 app mới kết nối được DB |

## Điều kiện cần có

- Hoàn thành [LAB 03 — VPC](../LAB-03-vpc/README.md) (cần có VPC với 2 subnets)
- Hoặc dùng Default VPC nếu đã cleanup LAB 03

> ⚠️ **Chi phí**: RDS `db.t3.micro` ~$0.017/giờ. **Cleanup ngay sau lab!**

---

## Thực hành

### Bước 1 — Lưu DB Password vào Secrets Manager

Không bao giờ hardcode database password. Tạo secret trước:

1. Thanh tìm kiếm → **Secrets Manager** → click **Store a new secret**
2. **Secret type**: chọn **Credentials for Amazon RDS database**

   > Nếu chưa có DB: chọn **Other type of secret** → chọn **Plaintext** → nhập:
   ```json
   {"username": "admin", "password": "CslLab06-SecurePass!"}
   ```

3. Điền credentials:
   - **User name**: `admin`
   - **Password**: tạo password mạnh (ví dụ: `CslLab06-SecurePass!`)
4. Click **Next**
5. **Secret name**: `csl-rds/mysql-credentials`
6. **Description**: `RDS credentials for LAB 06`
7. Click **Next** → **Next** → **Store**

---

### Bước 2 — Tạo Security Groups

**SG cho EC2 App (source kết nối):**

1. EC2 → **Security Groups** → **Create security group**
2. Điền:
   - **Name**: `csl-rds-app-sg`
   - **Description**: `App server — connects to DB`
   - **VPC**: chọn VPC của bạn (Default hoặc từ LAB 03)
3. **Inbound rules**: thêm rule HTTP/80 từ My IP (để có thể SSM vào)
4. Click **Create security group**

**SG cho RDS DB (chỉ allow từ App SG):**

5. **Create security group** lần nữa:
   - **Name**: `csl-rds-db-sg`
   - **Description**: `RDS DB — only allow from app SG`
   - **VPC**: cùng VPC
6. **Inbound rules** → **Add rule**:
   - **Type**: `MySQL/Aurora`
   - **Source**: chọn **Custom** → tìm và chọn `csl-rds-app-sg`
7. Click **Create security group**

> 💡 SG DB không có bất kỳ rule nào từ `0.0.0.0/0` — không thể kết nối trực tiếp từ internet.

---

### Bước 3 — Tạo DB Subnet Group

RDS cần subnet group với ít nhất 2 Availability Zones:

1. Thanh tìm kiếm → **RDS** → menu trái → **Subnet groups** → click **Create DB subnet group**
2. Điền:
   - **Name**: `csl-rds-subnet-group`
   - **Description**: `Lab 06 RDS subnet group`
   - **VPC**: chọn VPC của bạn
3. Phần **Add subnets**:
   - Chọn 2 AZ (ví dụ: `ap-southeast-1a` và `ap-southeast-1b`)
   - Chọn subnets tương ứng trong mỗi AZ
4. Click **Create**

---

### Bước 4 — Tạo RDS Instance

1. RDS → menu trái → **Databases** → click **Create database**
2. **Database creation method**: **Standard create**
3. **Engine options**: chọn **MySQL**
4. **Engine Version**: chọn phiên bản mới nhất 8.x
5. **Templates**: chọn **Free tier** (hoặc Dev/Test nếu muốn multi-AZ)
6. **Settings**:
   - **DB instance identifier**: `csl-rds-mysql`
   - **Master username**: `admin`
   - **Credentials management**: chọn **Managed in AWS Secrets Manager**
   - **AWS Secrets Manager secret**: chọn `csl-rds/mysql-credentials`
7. **Instance configuration**: `db.t3.micro`
8. **Storage**: 20 GiB, gp2
9. **Connectivity**:
   - **VPC**: chọn VPC của bạn
   - **DB subnet group**: `csl-rds-subnet-group`
   - **Public access**: **No** ← quan trọng!
   - **VPC security group**: chọn **Choose existing** → tick `csl-rds-db-sg`
10. **Additional configuration** → tắt automated backups (để giảm phí lab): Backup retention = 0
11. Click **Create database**

Đợi **Status** từ `Creating` → `Available` (~5-10 phút).

---

### Bước 5 — Xác minh DB không truy cập từ internet

Sau khi DB available:

1. RDS → **Databases** → click `csl-rds-mysql`
2. Tab **Connectivity & security** → xem:
   - **Publicly accessible**: **No** ✅
   - **Endpoint**: chú ý dạng `csl-rds-mysql.xxx.ap-southeast-1.rds.amazonaws.com`

**Thử kết nối trực tiếp từ máy tính (phải thất bại):**

3. Mở terminal → chạy (thay endpoint thực):
```bash
nc -zv csl-rds-mysql.xxx.ap-southeast-1.rds.amazonaws.com 3306 -w 5
```
Expected: `Connection refused` hoặc timeout — không kết nối được từ internet.

---

### Bước 6 — Launch EC2 và kết nối vào DB

Launch EC2 App Server với app SG để test kết nối DB:

1. EC2 → **Launch instances**
   - **Name**: `csl-rds-app-ec2`
   - **AMI**: Amazon Linux 2023
   - **Instance type**: `t2.micro`
   - **Key pair**: Proceed without key pair
   - **Network**: cùng VPC, **Firewall**: chọn `csl-rds-app-sg`
   - **Advanced details → IAM instance profile**: chọn role có `SSMManagedInstanceCore` (từ LAB 02)
2. Launch → đợi Running

**Kết nối bằng SSM và test DB:**

3. Tick instance → **Connect** → tab **Session Manager** → **Connect**

Trong terminal SSM:

```bash
# Cài MySQL client
sudo dnf install -y mariadb105

# Lấy secret từ Secrets Manager (không hardcode password!)
SECRET=$(aws secretsmanager get-secret-value \
  --secret-id "csl-rds/mysql-credentials" \
  --query SecretString --output text \
  --region ap-southeast-1)

DB_USER=$(echo $SECRET | python3 -c "import sys,json; print(json.load(sys.stdin)['username'])")
DB_PASS=$(echo $SECRET | python3 -c "import sys,json; print(json.load(sys.stdin)['password'])")

# Kết nối DB — thay DB_ENDPOINT bằng endpoint thực từ RDS Console
mysql -h DB_ENDPOINT -u "$DB_USER" -p"$DB_PASS" -e "SHOW DATABASES;"
```

Thấy danh sách databases → kết nối thành công ✅

---

## Kiểm tra kết quả

- [ ] RDS `csl-rds-mysql` có **Publicly accessible: No**
- [ ] DB SG chỉ có inbound port 3306 từ `csl-rds-app-sg` (không từ `0.0.0.0/0`)
- [ ] Kết nối từ local machine bị timeout
- [ ] `mysql` từ EC2 trong VPC kết nối thành công
- [ ] Credentials lấy từ Secrets Manager, không hardcode trong script

## Cleanup

> ⚠️ Xoá RDS trước — đây là resource tốn phí nhất!

1. RDS → **Databases** → tick `csl-rds-mysql` → **Actions** → **Delete**
   - ❌ Bỏ tick `Create final snapshot`
   - ✅ Tick `I acknowledge...`
   - Nhập `delete me` → click **Delete**
2. Đợi DB xoá hoàn toàn (~5 phút)
3. EC2 → terminate `csl-rds-app-ec2`
4. RDS → **Subnet groups** → xoá `csl-rds-subnet-group`
5. Secrets Manager → xoá `csl-rds/mysql-credentials`
6. EC2 → **Security Groups** → xoá `csl-rds-db-sg` và `csl-rds-app-sg`
7. **Kiểm tra Cost Explorer** để xác nhận không còn RDS charge!

## Bonus challenge

Bật **RDS IAM Authentication** — thay vì username/password, EC2 lấy authentication token từ IAM role và kết nối DB mà không cần password cố định. Đây là best practice loại bỏ hoàn toàn password management cho DB.

## Tiếp theo

→ [LAB 07 — Monitoring](../LAB-07-monitoring/README.md)
