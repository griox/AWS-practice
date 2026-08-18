# Kết quả thực hành — LAB 10: Threat Detection & Incident Response (IR)

**Học viên:** 
**Ngày thực hiện:** 

---

## 1. Bằng chứng GuardDuty Detector & Sample Findings
<!-- Dán ảnh chụp màn hình Console: GuardDuty -> Findings -->


---

## 2. Bằng chứng tích hợp Security Hub & xem Compliance Score
<!-- Dán ảnh chụp màn hình Console: Security Hub -> Summary & Findings từ GuardDuty -->


---

## 3. Bằng chứng Hành động 1: Cô lập máy chủ EC2 (Isolation SG - Deny All)
<!-- Dán ảnh chụp màn hình Console: Security Group csl-ir-isolation-sg không có rule và được gán vào EC2 bị nhiễm -->


---

## 4. Bằng chứng Hành động 2: Đóng băng chứng cứ số (EBS Forensics Snapshot)
<!-- Dán ảnh chụp màn hình Console: EC2 -> Snapshots -> Snapshot của instance bị cô lập -->


---

## 5. Bằng chứng Hành động 3 & 4: Vô hiệu hoá Access Key & Thu hồi Active Sessions
<!-- Dán ảnh chụp màn hình: Access Key Inactive và Inline Deny Policy với aws:TokenIssueTime -->


---

## 6. Bằng chứng Hành động 5: Truy vết phạm vi thiệt hại (Blast Radius) qua CloudTrail
<!-- Dán ảnh chụp màn hình: CloudWatch Logs Insights query toàn bộ hành vi của compromised identity -->


---

## ⭐ 7. Bonus Challenge (Thử thách mở rộng)
*Đề bài: Xây dựng kịch bản EventBridge + Lambda tự động cô lập EC2 khi GuardDuty phát hiện C2 beaconing.*
<!-- Dán ảnh chụp màn hình EventBridge Rule, code Lambda hoặc log thực thi tự động cô lập -->

