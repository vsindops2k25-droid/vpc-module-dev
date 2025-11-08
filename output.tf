output "vpc_id" {
  description = "The ID of the VPC will be stored in the output variable named vpc_id."
  value       = aws_vpc.main.id
}

output "azs" {
  description = "A list of Availability Zones used for the public subnets."
  value       = local.az_names
}

output "public_subnet_ids" {
    value      = aws_subnet.public[*].id
}

output "private_subnet_ids" {
    value      = aws_subnet.private[*].id
}

output "database_subnet_ids" {
    value      = aws_subnet.database[*].id
}