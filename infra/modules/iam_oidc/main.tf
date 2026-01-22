data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    # Require the GitHub OIDC audience to be STS.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Lock to the main branch of the exact repo.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_owner}/${var.github_repo}:ref:refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "${var.tags["Project"]}-${var.tags["Environment"]}-gha-terraform"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = var.tags
}

data "aws_iam_policy_document" "terraform" {
  statement {
    sid = "TerraformCoreServices"

    actions = [
      "ec2:*",
      "elasticloadbalancing:*",
      "ecs:*",
      "cloudfront:*",
      "wafv2:*",
      "logs:*",
      "events:*",
      "sns:*"
    ]

    resources = ["*"]
  }

  statement {
    sid = "TerraformS3StateAndLogs"

    # Scope to the state and logs buckets only.
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation",
      "s3:GetBucketVersioning",
      "s3:PutBucketVersioning",
      "s3:GetBucketEncryption",
      "s3:PutBucketEncryption"
    ]

    resources = [
      var.state_bucket_arn,
      var.logs_bucket_arn
    ]
  }

  statement {
    sid = "TerraformS3StateAndLogsObjects"

    # Scope object access to state and logs content only.
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucketMultipartUploads",
      "s3:AbortMultipartUpload"
    ]

    resources = [
      "${var.state_bucket_arn}/*",
      "${var.logs_bucket_arn}/*"
    ]
  }

  statement {
    sid = "TerraformDynamoLockTable"

    # Lock table access is limited to the single state lock table.
    actions = [
      "dynamodb:DescribeTable",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:DeleteItem",
      "dynamodb:UpdateItem"
    ]

    resources = [var.lock_table_arn]
  }

  statement {
    sid = "TerraformIamLimited"

    # Allow Terraform to manage only IAM roles/policies needed for ECS.
    actions = [
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:GetRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:PutRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:TagRole",
      "iam:UntagRole"
    ]

    resources = ["*"]
  }

  statement {
    sid = "TerraformPassRoleEcsExec"

    # Restrict PassRole to the ECS task execution role for this project.
    actions   = ["iam:PassRole"]
    resources = [var.ecs_task_execution_role_arn]
  }
}

resource "aws_iam_role_policy" "terraform" {
  name   = "${var.tags["Project"]}-${var.tags["Environment"]}-gha-terraform"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.terraform.json
}
