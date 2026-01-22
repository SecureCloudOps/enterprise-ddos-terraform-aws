locals {
  name_prefix = "${substr(var.tags["Project"], 0, 12)}-${var.tags["Environment"]}"
}

resource "aws_security_group" "alb" {
  name        = "${var.tags["Project"]}-${var.tags["Environment"]}-alb-sg"
  description = "ALB security group"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.tags["Project"]}-${var.tags["Environment"]}-alb-sg"
  })
}

resource "aws_lb" "this" {
  name               = substr("${local.name_prefix}-alb", 0, 32)
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids
  depends_on         = [var.logs_bucket_policy_depends_on]

  access_logs {
    bucket  = var.logs_bucket_name
    prefix  = var.logs_prefix
    enabled = true
  }

  tags = merge(var.tags, {
    Name = "${var.tags["Project"]}-${var.tags["Environment"]}-alb"
  })
}

resource "aws_lb_target_group" "this" {
  name        = substr("${local.name_prefix}-tg", 0, 32)
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path                = var.health_check_path
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }

  tags = merge(var.tags, {
    Name = "${var.tags["Project"]}-${var.tags["Environment"]}-tg"
  })
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}
