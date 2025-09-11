variable "region" {
  type    = string
  default = "europe-west3"
}

variable "vpc_name" {
  type = string
}

variable "subnet_name" {
  type = string
}

variable "subnet_cidr" {
  type = string
}

variable "pods_range_name" {
  type = string
}

variable "pods_cidr" {
  type = string
}

variable "svcs_range_name" {
  type = string
}

variable "svcs_cidr" {
  type = string
}
