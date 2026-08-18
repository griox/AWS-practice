# Kết quả thực hành — LAB 08: Monitoring (CloudTrail & CloudWatch)

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bằng chứng CloudTrail gửi Log vào CloudWatch Logs Group (`/csl/cloudtrail`)
<!-- Dán ảnh chụp màn hình Console: CloudWatch -> Log groups -> /csl/cloudtrail có log streams -->


---

## 2. Bằng chứng tạo SNS Topic & Xác nhận Email Subscription
<!-- Dán ảnh chụp màn hình Console: SNS -> Subscriptions status Confirmed -->


---

## 3. Bằng chứng tạo CloudWatch Metric Filters (`DeleteTrail`, `IAMChanges`)
<!-- Dán ảnh chụp màn hình Console: CloudWatch -> Log groups -> Tab Metric filters -->


---

## 4. Bằng chứng CloudWatch Alarm kích hoạt (`In alarm`) & Email thông báo
<!-- Dán ảnh chụp màn hình Console: Alarms -> In alarm và ảnh chụp email nhận được từ SNS -->


---

## 5. Bằng chứng Query kết quả bằng CloudWatch Logs Insights
<!-- Dán ảnh chụp màn hình Console: Logs Insights -> Kết quả query các security events -->


---

## ⭐ 6. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Tạo Metric Filter & Alarm cho ConsoleLoginFailures HOẶC dùng AWS Glue + Athena query CloudTrail logs.*
<!-- Dán ảnh chụp màn hình Console: Alarm ConsoleLoginFailures hoặc kết quả query SQL CloudTrail trong Athena -->

