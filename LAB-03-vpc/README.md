# LAB 03 — VPC: Virtual Private Cloud

## Mục tiêu

Tạo một VPC tùy chỉnh hoàn chỉnh: public subnet, private subnet, Internet Gateway, NAT Gateway, route tables, Security Groups. Hiểu sự khác biệt giữa SG (stateful) và NACL (stateless).

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học: VPC là mạng ảo riêng trên AWS. Lab này tự tay xây dựng VPC thay vì dùng Default VPC — đây là cách mọi production system vận hành.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| VPC | Mạng ảo riêng biệt |
| Subnet (Public/Private) | Phân vùng mạng trong VPC |
| Internet Gateway (IGW) | Kết nối VPC ra internet |
| NAT Gateway | Cho private subnet đi ra internet nhưng không nhận kết nối vào |
| Route Table | Quy tắc định tuyến traffic |
| Security Group (SG) | Firewall **stateful** ở cấp ENI (instance) |
| Network ACL (NACL) | Firewall **stateless** ở cấp subnet |

## Điều kiện cần có

- Hoàn thành [LAB 00](../LAB-00-setup/README.md)
- Region: `ap-southeast-1` (Singapore)

> ⚠️ **Chi phí**: NAT Gateway ~$0.045/giờ. **Cleanup ngay sau lab!**

---

## Kiến trúc sẽ xây dựng

```
Internet
    │
    ▼
Internet Gateway
    │
    ▼
VPC (10.0.0.0/16)
├── Public Subnet (10.0.1.0/24)    → Route: 0.0.0.0/0 → IGW
│       └── EC2 Web Server (có Public IP)
│       └── NAT Gateway
└── Private Subnet (10.0.2.0/24)  → Route: 0.0.0.0/0 → NAT GW
        └── EC2 App Server (không có Public IP)
```

---

## Thực hành

### Bước 1 — Tạo VPC

1. Thanh tìm kiếm → **VPC** → menu trái → **Your VPCs** → click **Create VPC**
2. Chọn **VPC only** (không chọn "VPC and more" để hiểu từng bước)
3. Điền:
   - **Name tag**: `csl-vpc-lab`
   - **IPv4 CIDR**: `10.0.0.0/16`
4. Click **Create VPC**

---

### Bước 2 — Tạo Subnets

**Tạo Public Subnet:**

1. Menu trái → **Subnets** → click **Create subnet**
2. **VPC ID**: chọn `csl-vpc-lab`
3. Phần **Subnet settings** → click **Add new subnet** (hoặc điền vào form hiện tại):
   - **Subnet name**: `csl-vpc-public-subnet`
   - **Availability Zone**: `ap-southeast-1a`
   - **IPv4 CIDR**: `10.0.1.0/24`
4. Click **Create subnet**

Sau khi tạo, bật auto-assign public IP:

5. Tick vào `csl-vpc-public-subnet` → **Actions** → **Edit subnet settings**
6. ✅ Tick **Enable auto-assign public IPv4 address** → click **Save**

**Tạo Private Subnet:**

1. **Create subnet** lần nữa với cùng VPC `csl-vpc-lab`:
   - **Subnet name**: `csl-vpc-private-subnet`
   - **Availability Zone**: `ap-southeast-1a`
   - **IPv4 CIDR**: `10.0.2.0/24`
2. Click **Create subnet** *(không bật auto-assign public IP)*

---

### Bước 3 — Tạo và gắn Internet Gateway

Internet Gateway cho phép VPC giao tiếp với internet:

1. Menu trái → **Internet gateways** → click **Create internet gateway**
2. **Name tag**: `csl-vpc-igw` → click **Create internet gateway**
3. Trang vừa tạo → click **Attach to VPC** (banner vàng phía trên)
4. Chọn `csl-vpc-lab` → click **Attach internet gateway**

---

### Bước 4 — Tạo Route Table cho Public Subnet

Route table quy định traffic đi đâu:

1. Menu trái → **Route tables** → click **Create route table**
2. Điền:
   - **Name**: `csl-vpc-public-rt`
   - **VPC**: chọn `csl-vpc-lab`
3. Click **Create route table**

**Thêm route ra internet:**

4. Tab **Routes** → click **Edit routes** → click **Add route**
   - **Destination**: `0.0.0.0/0`
   - **Target**: chọn **Internet Gateway** → chọn `csl-vpc-igw`
5. Click **Save changes**

**Gắn route table vào public subnet:**

6. Tab **Subnet associations** → click **Edit subnet associations**
7. Tick `csl-vpc-public-subnet` → click **Save associations**

---

### Bước 5 — Tạo NAT Gateway

NAT Gateway cho private subnet đi ra internet nhưng không để internet kết nối vào:

1. Menu trái → **NAT gateways** → click **Create NAT gateway**
2. Điền:
   - **Name**: `csl-vpc-natgw`
   - **Subnet**: chọn `csl-vpc-public-subnet` ← NAT phải nằm trong public subnet
   - **Connectivity type**: `Public`
3. Click **Allocate Elastic IP** để tự tạo IP
4. Click **Create NAT gateway**
5. Đợi **State** chuyển từ `Pending` → `Available` (~1-2 phút)

**Tạo Route Table cho Private Subnet:**

6. **Route tables** → **Create route table**
   - **Name**: `csl-vpc-private-rt`
   - **VPC**: `csl-vpc-lab`
7. Tab **Routes** → **Edit routes** → **Add route**:
   - **Destination**: `0.0.0.0/0`
   - **Target**: chọn **NAT Gateway** → chọn `csl-vpc-natgw`
