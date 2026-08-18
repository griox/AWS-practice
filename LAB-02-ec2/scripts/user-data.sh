#!/bin/bash
# EC2 User Data Script — LAB 02
# Chạy tự động khi instance khởi động lần đầu

yum update -y
yum install -y httpd

# Khởi động Apache
systemctl enable httpd
systemctl start httpd

# Tạo trang web đơn giản
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)
LOCAL_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)

cat > /var/www/html/index.html << HTML
<!DOCTYPE html>
<html>
<head><title>CSL Lab 02 - EC2</title></head>
<body style="font-family: Arial; text-align: center; padding: 50px; background: #f0f0f0;">
  <h1 style="color: #232F3E;">🚀 Hello from EC2!</h1>
  <p><b>Instance ID:</b> ${INSTANCE_ID}</p>
  <p><b>Availability Zone:</b> ${AZ}</p>
  <p><b>Private IP:</b> ${LOCAL_IP}</p>
  <p style="color: #888; font-size: 12px;">CSL Lab 02 — AWS EC2 Practice</p>
</body>
</html>
HTML

echo "User data script completed at $(date)" >> /var/log/csl-lab02.log
