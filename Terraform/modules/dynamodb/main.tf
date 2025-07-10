resource "aws_dynamodb_table" "roofradar_users" {
  name         = "roofradar_users"
  billing_mode = "PAY_PER_REQUEST"  

  hash_key = "email"  

  attribute {
    name = "email"
    type = "S"  # String
  }
}