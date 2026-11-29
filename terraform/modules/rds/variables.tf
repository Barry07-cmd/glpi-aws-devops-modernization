variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "db_name" {
  type    = string
  default = "glpi"
}

variable "instance_class" {
  type    = string
  default = "db.t4g.micro"
}