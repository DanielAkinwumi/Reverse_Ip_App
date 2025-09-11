variable "project_id" {
  type    = string
  default = "fbis-task"
}

variable "location" {
  type    = string
  default = "europe-west3"

}

variable "cluster_name" {
  type = string
}

variable "release_channel" {
  type    = string
  default = "REGULAR"
}

variable "network_self_link" {
  type = string
}

variable "subnet_self_link" {
  type = string
}

variable "pods_range_name" {
  type = string
}

variable "svcs_range_name" {
  type = string
}

variable "node_count" {
  type    = number
  default = 2
}

variable "machine_type" {
  type    = string
  default = "e2-standard"
}