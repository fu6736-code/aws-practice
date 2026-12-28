
variable "region" {
  type = string
}

variable "project" {
  type = string
}

variable "env" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "subnets" {
  type = map(object({
    cidr = string
    az   = string
    tier = string
  }))
}

variable "enable_nat_gateway" {
  type    = bool
  default = false
}

variable "enable_s3_endpoint" {
  type    = bool
  default = true
}

variable "alb_port" {
  type = number
}

variable "app_port" {
  type = number
}

variable "db_port" {
  type = number
}
