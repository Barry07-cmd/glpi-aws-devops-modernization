variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "container_port" {
  type    = number
  default = 8080
}

variable "db_port" {
  type    = number
  default = 3306
}