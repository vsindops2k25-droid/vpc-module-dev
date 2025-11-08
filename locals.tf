locals {
  common_tags = {
    terraform = true
    environment = var.environment
    project_name = var.project_name
  }
  common_names_suffix = "${local.common_tags.project_name}-${local.common_tags.environment}"
  az_names = slice(data.aws_availability_zones.azs.names, 0, 2)
}
