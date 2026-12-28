
variable "env" {
  type = string
}

variable "region" {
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
  type = bool
}

variable "enable_s3_endpoint" {
  type = bool
}
