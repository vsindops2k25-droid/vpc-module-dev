variable "cidr_block" {
  description = "The CIDR block for the VPC."
  type        = string
}

variable "project_name" {
  description = "The name of the project."
  type        = string
}
variable "environment" {
  description = "The deployment environment (e.g., dev, staging, prod)."
  type        = string
}
variable "vpc_tags" {
  description = "A map of custom tags to assign to the VPC."
  type        = map
  default     = {}
}

variable "igw_tags" {
  description = "A map of tags to assign to the Internet Gateway."
  type        = map
  default     = {}
}

variable "public_subnet_tags" {
  description = "A map of tags to assign to the public subnets."
  type        = map
  default     = {}
}
variable "public_subnet_cidrs" {
  description = "A list of CIDR blocks for the public subnets."
  type        = list
}

variable "private_subnet_tags" {
  description = "A map of tags to assign to the private subnets."
  type        = map
  default     = {}
}
variable "private_subnet_cidrs" {
  description = "A list of CIDR blocks for the private subnets."
  type        = list
}

variable "database_subnet_tags" {
  description = "A map of tags to assign to the database subnets."
  type        = map
  default     = {}
}

variable "database_subnet_cidrs" {
  description = "A list of CIDR blocks for the database subnets."
  type        = list
}

variable "is_peering_required" {
  description = "Boolean to indicate if VPC peering is required."
  type        = bool
  default     = true
}