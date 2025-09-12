# Reverse_Ip_App
Reverse ip App
One-liner

I built a tiny web service that returns the caller’s IP address reversed and logs each request. I containerized it, pushed images to Google Artifact Registry, deployed it on GKE via Helm and managed everything with Argo CD (GitOps). The entire cloud infrastructure was provisioned with Terraform.

Cloud & Infrastructure (provisioned with Terraform)

Google Cloud Project: fbis-task

Region/Zone: Artifact Registry in europe-west3; GKE in europe-west3-b

Resources created with Terraform:

GKE cluster (node pools, RBAC basics)

Artifact Registry (Docker) repository

Service accounts and IAM bindings (especially for image pulling and CI pushes)

Networking bits required for LoadBalancer Services

IAM highlights: granted the node service account the artifactregistry.reader role so kubelet can pull images from GAR.

Application

Language/Stack: Python (Flask) served with Gunicorn.

Functionality: reads the client IP (respects X-Forwarded-For), reverses it, returns it, and stores each hit in a local SQLite database.

Containerization: Docker image based on a slim Python runtime.

Image Registry

Google Artifact Registry (GAR): europe-west3-docker.pkg.dev/fbis-task/ip-reverse/ip-reverse

Tagging strategy: push both latest and an immutable sha-<git-commit> tag per build for reproducibility and easy rollback.

CI/CD

Platform: GitHub Actions.

What it does: on push to main it authenticates to GCP, builds the container, pushes to GAR, and then updates the Helm values to pin the deployment to the new sha-… image tag (so Argo CD picks it up).

Auth: service account key in GitHub Secrets (noted that Workload Identity Federation is a good next improvement).

Deployment (GitOps)

Tooling: Helm chart for the app; Argo CD watches the repo and syncs changes.

Kubernetes objects: Deployment and a LoadBalancer Service.

Namespace: revers.

Argo CD usage: created an Application pointing at the chart path; used automated sync with self-healing and prune.

Monitoring & Alerting (installed and managed via Argo CD)

Stack: kube-prometheus-stack (Prometheus, Grafana, Alertmanager) + prometheus-blackbox-exporter.

Pattern: App-of-Apps—a root Argo CD Application that creates:

kube-prometheus-stack,

blackbox exporter,

my repo’s monitoring configs (Probe + PrometheusRule).

Probing: blackbox probes the internal service URL to confirm the app returns successfully.

Alert: fires if the probe fails for a sustained period.

Grafana: exposed via LoadBalancer; configured a default Prometheus datasource so dashboards work out of the box.

Key problems I solved (and how)

Invalid image tag to GAR (double “//”): ensured the project ID is always present in the image path and validated the composed repo string in CI.

ImagePullBackOff (403) from GAR: granted artifactregistry.reader to the GKE node service account; as a temporary workaround I also tested with an imagePullSecret.

Helm chart not rendering: fixed chart layout issues (correct Chart.yaml casing and templates/ folder) so Argo CD could render and sync.

Argo CD Sync button disabled: selected resources in the Sync dialog (e.g., “all”)—a simple UI nuance.

Prometheus Operator CRD errors (“annotations too long”, “no matches for kind …”): trimmed oversized annotations on existing CRDs and re-applied CRDs with server-side apply; enabled Argo’s replace behavior for smoother CRD upgrades.

Grafana “plugin error” on dashboards: configured a default Prometheus datasource via Helm values so panels have a working data source immediately.