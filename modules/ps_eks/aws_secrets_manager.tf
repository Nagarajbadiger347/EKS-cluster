resource "aws_secretsmanager_secret" "mulesoft_flex_gateway" {
  provider = aws.ops
  count    = var.mulesoft_flex_gateway_registration != "" ? 1 : 0

  name = "/ops/argocd/${var.scope}/${var.environment}/mulesoft_flex_gateway_registration"
}

resource "aws_secretsmanager_secret_version" "mulesoft_flex_gateway" {
  provider = aws.ops
  count    = var.mulesoft_flex_gateway_registration != "" ? 1 : 0

  secret_id     = aws_secretsmanager_secret.mulesoft_flex_gateway[0].id
  secret_string = var.mulesoft_flex_gateway_registration
}

resource "aws_secretsmanager_secret" "gitlab_agent_token" {
  provider = aws.ops
  count    = var.gitlab_agent_token != "" ? 1 : 0

  name = "/ops/argocd/${var.scope}/${var.environment}/${var.cluster_name}/gitlab_agent_token"
}

resource "aws_secretsmanager_secret_version" "gitlab_agent_token" {
  provider = aws.ops
  count    = var.gitlab_agent_token != "" ? 1 : 0

  secret_id     = aws_secretsmanager_secret.gitlab_agent_token[0].id
  secret_string = var.gitlab_agent_token
}
