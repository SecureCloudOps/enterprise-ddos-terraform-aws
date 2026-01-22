# ECS Fargate module

This module deploys a basic ECS Fargate service using the public image `nginxdemos/hello`.

## Health checks

The `nginxdemos/hello` image responds on `/` but does not include a `/health` endpoint. Set the ALB target group health check path to `/` when using this module.
