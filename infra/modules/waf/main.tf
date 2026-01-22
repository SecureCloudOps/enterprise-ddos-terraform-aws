locals {
  managed_rules = [
    {
      name              = "AWSManagedRulesCommonRuleSet"
      priority          = 10
      metric_name       = "common"
      managed_rule_name = "AWSManagedRulesCommonRuleSet"
    },
    {
      name              = "AWSManagedRulesAmazonIpReputationList"
      priority          = 11
      metric_name       = "ip-reputation"
      managed_rule_name = "AWSManagedRulesAmazonIpReputationList"
    }
  ]
}

resource "aws_wafv2_ip_set" "allowlist_cloudfront" {
  count = length(var.ip_allowlist) > 0 ? 1 : 0

  name               = "${var.environment}-waf-allowlist-cloudfront"
  description        = "Allowed IPs"
  scope              = "CLOUDFRONT"
  ip_address_version = "IPV4"
  addresses          = var.ip_allowlist

  tags = var.tags
}

resource "aws_wafv2_ip_set" "allowlist_alb" {
  count = length(var.ip_allowlist) > 0 ? 1 : 0

  name               = "${var.environment}-waf-allowlist-alb"
  description        = "Allowed IPs"
  scope              = "REGIONAL"
  ip_address_version = "IPV4"
  addresses          = var.ip_allowlist

  tags = var.tags
}

resource "aws_wafv2_ip_set" "denylist_cloudfront" {
  count = length(var.ip_denylist) > 0 ? 1 : 0

  name               = "${var.environment}-waf-denylist-cloudfront"
  description        = "Denied IPs"
  scope              = "CLOUDFRONT"
  ip_address_version = "IPV4"
  addresses          = var.ip_denylist

  tags = var.tags
}

resource "aws_wafv2_ip_set" "denylist_alb" {
  count = length(var.ip_denylist) > 0 ? 1 : 0

  name               = "${var.environment}-waf-denylist-alb"
  description        = "Denied IPs"
  scope              = "REGIONAL"
  ip_address_version = "IPV4"
  addresses          = var.ip_denylist

  tags = var.tags
}

resource "aws_wafv2_web_acl" "cloudfront" {
  name  = "${var.environment}-cloudfront-web-acl"
  scope = "CLOUDFRONT"

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = length(var.ip_allowlist) > 0 ? [1] : []
    content {
      name     = "AllowListedIPs"
      priority = 0

      action {
        allow {}
      }

      statement {
        ip_set_reference_statement {
          arn = aws_wafv2_ip_set.allowlist_cloudfront[0].arn
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-allowlist-cloudfront"
        sampled_requests_enabled   = true
      }
    }
  }

  dynamic "rule" {
    for_each = length(var.ip_denylist) > 0 ? [1] : []
    content {
      name     = "DenyListedIPs"
      priority = 1

      action {
        block {}
      }

      statement {
        ip_set_reference_statement {
          arn = aws_wafv2_ip_set.denylist_cloudfront[0].arn
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-denylist-cloudfront"
        sampled_requests_enabled   = true
      }
    }
  }

  rule {
    name     = "GeoAllowOnly"
    priority = 2

    action {
      block {}
    }

    statement {
      not_statement {
        statement {
          geo_match_statement {
            country_codes = var.allowed_countries
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.environment}-geo-block-cloudfront"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "RateLimit"
    priority = 3

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = var.rate_limit
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.environment}-rate-limit-cloudfront"
      sampled_requests_enabled   = true
    }
  }

  dynamic "rule" {
    for_each = local.managed_rules
    content {
      name     = rule.value.name
      priority = rule.value.priority

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.managed_rule_name
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-${rule.value.metric_name}-cloudfront"
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.environment}-cloudfront-web-acl"
    sampled_requests_enabled   = true
  }

  tags = var.tags
}

resource "aws_wafv2_web_acl" "alb" {
  name  = "${var.environment}-alb-web-acl"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = length(var.ip_allowlist) > 0 ? [1] : []
    content {
      name     = "AllowListedIPs"
      priority = 0

      action {
        allow {}
      }

      statement {
        ip_set_reference_statement {
          arn = aws_wafv2_ip_set.allowlist_alb[0].arn
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-allowlist-alb"
        sampled_requests_enabled   = true
      }
    }
  }

  dynamic "rule" {
    for_each = length(var.ip_denylist) > 0 ? [1] : []
    content {
      name     = "DenyListedIPs"
      priority = 1

      action {
        block {}
      }

      statement {
        ip_set_reference_statement {
          arn = aws_wafv2_ip_set.denylist_alb[0].arn
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-denylist-alb"
        sampled_requests_enabled   = true
      }
    }
  }

  rule {
    name     = "GeoAllowOnly"
    priority = 2

    action {
      block {}
    }

    statement {
      not_statement {
        statement {
          geo_match_statement {
            country_codes = var.allowed_countries
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.environment}-geo-block-alb"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "RateLimit"
    priority = 3

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = var.rate_limit
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.environment}-rate-limit-alb"
      sampled_requests_enabled   = true
    }
  }

  dynamic "rule" {
    for_each = local.managed_rules
    content {
      name     = rule.value.name
      priority = rule.value.priority

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.managed_rule_name
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-${rule.value.metric_name}-alb"
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.environment}-alb-web-acl"
    sampled_requests_enabled   = true
  }

  tags = var.tags
}
