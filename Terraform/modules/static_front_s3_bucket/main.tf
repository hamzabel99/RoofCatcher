locals {
  files_to_upload = fileset(var.local_static_folder, "**")  # Récupère tous les fichiers du dossier

  mime_types = {
    ".html" = "text/html"
    ".css"  = "text/css"
    ".js"   = "application/javascript"
    ".json" = "application/json"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".gif"  = "image/gif"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
    ".pdf"  = "application/pdf"
    ".txt"  = "text/plain"
    ".xml"  = "application/xml"
    ".woff" = "font/woff"
    ".woff2" = "font/woff2"
    ".ttf"  = "font/ttf"
    ".eot"  = "application/vnd.ms-fontobject"
  }
}

resource "aws_s3_bucket" "roof_radar_bucket" {
  bucket = var.bucket_name

  tags = var.tags
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.roof_radar_bucket.id

  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_object" "front_files" {
  for_each = { for file in local.files_to_upload : file => file }

  bucket = aws_s3_bucket.roof_radar_bucket.id
  key    = "${each.key}"   
  source = "${var.local_static_folder}/${each.value}"
  etag   = filemd5("${var.local_static_folder}/${each.value}")
  
  content_type = lookup(
    local.mime_types,
    lower(regex("\\.[^.]+$", each.key)),
    "text/plain"
  )
  
  # AJOUT : Forcer l'affichage inline pour éviter les téléchargements
  content_disposition = "inline"
}



resource "aws_s3_bucket_website_configuration" "static_s3_config" {
  bucket = aws_s3_bucket.roof_radar_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}


resource "aws_s3_bucket_public_access_block" "website_bucket_pab" {
  bucket = aws_s3_bucket.roof_radar_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.roof_radar_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = "*"
        Action = "s3:GetObject"
        Resource = "${aws_s3_bucket.roof_radar_bucket.arn}/*"
      }
    ]
  })
  depends_on = [aws_s3_bucket_public_access_block.website_bucket_pab]

}
