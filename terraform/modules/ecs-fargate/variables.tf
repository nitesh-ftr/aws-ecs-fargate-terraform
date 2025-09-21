variable "env" {
  default = "dev"
}
variable "app" {}

variable "region" {}

variable "vpc_id" {}

variable "image" { }
variable "public_subnets_ids" {}
variable "private_subnets_ids" {}

variable "logs_group" {}
variable "redis_url" {
  default = "test"
}

variable "app_port" {
  default = 5000
}