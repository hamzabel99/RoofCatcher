resource "aws_dynamodb_table" "roofradar_users" {
  name         = "roofradar_users"
  billing_mode = "PAY_PER_REQUEST"  

  hash_key = "email"  

  attribute {
    name = "email"
    type = "S"  # String
  }
}


resource "aws_dynamodb_table" "pending_users" {
  name           = "roofradar_pending_users"
  billing_mode   = "PAY_PER_REQUEST"  # Mode à la demande
  hash_key       = "email"

  attribute {
    name = "email"
    type = "S"
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  server_side_encryption {
    enabled = true
  }
}