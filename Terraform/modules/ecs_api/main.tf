resource "aws_ecs_cluster" "ecs_cluster_1" {
  name = "ecs_cluster_API"
}

resource "aws_cloudwatch_log_group" "ecs_api_logs" {
  name              = "/ecs/roofcatcher_api"
  retention_in_days = 3
}

resource "aws_iam_role_policy" "ecs_cloudwatch_logs_policy" {
  name = "AllowCloudWatchLogsAccess"
  role = aws_iam_role.ecs_task_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:CreateLogGroup"
        ],
        Resource = "arn:aws:logs:eu-west-3:195044943814:log-group:/ecs/roofcatcher_api*"
      }
    ]
  })
}


resource "aws_ecs_task_definition" "mytask" {
  family                   = "roofcatcher_api"
  cpu                      = "256"
  memory                   = "512"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_execution_role.arn

  runtime_platform {
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([
    {
      name      = "mycontainer"
      image     = "${var.repository_url}:latest"
      essential = true
      portMappings = [
        {
          containerPort = 80
          protocol      = "tcp"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/roofcatcher_api"
          "awslogs-region"        = "eu-west-3"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}




resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs_task_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_policy" "ecs_dynamodb_policy" {
  name        = "ecs-dynamodb-read-write-policy"
  description = "Permet à ECS Task d'accéder en lecture/écriture à DynamoDB"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:Query",
          "dynamodb:Scan",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:BatchWriteItem",
          "dynamodb:BatchGetItem"
        ]
        Resource = [var.arn_table_dynamo_final_users,var.arn_table_dynamo_pending_users]
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "ecs_task_execution_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy_attachment" "ecs_attach_dynamodb_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = aws_iam_policy.ecs_dynamodb_policy.arn
}


resource "aws_ecs_service" "myservice" {
  name            = "my-fargate-service"
  cluster         = aws_ecs_cluster.ecs_cluster_1.id
  task_definition = aws_ecs_task_definition.mytask.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.subnet_ids
    security_groups = var.security_group_ids
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "mycontainer"
    container_port   = 80
  }
  
  force_new_deployment = true

  depends_on = [aws_iam_role_policy_attachment.ecs_task_execution_policy]
}

resource "aws_iam_role_policy" "ecs_send_email" {
  name = "AllowSESSendEmail"
  role = aws_iam_role.ecs_task_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ],
        Resource = [
          "arn:aws:ses:eu-west-3:195044943814:identity/roofradar.xyz",
          "arn:aws:ses:eu-west-3:195044943814:identity/hamza.belabbes.vt2i@gmail.com"
        ]
      }
    ]
  })
}
