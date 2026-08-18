# Kết quả thực hành — LAB 05: Lambda

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bằng chứng tạo IAM Execution Role cho Lambda
<!-- Dán ảnh chụp màn hình Console: IAM -> Roles -> csl-lambda-execution-role -->


---

## 2. Bằng chứng cấu hình Lambda Function & Environment Variables
<!-- Dán ảnh chụp màn hình Console: Lambda -> Configuration -> Environment variables -->


---

## 3. Bằng chứng Test Function thành công (StatusCode 200)
<!-- Dán ảnh chụp màn hình Console: Tab Test -> Execution result: succeeded -->


---

## 4. Bằng chứng CloudWatch Logs của Lambda
<!-- Dán ảnh chụp màn hình Console: CloudWatch -> Log groups -> Log events của Lambda -->


---

## 5. Bằng chứng Least-Privilege (Lỗi AccessDenied khi chưa cấp quyền S3 và thành công sau khi cấp)
<!-- Dán ảnh chụp màn hình: Log CloudWatch hiển thị AccessDenied rồi thành công -->


---

## ⭐ 6. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Tạo Function URL với AuthType=NONE (gọi bằng curl) và so sánh với AuthType=AWS_IAM.*
<!-- Dán ảnh chụp màn hình Terminal: Gọi Lambda Function URL qua curl thành công ở public mode và yêu cầu SigV4 ở IAM mode -->

