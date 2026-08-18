-- Athena SQL Query — CloudTrail Security Events (Solution)
SELECT
  eventtime,
  useridentity.username   AS actor,
  eventname,
  sourceipaddress,
  awsregion,
  json_extract_scalar(requestparameters, '$.roleName')   AS target_role,
  json_extract_scalar(requestparameters, '$.bucketName') AS target_bucket
FROM
  default.cloudtrail_logs
WHERE
  eventtime >= to_iso8601(current_timestamp - interval '7' day)
  AND eventname IN (
    'DeleteTrail', 'StopLogging',
    'UpdateAssumeRolePolicy', 'PutRolePolicy', 'AttachUserPolicy',
    'PutBucketPublicAccessBlock', 'PutBucketPolicy',
    'AuthorizeSecurityGroupIngress',
    'CreateUser', 'DeleteUser', 'CreateAccessKey'
  )
ORDER BY eventtime DESC
LIMIT 100;
