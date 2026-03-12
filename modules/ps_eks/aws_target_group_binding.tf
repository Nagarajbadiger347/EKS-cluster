/* -------------------------------------------------------------------------- */
/*                          EXTERNAL APP TARGET GROUP                         */
/* -------------------------------------------------------------------------- */

resource "aws_lb_target_group" "external_app_target_group" {
  count                = var.external_app_target_group.enabled ? 1 : 0
  name                 = "e${local.short_environment}-ingress-${local.cluster_name_no_prefix}"
  port                 = 80
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = local.vpc_id
  deregistration_delay = 300

  health_check {
    interval            = 10
    protocol            = "HTTP"
    path                = "/healthz"
    matcher             = "200"
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

moved {
  from = aws_lb_target_group.external_target_group
  to   = aws_lb_target_group.external_app_target_group
}

resource "aws_lb_listener_rule" "external_app_target_group_default" {
  count        = var.external_app_target_group.enabled && var.external_app_target_group.deploy_dummy_rule ? 1 : 0
  listener_arn = local.runlevels.alb_listener_app_external_443_arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.external_app_target_group[0].arn
  }

  condition {
    host_header {
      values = ["no-route.cloudengineering.io"]
    }
  }
}

/* -------------------------------------------------------------------------- */
/*                       EXTERNAL SUBDOMAIN TARGET GROUP                      */
/* -------------------------------------------------------------------------- */

resource "aws_lb_target_group" "external_subdomain_target_group" {
  count                = var.external_subdomain_target_group.enabled ? 1 : 0
  name                 = "e${local.short_environment}-subdomain-ingress-${local.cluster_name_no_prefix}"
  port                 = 80
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = local.vpc_id
  deregistration_delay = 300

  health_check {
    interval            = 10
    protocol            = "HTTP"
    path                = "/healthz"
    matcher             = "200"
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener_rule" "external_subdomain_target_group_default" {
  count        = var.external_subdomain_target_group.enabled && var.external_subdomain_target_group.deploy_dummy_rule ? 1 : 0
  listener_arn = local.runlevels.alb_listener_subdomain_external_443_arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.external_subdomain_target_group[0].arn
  }

  condition {
    host_header {
      values = ["no-route.cloudengineering.io"]
    }
  }
}

/* -------------------------------------------------------------------------- */
/*                          EXTERNAL WWW TARGET GROUP                         */
/* -------------------------------------------------------------------------- */

resource "aws_lb_target_group" "external_www_target_group" {
  count                = var.external_www_target_group.enabled ? 1 : 0
  name                 = "e${local.short_environment}-www-ingress-${local.cluster_name_no_prefix}"
  port                 = 80
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = local.vpc_id
  deregistration_delay = 300

  health_check {
    interval            = 10
    protocol            = "HTTP"
    path                = "/healthz"
    matcher             = "200"
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener_rule" "external_www_target_group_default" {
  count        = var.external_www_target_group.enabled && var.external_www_target_group.deploy_dummy_rule ? 1 : 0
  listener_arn = local.runlevels.alb_listener_www_external_443_arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.external_www_target_group[0].arn
  }

  condition {
    host_header {
      values = ["no-route.cloudengineering.io"]
    }
  }
}

/* -------------------------------------------------------------------------- */
/*                          INTERNAL APP TARGET GROUP                         */
/* -------------------------------------------------------------------------- */

resource "aws_lb_target_group" "internal_app_target_group" {
  count                = var.internal_app_target_group.enabled ? 1 : 0
  name                 = "i${local.short_environment}-ingress-${local.cluster_name_no_prefix}"
  port                 = 80
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = local.vpc_id
  deregistration_delay = 300

  health_check {
    interval            = 10
    protocol            = "HTTP"
    path                = "/healthz"
    matcher             = "200"
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

moved {
  from = aws_lb_target_group.internal_target_group
  to   = aws_lb_target_group.internal_app_target_group
}

resource "aws_lb_listener_rule" "internal_app_target_group_default" {
  count        = var.internal_app_target_group.enabled && var.internal_app_target_group.deploy_dummy_rule ? 1 : 0
  listener_arn = local.runlevels.alb_listener_internal_443_arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.internal_app_target_group[0].arn
  }

  condition {
    host_header {
      values = ["no-route.cloudengineering.io"]
    }
  }
}
