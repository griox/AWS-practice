-- Athena SQL Query — CloudTrail Security Events
-- TODO: Thay DATABASE_TODO.TABLE_TODO bằng Glue table thực của bạn
-- Database thường là "default" hoặc "csl_logs"

SELECT
  eventtime,
  -- TODO: thêm cột useridentity.username để biết ai thực hiện action
  eventname,
  -- TODO: thêm cột sourceipaddress
  awsregion,
  json_extract_scalar(requestparameters, '$.roleName') AS target_role,
  json_extract_scalar(requestparameters, '$.bucketName') AS target_bucket
FROM
  DATABASE_TODO.TABLE_TODO   -- TODO: thay bằng tên thực
WHERE
  -- TODO: filter 7 ngày gần nhất
  -- Gợi ý: eventtime >= to_iso8601(current_timestamp - interval '7' day)
  eventname IN (
    'DeleteTrail',
    'UpdateAssumeRolePolicy',
    'PutBucketPublicAccessBlock',
    'AuthorizeSecurityGroupIngress',
    'CreateUser'
    -- TODO: thêm các eventname nguy hiểm khác bạn muốn monitor
  )
ORDER BY eventtime DESC
LIMIT 100;