8. Tab **Subnet associations** → **Edit subnet associations** → tick `csl-vpc-private-subnet`

---

### Bước 6 — Tạo Security Groups (3-tier)

**SG cho Public (Web) tier — nhận HTTP từ internet:**

1. EC2 → **Security Groups** → **Create security group**
2. Điền:
   - **Name**: `csl-vpc-public-sg`
   - **Description**: `Web tier — allow HTTP from internet`
   - **VPC**: chọn `csl-vpc-lab`
3. **Inbound rules** → **Add rule**: Type `HTTP`, Source `My IP`
4. Click **Create security group**

**SG cho Private (App) tier — chỉ nhận từ Web SG:**

5. **Create security group** lần nữa:
   - **Name**: `csl-vpc-private-sg`
   - **Description**: `App tier — allow only from web tier`
   - **VPC**: `csl-vpc-lab`
6. **Inbound rules** → **Add rule**:
   - **Type**: `Custom TCP`
   - **Port range**: `8080`
   - **Source**: chọn **Custom** → tìm và chọn `csl-vpc-public-sg`
7. Click **Create security group**

> 💡 **Security Group Chaining**: thay vì dùng CIDR, tham chiếu SG khác làm source. Traffic chỉ được phép nếu đến từ instance gắn đúng SG đó.

---

### Bước 7 — Launch EC2 instances để kiểm tra

**Launch instance trong Public Subnet:**

1. EC2 → **Launch instances**
   - **Name**: `csl-vpc-public-ec2`
   - **AMI**: Amazon Linux 2023
   - **Instance type**: `t2.micro`
   - **Key pair**: Proceed without key pair
   - **Network settings**: VPC = `csl-vpc-lab`, Subnet = `csl-vpc-public-subnet`
   - **Firewall**: chọn existing SG `csl-vpc-public-sg`
   - **Advanced details → User data**: paste script user-data từ [LAB-02 scripts](../LAB-02-ec2/scripts/user-data.sh)
2. Launch

**Launch instance trong Private Subnet:**

3. **Launch instances** lần nữa:
   - **Name**: `csl-vpc-private-ec2`
   - AMI, instance type giống trên
   - **Network settings**: VPC = `csl-vpc-lab`, Subnet = `csl-vpc-private-subnet`
   - **Auto-assign public IP**: **Disable**
   - **Firewall**: `csl-vpc-private-sg`
4. Launch

**So sánh 2 instances:**

5. Instances → xem chi tiết từng instance:
   - `csl-vpc-public-ec2`: có **Public IPv4 address** → truy cập `http://<Public-IP>`
   - `csl-vpc-private-ec2`: **không có** Public IPv4 address ← đây là mục tiêu

---

### Bước 8 — Tìm hiểu Network ACL

NACL là firewall **stateless** ở cấp subnet — khác với SG stateful:

1. VPC → menu trái → **Network ACLs**
2. Xem NACL mặc định → tab **Inbound rules** và **Outbound rules**
3. Ghi nhận rule số 100: `Allow All` — NACL mặc định cho phép tất cả

**Điểm khác biệt SG vs NACL:**

| | Security Group | Network ACL |
|---|---|---|
| Áp dụng cho | EC2 instance (ENI) | Subnet |
| Stateful? | ✅ Stateful | ❌ Stateless |
| Response traffic | Tự động allow | Phải viết rule riêng |
| Rule order | Evaluate all rules | Evaluate theo số thứ tự |

---

## Kiểm tra kết quả

- [ ] VPC `csl-vpc-lab` với CIDR `10.0.0.0/16` tồn tại
- [ ] Public subnet route table: destination `0.0.0.0/0` → target là IGW
- [ ] Private subnet route table: destination `0.0.0.0/0` → target là NAT Gateway
- [ ] Instance public có Public IP, web server accessible qua trình duyệt
- [ ] Instance private **không có** Public IP
- [ ] Private SG chỉ có inbound từ public SG (không có CIDR `0.0.0.0/0`)

## Cleanup

> ⚠️ Thứ tự cleanup quan trọng — NAT Gateway phải xoá trước khi release Elastic IP!

1. **Instances** → terminate cả 2 instances → đợi terminated
2. **NAT gateways** → tick `csl-vpc-natgw` → **Actions** → **Delete NAT gateway** → xác nhận
3. Đợi NAT Gateway deleted (~1 phút) → **Elastic IPs** → tick IP vừa tạo → **Release Elastic IP address**
4. **Internet gateways** → tick `csl-vpc-igw` → **Actions** → **Detach from VPC** → rồi **Delete**
5. **Security Groups** → xoá `csl-vpc-public-sg` và `csl-vpc-private-sg`
6. **Route tables** → xoá `csl-vpc-public-rt` và `csl-vpc-private-rt`
7. **Subnets** → xoá `csl-vpc-public-subnet` và `csl-vpc-private-subnet`
8. **Your VPCs** → tick `csl-vpc-lab` → **Actions** → **Delete VPC** → xác nhận

## Bonus challenge

Tạo một **custom NACL** cho private subnet: chỉ cho phép port 8080 inbound từ public subnet CIDR (`10.0.1.0/24`) và deny tất cả còn lại. Vì NACL stateless, bạn cần tự viết cả **outbound rule** cho ephemeral ports (1024-65535). Thử dự đoán kết quả trước khi test.

## Tiếp theo

→ [LAB 04 — S3](../LAB-04-s3/README.md)
