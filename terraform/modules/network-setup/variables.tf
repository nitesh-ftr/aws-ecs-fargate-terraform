variable "env" {
  default = "dev"
}
variable "app" {}
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}
variable "region" {
  default = "us-east-2"
}

variable "azs" {
  description = "availability zones"
  type        = list(string)
  default     = ["us-east-2a", "us-east-2b"]
}

variable "private_subnets" {
  description = "list of CIDR for private subnets"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24", "10.0.5.0/24"]
}

variable "public_subnets" {
  description = "list of CIDR for private subnets"
  type        = list(string)
  default     = ["10.0.4.0/24", "10.0.3.0/24"]
}

variable "database_subnets" {
  description = "list of CIDR for private subnets"
  type        = list(string)
  default     = [ "10.0.6.0/24", "10.0.7.0/24"]
}