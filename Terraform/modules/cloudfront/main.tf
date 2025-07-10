provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

resource "aws_acm_certificate" "roofradar_cert" {
  provider          = aws.us_east_1
  domain_name       = "roofradar.xyz"
  validation_method = "DNS"

  subject_alternative_names = ["www.roofradar.xyz"]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_cloudfront_distribution" "roofradar_cdn" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = "CDN for RoofRadar static site"

  aliases = ["roofradar.xyz", "www.roofradar.xyz"]

  origin {
  domain_name = var.aws_s3_bucket_website_configuration
  origin_id   = "s3-origin"

  custom_origin_config {
    http_port              = 80
    https_port             = 443
    origin_protocol_policy = "http-only"
    origin_ssl_protocols = ["TLSv1.2"]

  }
}

  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "s3-origin"
    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  price_class = "PriceClass_100"

  viewer_certificate {
    acm_certificate_arn = aws_acm_certificate.roofradar_cert.arn
    ssl_support_method  = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
}


resource "aws_route53_zone" "roofradar" {
  name = "roofradar.xyz"
}

resource "aws_route53_record" "roofradar_root" {
  zone_id = aws_route53_zone.roofradar.zone_id
  name    = "roofradar.xyz"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.roofradar_cdn.domain_name
    zone_id                = aws_cloudfront_distribution.roofradar_cdn.hosted_zone_id
    evaluate_target_health = false
  }
}


resource "aws_acm_certificate" "api_cert" {
  domain_name       = "api.roofradar.xyz"
  validation_method = "DNS"
  lifecycle {
    create_before_destroy = true
  }
}





