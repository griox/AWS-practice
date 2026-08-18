# LAB 05 — Lambda: Serverless Functions

## Mục tiêu

Tạo Lambda function Python, cấu hình IAM Execution Role đúng chuẩn least-privilege, test qua Console, đọc CloudWatch Logs, và quan sát lỗi IAM khi function thiếu quyền.

## Lý thuyết liên quan (Cloud Practitioner)

Bạn đã học: Lambda là FaaS — chạy code không cần quản lý server. Lab này tập trung vào **IAM Execution Role** của Lambda — nếu role quá rộng, kẻ tấn công compromise function là compromise cả hệ thống.

## Dịch vụ sử dụng

| Dịch vụ | Mục đích |
|---|---|
| Lambda | Chạy Python function |
| IAM Execution Role | Quyền Lambda dùng để gọi AWS services |
| CloudWatch Logs | Log tự động từ Lambda |
| S3 | Nguồn data (tích hợp optional) |

## Điều kiện cần có

- Hoàn thành [LAB 01 — IAM](../LAB-01-iam/README.md)

---

## Thực hành

### Bước 1 — Tạo IAM Execution Role cho Lambda

Lambda cần role để ghi vào CloudWatch Logs. Áp dụng **least privilege**:

1. Thanh tìm kiếm → **IAM** → **Roles** → **Create role**
2. **Trusted entity type**: **AWS service**
3. **Use case**: tìm và chọn **Lambda** → click **Next**
4. Tìm và tick: `AWSLambdaBasicExecutionRole` ← chỉ cho phép ghi CloudWatch Logs
5. Click **Next**
6. **Role name**: `csl-lambda-execution-role`
7. Click **Create role**

---

### Bước 2 — Tạo Lambda Function

1. Thanh tìm kiếm → **Lambda** → click **Create function**
2. Chọn **Author from scratch**
3. Điền:
   - **Function name**: `csl-lambda-hello-security`
   - **Runtime**: `Python 3.12`
   - **Architecture**: `x86_64`
4. Phần **Permissions** → chọn **Use an existing role** → chọn `csl-lambda-execution-role`
5. Click **Create function**

---

### Bước 3 — Viết Code Function

1. Scroll xuống phần **Code source**
2. File `lambda_function.py` mặc định đang mở → xóa hết và dán code từ file `functions/hello_security.py`:

```python
import json
import boto3
import os

print('Lambda function loaded')

def lambda_handler(event, context):
    print(f"Event received: {json.dumps(event, indent=2)}")
    
    message = event.get('message', 'No message provided')
    print(f"Processing message: {message}")
    
    env_name = os.environ.get('ENVIRONMENT', 'development')
    print(f"Running in environment: {env_name}")
    
    # Optional: đọc S3 nếu có bucket được cấu hình
    s3_bucket = os.environ.get('S3_BUCKET_NAME', '')
    if s3_bucket:
        try:
            s3 = boto3.client('s3')
            response = s3.list_objects_v2(Bucket=s3_bucket, MaxKeys=5)
            object_count = response.get('KeyCount', 0)
            print(f"S3 bucket {s3_bucket} has {object_count} objects")
        except Exception as e:
            print(f"S3 error: {e}")
    
    return {
        'statusCode': 200,
        'body': json.dumps({
            'message': f"Processed: {message}",
            'environment': env_name,
            'requestId': context.aws_request_id
        })
    }
```

3. Click **Deploy** (nút vàng)

---

### Bước 4 — Cấu hình Environment Variables

1. Tab **Configuration** → menu trái **Environment variables** → click **Edit**
2. Click **Add environment variable**:
   - **Key**: `ENVIRONMENT`
   - **Value**: `lab`
3. Click **Save**

---

### Bước 5 — Test Function

1. Tab **Test** → click **Create new event**
2. **Event name**: `csl-test-event`
3. Dán nội dung từ `functions/test-event.json`:

```json
{
  "message": "Hello from LAB 05 — Lambda Security Practice!",
  "timestamp": "2026-08-18T00:00:00Z",
  "source": "manual-test"
}
```

4. Click **Save** → click **Test**

Kết quả hiển thị phía dưới:

- **Execution result: succeeded** ✅
- **Response**: JSON với `statusCode: 200`
- **Log output**: thấy các dòng print từ code

---

### Bước 6 — Xem CloudWatch Logs

1. Tab **Monitor** → click **View CloudWatch logs**
2. Chọn log stream mới nhất (thời gian gần nhất)
3. Xem các log events — thấy output của các lệnh `print()` trong code

---

### Bước 7 — Quan sát lỗi IAM khi thiếu quyền S3

Thêm S3 bucket vào environment variable rồi test:

1. Tab **Configuration** → **Environment variables** → **Edit**
2. **Add environment variable**:
   - **Key**: `S3_BUCKET_NAME`
   - **Value**: `csl-s3-lab-<account-id>` (bucket từ LAB 04)
3. Click **Save**

4. Tab **Test** → click **Test** lần nữa

5. Xem **Log output** → thấy dòng lỗi:
   ```
   S3 error: An error occurred (AccessDenied) when calling the ListObjectsV2 operation
   ```

Đây là minh chứng **least privilege** — role chỉ có quyền CloudWatch Logs, không có quyền S3.

**Fix — thêm S3 read permission vào role:**

6. IAM → **Roles** → click `csl-lambda-execution-role`
7. Tab **Permissions** → **Add permissions** → **Attach policies**
8. Tìm `AmazonS3ReadOnlyAccess` → tick → **Add permissions**

> ⚠️ Trong production: thay vì dùng managed policy `S3ReadOnly` cho toàn bộ S3, viết inline policy chỉ cho phép bucket cụ thể.

9. Quay lại Lambda → **Test** lại → log hiển thị:
   ```
   S3 bucket csl-s3-lab-xxx has 3 objects
   ```

---

## Kiểm tra kết quả

- [ ] Role `csl-lambda-execution-role` có trusted entity là `lambda.amazonaws.com`
- [ ] Lambda invoke trả về `statusCode: 200`
- [ ] CloudWatch Logs có log stream với các `print()` từ function
- [ ] Trước khi thêm S3 policy: log có dòng `AccessDenied` ❌
- [ ] Sau khi thêm S3 policy: log có dòng `S3 bucket has X objects` ✅

## Cleanup

1. Lambda → **Functions** → tick `csl-lambda-hello-security` → **Actions** → **Delete** → xác nhận
2. CloudWatch → **Log groups** → tìm `/aws/lambda/csl-lambda-hello-security` → **Actions** → **Delete log group(s)**
3. IAM → **Roles** → xoá `csl-lambda-execution-role`

## Bonus challenge

Tạo **Lambda function URL** (HTTPS endpoint không cần API Gateway). Function URL mặc định là `AuthType=NONE` — gọi được bằng `curl` mà không cần AWS credentials. Chuyển sang `AuthType=AWS_IAM` và thấy sự khác biệt. Đây là thực hành so sánh authenticated vs unauthenticated endpoint.

## Tiếp theo

→ [LAB 06 — RDS](../LAB-06-rds/README.md)
