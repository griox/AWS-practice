# Kết quả thực hành — LAB 07: AWS KMS & Encryption

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bằng chứng tạo Customer Managed Key (CMK) & Bật Key Rotation
<!-- Dán ảnh chụp màn hình Console: KMS -> Customer managed keys -> csl-kms-s3-key có Key rotation: Enabled -->


---

## 2. Bằng chứng cấu hình S3 Bucket sử dụng SSE-KMS
<!-- Dán ảnh chụp màn hình Console: S3 -> Bucket Properties -> Default encryption SSE-KMS với CMK -->


---

## 3. Bằng chứng file tải lên S3 được mã hoá bằng KMS CMK
<!-- Dán ảnh chụp màn hình Console: S3 Object -> Tab Properties -> Server-side encryption settings -->


---

## 4. Bằng chứng Thí nghiệm Phân tách Quyền (Lỗi AccessDenied khi User chỉ có quyền S3 nhưng không có quyền KMS)
<!-- Dán ảnh chụp màn hình: User csl-kms-intern gặp lỗi KMS.AccessDeniedException khi tải file -->


---

## 5. Bằng chứng giải mã thành công sau khi thêm vào KMS Key Policy
<!-- Dán ảnh chụp màn hình: User tải và mở file confidential.txt thành công sau khi được cấp quyền trong Key Policy -->


---

## 6. Bằng chứng Audit Trail các sự kiện KMS trên CloudTrail
<!-- Dán ảnh chụp màn hình Console: CloudTrail -> Event history -> Sự kiện GenerateDataKey và Decrypt -->


---

## ⭐ 7. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Tạo KMS Grant tạm thời cho 1 session/role và thu hồi (Revoke Grant).*
<!-- Dán ảnh chụp màn hình hoặc kết quả CLI tạo và thu hồi KMS Grant -->

