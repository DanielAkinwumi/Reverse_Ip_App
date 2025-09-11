output "network_self_link"   { value = google_compute_network.vpc.self_link }
output "subnet_self_link"    { value = google_compute_subnetwork.subnet.self_link }
output "pods_range_name"     { value = var.pods_range_name }
output "svcs_range_name"     { value = var.svcs_range_name }
