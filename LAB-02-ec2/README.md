# LAB 02 — EC2: Elastic Compute Cloud

## Mục tiêu

Launch một EC2 instance chạy web server, kết nối bằng **SSM Session Manager** (không cần SSH key hay port 22), hiểu Security Group, và gắn IAM Role vào instance.

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học: EC2 là IaaS, pay-per-use, nhiều loại instance. Lab này thực hành launch, connect, và bảo mật một instance thực tế trên Console.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| EC2 | Virtual machine trên cloud |
| Security Groups | Firewall cho EC2 instance |
| SSM Session Manager | Kết nối vào instance không cần SSH key |
| IAM Instance Profile | Gắn IAM Role vào EC2 |
| CloudWatch | Xem metrics CPU, network |

## Điều kiện cần có

- Hoàn thành [LAB 01](../LAB-01-iam/README.md)
- Region: `ap-southeast-1` (Singapore)

---

## Thực hành

### Bước 1 — Tạo IAM Role cho EC2

EC2 cần một Role để gọi AWS API (SSM, S3...) mà không cần Access Key cứng:

1. Thanh tìm kiếm → **IAM** → menu trái → **Roles** → click **Create role**
2. **Trusted entity type**: **AWS service**
3. **Use case**: chọn **EC2** → click **Next**
4. Tìm và tick các policy sau:
   - `AmazonSSMManagedInstanceCore` ← cho phép SSM Session Manager
   - `AmazonS3ReadOnlyAccess`
5. Click **Next**
6. **Role name**: `csl-ec2-instance-role`
7. Click **Create role**

---

### Bước 2 — Tạo Security Group

Security Group quy định traffic nào được vào/ra EC2. Trong lab này chỉ mở port 80 (HTTP):

1. Thanh tìm kiếm → **EC2** → menu trái → **Security Groups** → click **Create security group**
2. Điền:
   - **Security group name**: `csl-ec2-webserver-sg`
   - **Description**: `Lab 02 - Web server Security Group`
   - **VPC**: chọn VPC mặc định (Default VPC)
3. Phần **Inbound rules** → click **Add rule**:
   - **Type**: `HTTP`
   - **Source**: `My IP` ← tự động lấy IP của bạn
4. Click **Create security group**

> 💡 Chú ý: **không mở port 22 (SSH)**. Ta sẽ dùng SSM Session Manager thay thế — không cần key pair, không cần port 22.

---

### Bước 3 — Launch EC2 Instance

1. EC2 → menu trái → **Instances** → click **Launch instances**
2. Điền tên: `csl-ec2-webserver`
3. **Application and OS Images (AMI)**: chọn **Amazon Linux 2023** (Amazon Linux, free tier eligible)
4. **Instance type**: `t2.micro` (Free Tier eligible)
5. **Key pair**: chọn **Proceed without a key pair** ← dùng SSM thay SSH
6. **Network settings** → click **Edit**:
   - **VPC**: Default VPC
   - **Subnet**: chọn bất kỳ subnet public nào
   - **Auto-assign public IP**: **Enable**
   - **Firewall (security groups)**: chọn **Select existing security group** → tick `csl-ec2-webserver-sg`
7. **Advanced details** → phần **IAM instance profile**: chọn `csl-ec2-instance-role`
8. **Advanced details** → phần **User data**: paste đoạn script sau

```bash
#!/bin/bash
yum update -y
yum install -y httpd
systemctl enable httpd
systemctl start httpd

INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)

cat > /var/www/html/index.html << HTML
<!DOCTYPE html>
<html>
<head><title>CSL Lab 02 - EC2</title></head>
<body style="font-family: Arial; text-align: center; padding: 50px; background: #f0f0f0;">
  <h1 style="color: #232F3E;">🚀 Hello from EC2!</h1>
  <p><b>Instance ID:</b> ${INSTANCE_ID}</p>
  <p><b>Availability Zone:</b> ${AZ}</p>
  <p style="color: #888; font-size: 12px;">CSL Lab 02 — AWS EC2 Practice</p>
</body>
</html>
HTML
```

