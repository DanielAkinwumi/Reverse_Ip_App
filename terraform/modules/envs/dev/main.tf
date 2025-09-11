locals {
  cluster_name     = "ip-reverse-cluster"
  vpc_name         = "ip-reverse-vpc"
  subnet_name      = "ip-reverse-subnet"
  subnet_cidr      = "10.10.0.0/20"
  pods_range_name  = "gke-pods"
  pods_cidr        = "10.20.0.0/16"
  svcs_range_name  = "gke-services"
  svcs_cidr        = "10.40.0.0/20"
}

module "network" {
  source          = "../../networks"
  region          = var.region
  vpc_name        = local.vpc_name
  subnet_name     = local.subnet_name
  subnet_cidr     = local.subnet_cidr
  pods_range_name = local.pods_range_name
  pods_cidr       = local.pods_cidr
  svcs_range_name = local.svcs_range_name
  svcs_cidr       = local.svcs_cidr
}

module "gke" {
  source            = "../../networks/gke"
  project_id        = var.project_id
  location          = var.zone          # use region if you prefer a regional cluster
  cluster_name      = local.cluster_name
  release_channel   = "REGULAR"
  network_self_link = module.network.network_self_link
  subnet_self_link  = module.network.subnet_self_link
  pods_range_name   = module.network.pods_range_name
  svcs_range_name   = module.network.svcs_range_name
  node_count        = 2
  machine_type      = "e2-standard-2"
}
module "gar" {
  source      = "../../artifact-registry"
  region      = var.region
  repo_id     = "ip-reverse"        # change if you prefer
  description = "Docker repo for ip-reverse images"
}


output "cluster_name" { value = module.gke.cluster_name }
output "location"     { value = module.gke.location }
