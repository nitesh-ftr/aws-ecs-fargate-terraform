locals {
  suffix = "${var.env}-${var.app}"
}

resource "aws_ecs_cluster" "cluster" {
  name = "cluster-${local.suffix}"
}


resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs_task_execution_role-${local.suffix}"

  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = ""
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_policy" "ecs_logging_policy" {
  name        = "ecs_logging_policy-${local.suffix}"
  description = "Allows ECS tasks to send logs to CloudWatch"

  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:CreateLogGroup"
        ],
        Resource = "arn:aws:logs:*:*:*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_logging_policy_attachment" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = aws_iam_policy.ecs_logging_policy.arn
}


resource "aws_ecs_task_definition" "beam_task_def" {
  family                   = "${local.suffix}-task-def"
  network_mode             = "awsvpc"
  cpu                      = "2048"
  memory                   = "4096"
  requires_compatibilities = ["FARGATE"]
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name        = local.suffix
      image       = var.image
      essential   = true
      cpu         = 1024
      memory      = 2048
      environment = [
        {
          name = "key", value = "value"
        },
      ]

      portMappings = [
        {
          containerPort = var.app_port
          hostPort      = var.app_port
          protocol      = "tcp"
        },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options   = {
          "awslogs-group"         = var.logs_group
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = var.app
        }
      }
    }
  ])
}

resource "aws_ecs_service" "ecs_service" {
  name                 = "${local.suffix}-svc"
  cluster              = aws_ecs_cluster.cluster.id
  task_definition      = aws_ecs_task_definition.beam_task_def.arn
  launch_type          = "FARGATE"
  desired_count        = 1
  force_new_deployment = true

  network_configuration {
    subnets          = var.private_subnets_ids
    security_groups  = [aws_security_group.lb_sg.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.tg.arn
    container_name   = local.suffix
    container_port   = var.app_port
  }
}

# load balancer
resource "aws_lb" "lb" {
  name               = "lb-${local.suffix}"
  internal           = false
  subnets            = var.public_subnets_ids
  security_groups    = [aws_security_group.lb_sg.id]
  load_balancer_type = "application"
}

resource "aws_lb_target_group" "tg" {
  name        = "lb-tg-${local.suffix}"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
}

resource "aws_lb_listener" "tg_listner" {
  load_balancer_arn = aws_lb.lb.arn
  port              = "80"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}


resource "aws_security_group" "lb_sg" {
  vpc_id = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 0
    protocol  = "-1"
    to_port   = 0
    self      = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "lb_sg-${local.suffix}"
  }
}