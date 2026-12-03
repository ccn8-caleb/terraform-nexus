# Secrets and Secure Variables
#
# The secret's metadata comes from aws_secretsmanager_secret; its value only
# from aws_secretsmanager_secret_version. The secret is expected to hold a JSON
# object, e.g. {"username": "...", "password": "..."}.

data "aws_secretsmanager_secret" "secure" {
  arn = var.secrets_manager_arn
}

data "aws_secretsmanager_secret_version" "secure" {
  secret_id = data.aws_secretsmanager_secret.secure.id
}

locals {
  secrets = jsondecode(data.aws_secretsmanager_secret_version.secure.secret_string)
}

/*
Example reference to secrets in a resource:
    password = local.secrets["password"]
*/
