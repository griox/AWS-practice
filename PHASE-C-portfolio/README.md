# PHASE C — Security Portfolio Integration

## Mục tiêu

Đóng gói toàn bộ kiến thức, bằng chứng thực nghiệm từ chuỗi **11 bài Lab (Phase A)** và **Capstone Project (Phase B)** thành một **Hồ sơ Năng lực Bảo mật (Security Portfolio / Case Study)** chuyên nghiệp để nộp CV xin việc hoặc báo cáo dự án.

---

## Thành phần của một Bộ Báo cáo Portfolio Chuẩn

Một bộ hồ sơ kỹ sư Cloud Security hoàn chỉnh trong thư mục này bao gồm 5 tài liệu chính:

```
PHASE-C-portfolio/
├── README.md                  ← Bản hướng dẫn đóng gói Portfolio (File này)
├── attack-writeup.md          ← Kịch bản phân tích lỗ hổng & mô phỏng tấn công
├── findings/                  ← Bảng danh mục các lỗ hổng phát hiện được
│   └── README.md
├── remediation/               ← Báo cáo các biện pháp khắc phục & vá lỗi (Diff / Fix)
│   └── README.md
└── final-report.md            ← Báo cáo đánh giá An toàn Bảo mật Tổng kết (Executive Summary)
```

---

## Nội dung chi tiết các tài liệu cần hoàn thiện

### 1. [attack-writeup.md](attack-writeup.md) — Phân tích Kịch bản Tấn công
* **Mục tiêu**: Tường thuật lại cách thức một kẻ tấn công có thể khai thác các cấu hình yếu trong hệ thống (Privilege Escalation ở LAB-01, S3 Public Exposure ở LAB-04, SQLi ở LAB-09, hoặc Leaked Credentials ở LAB-10).
* **Cấu trúc**: *Giới thiệu mục tiêu $\rightarrow$ Vector tấn công $\rightarrow$ Các bước khai thác $\rightarrow$ Bằng chứng số trên CloudTrail*.

### 2. [findings/README.md](findings/README.md) — Bảng Ghi nhận Lỗ hổng (Vulnerability Findings)
* Tổng hợp các điểm yếu bảo mật theo chuẩn đánh giá rủi ro:
  * Mã lỗ hổng (Finding ID), Tên lỗ hổng, Mức độ nghiêm trọng (Critical/High/Medium/Low).
  * Tài nguyên bị ảnh hưởng (*Affected Resource*).
  * Tiêu chuẩn vi phạm (*CIS AWS Foundations Benchmark / NIST 800-53*).

### 3. [remediation/README.md](remediation/README.md) — Biện pháp Khắc phục
* Trình bày chi tiết giải pháp kỹ thuật đã áp dụng để vá từng lỗ hổng:
  * So sánh cấu hình trước khi sửa (Before) vs sau khi sửa (After).
  * Mã JSON Policy đã được siết chặt Least Privilege.
  * Bằng chứng Policy Simulator hoặc kiểm thử lại chứng minh lỗi đã được khắc phục hoàn toàn.

### 4. [final-report.md](final-report.md) — Báo cáo Tổng kết An ninh Đám mây
* Báo cáo cấp quản lý (*Executive Summary*):
  * Điểm tuân thủ bảo mật (*Security Compliance Score* từ Security Hub).
  * Sơ đồ kiến trúc trước và sau khi gia cố an toàn (*Hardened Architecture*).
  * Các khuyến nghị vận hành và kế hoạch giám sát dài hạn.

---

## Hướng dẫn Trích xuất Bằng chứng từ Thư mục `work/`

Toàn bộ ảnh chụp màn hình Console, kết quả Terminal và bản vẽ kiến trúc bạn đã lưu tại thư mục [work/](../work) sẽ được trích dẫn trực tiếp vào các tài liệu báo cáo trên.
