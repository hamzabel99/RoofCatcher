output "bucket_name" {
  value = aws_s3_bucket.roof_radar_bucket.bucket
}
output "bucket_arn" {
  value = aws_s3_bucket.roof_radar_bucket.arn
}

output "aws_s3_bucket_website_configuration" {
  value = aws_s3_bucket.roof_radar_bucket.website_endpoint
}

output "website_endpoint" {
  value = aws_s3_bucket_website_configuration.static_s3_config.website_endpoint
}
