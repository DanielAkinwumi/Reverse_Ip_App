resource "google_artifact_registry_repository" "repo" {
  provider    = google
  location    = var.region
  repository_id = var.repo_id
  description = var.description
  format      = "DOCKER"
}