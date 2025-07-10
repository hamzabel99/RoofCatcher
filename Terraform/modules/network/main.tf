provider "aws" {
  alias  = "eu_west_3"
  region = "eu-west-3"
}

# If you need certificates in us-east-1 for CloudFront, add this provider
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

resource "aws_vpc" "my_vpc" {
  provider   = aws.eu_west_3
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public_subnet_1" {
  provider                = aws.eu_west_3
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "eu-west-3a"
}

resource "aws_subnet" "public_subnet_2" {
  provider                = aws.eu_west_3
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "eu-west-3b"
}

resource "aws_security_group" "ecs_sg" {
  provider    = aws.eu_west_3
  name        = "ecs-sg"
  description = "Security group pour ECS Fargate"
  vpc_id      = aws_vpc.my_vpc.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb_target_group" "my_target_group" {
  provider    = aws.eu_west_3
  name        = "my-target-group"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.my_vpc.id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/"
    matcher             = "200"
  }
}

resource "aws_lb" "my_alb" {
  provider           = aws.eu_west_3
  name               = "roofradar-lb"
  load_balancer_type = "application"
  subnets            = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]
  security_groups    = [aws_security_group.ecs_sg.id]
  enable_deletion_protection = false
}

resource "aws_lb_listener" "front_end" {
  provider          = aws.eu_west_3
  load_balancer_arn = aws_lb.my_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.my_target_group.arn
  }
}

resource "aws_internet_gateway" "igw" {
  provider = aws.eu_west_3
  vpc_id   = aws_vpc.my_vpc.id
}

resource "aws_route_table" "public_rt" {
  provider = aws.eu_west_3
  vpc_id   = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public_rt_assoc_1" {
  provider       = aws.eu_west_3
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_rt_assoc_2" {
  provider       = aws.eu_west_3
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_rt.id
}

# ACM Certificate - must be in the same region as the load balancer
resource "aws_acm_certificate" "api_cert" {
  provider          = aws.eu_west_3
  domain_name       = "api.roofradar.xyz"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_route53_zone" "root_zone" {
  provider     = aws.eu_west_3
  name         = "roofradar.xyz."
  private_zone = false
}

resource "aws_route53_record" "api_cert_validation" {
  provider = aws.eu_west_3
  for_each = {
    for dvo in aws_acm_certificate.api_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }

  zone_id = data.aws_route53_zone.root_zone.zone_id
  name    = each.value.name
  type    = each.value.type
  records = [each.value.record]
  ttl     = 60
}

resource "aws_acm_certificate_validation" "api_cert_validated" {
  provider                = aws.eu_west_3
  certificate_arn         = aws_acm_certificate.api_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.api_cert_validation : record.fqdn]
}

resource "aws_lb_listener" "https" {
  provider          = aws.eu_west_3
  load_balancer_arn = aws_lb.my_alb.arn
  port              = 443
  protocol          = "HTTPS"

  ssl_policy      = "ELBSecurityPolicy-TLS-1-2-2017-01"
  certificate_arn = aws_acm_certificate_validation.api_cert_validated.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.my_target_group.arn
  }
}

resource "aws_route53_record" "api_dns" {
  provider = aws.eu_west_3
  zone_id  = data.aws_route53_zone.root_zone.zone_id
  name     = "api.roofradar.xyz"
  type     = "A"

  alias {
    name                   = aws_lb.my_alb.dns_name
    zone_id                = aws_lb.my_alb.zone_id
    evaluate_target_health = false
  }
}