9. Click **Launch instance**

---

### Bước 4 — Truy cập web server

1. EC2 → **Instances** → click vào `csl-ec2-webserver`
2. Đợi **Instance state** chuyển sang `Running` và **Status check** là `2/2 checks passed` (~2-3 phút)
3. Ở phần **Details**, sao chép **Public IPv4 address**
4. Mở trình duyệt → truy cập `http://<Public-IP>`

Bạn sẽ thấy trang web hiển thị Instance ID và Availability Zone.

> Nếu trang không load sau 3 phút: kiểm tra Security Group có inbound rule HTTP từ IP của bạn không.

---

### Bước 5 — Kết nối vào instance bằng SSM Session Manager

Đây là cách kết nối an toàn hơn SSH — không cần key pair, không cần port 22:

1. EC2 → **Instances** → tick vào `csl-ec2-webserver`
2. Click **Connect** (nút phía trên)
3. Chọn tab **Session Manager** → click **Connect**

Một terminal sẽ mở ra ngay trong trình duyệt. Chạy các lệnh sau để khám phá:

```bash
# Xem metadata của instance
curl -s http://169.254.169.254/latest/meta-data/instance-id

# Xem IAM role credentials (tự động cấp bởi role csl-ec2-instance-role)
curl -s http://169.254.169.254/latest/meta-data/iam/security-credentials/csl-ec2-instance-role

# Dùng role để list S3 — không cần cấu hình Access Key
aws s3 ls --region ap-southeast-1

# Xem log user-data script đã chạy
cat /var/log/cloud-init-output.log | tail -20
```

Gõ `exit` để đóng session.

---

### Bước 6 — Thay đổi Security Group và quan sát tác động

Xoá rule HTTP và xem web không truy cập được nữa:

1. EC2 → **Security Groups** → click `csl-ec2-webserver-sg`
2. Tab **Inbound rules** → click **Edit inbound rules**
3. Click **Delete** trên rule HTTP → click **Save rules**
4. Thử reload trang web → timeout (expected)
5. Quay lại **Edit inbound rules** → **Add rule** → HTTP → My IP → **Save rules**
6. Reload trang web → hoạt động trở lại ✅

---

### Bước 7 — Xem CloudWatch Metrics

1. EC2 → **Instances** → click `csl-ec2-webserver`
2. Tab **Monitoring** ở phần dưới
3. Xem biểu đồ **CPU Utilization**, **Network In**, **Network Out**
4. Click vào bất kỳ biểu đồ nào → **View in metrics** để xem chi tiết hơn trong CloudWatch

---

## Kiểm tra kết quả

- [ ] Instance `csl-ec2-webserver` đang ở trạng thái **Running**
- [ ] Truy cập `http://<Public-IP>` thấy trang web với Instance ID
- [ ] SSM Session Manager kết nối thành công — không cần key pair
- [ ] Bên trong instance, `aws s3 ls` chạy được nhờ IAM Role (không có Access Key trong instance)
- [ ] Sau khi xoá SG rule HTTP: web timeout; thêm lại: web hoạt động

## Cleanup

1. EC2 → **Instances** → tick `csl-ec2-webserver` → **Instance state** → **Terminate instance** → xác nhận
2. Đợi instance chuyển sang **Terminated** (~2 phút)
3. **Security Groups** → tick `csl-ec2-webserver-sg` → **Actions** → **Delete security groups** → xác nhận
4. IAM → **Roles** → tick `csl-ec2-instance-role` → **Delete** → xác nhận

## Bonus challenge

Launch thêm một instance **trong private subnet** (không có Public IP). Kết nối vào nó qua SSM — SSM vẫn hoạt động nhờ SSM VPC Endpoints hoặc NAT Gateway. Đây là best practice — production instance không nên có Public IP.

## Tiếp theo

→ [LAB 03 — VPC](../LAB-03-vpc/README.md)
