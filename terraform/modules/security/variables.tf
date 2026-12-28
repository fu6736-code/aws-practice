
variable "env" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = map(string)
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
