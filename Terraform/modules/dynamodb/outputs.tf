output "arn_table_dynamo_final_users" {
    value=aws_dynamodb_table.roofradar_users.arn
}

output "arn_table_dynamo_pending_users" {
    value=aws_dynamodb_table.pending_users.arn
}