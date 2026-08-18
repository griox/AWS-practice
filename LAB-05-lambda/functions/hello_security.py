import json
import boto3
import os

print('Lambda function loaded')

def lambda_handler(event, context):
    """
    LAB 05 — AWS Lambda Demo
    
    Function này:
    1. Đọc message từ event
    2. Ghi log ra CloudWatch
    3. (Optional) Đọc một object từ S3 nếu có IAM Role
    """
    
    print(f"Event received: {json.dumps(event, indent=2)}")
    
    # Lấy message từ event
    message = event.get('message', 'No message provided')
    
    # Log ra CloudWatch Logs (tự động)
    print(f"Processing message: {message}")
    
    # Đọc environment variable (cấu hình qua Lambda Console)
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
            print(f"S3 error (expected if no role): {e}")
    
    return {
        'statusCode': 200,
        'body': json.dumps({
            'message': f"Processed: {message}",
            'environment': env_name,
            'requestId': context.aws_request_id
        })
    }
