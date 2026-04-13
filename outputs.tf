output "release_name" {
  description = "The Helm release name."
  value       = helm_release.traefik.name
}

output "release_namespace" {
  description = "The Kubernetes namespace the release was deployed into."
  value       = helm_release.traefik.namespace
}

output "release_status" {
  description = "The current Helm release status (e.g. deployed, failed)."
  value       = helm_release.traefik.status
}

output "release_revision" {
  description = "The current Helm release revision number."
  value       = helm_release.traefik.metadata[0].revision
}

output "chart_version" {
  description = "The deployed Helm chart version string."
  value       = helm_release.traefik.metadata[0].chart
}

output "app_version" {
  description = "The deployed Traefik application version."
  value       = helm_release.traefik.metadata[0].app_version
}

output "service_name" {
  description = "The Kubernetes Service name created by the chart. Use with a kubernetes_service data source or kubectl to retrieve the LoadBalancer IP/hostname."
  value       = "${helm_release.traefik.name}-traefik"
}

output "helm_values_rendered" {
  description = "The fully rendered Helm values YAML document passed to the chart. Useful for debugging unexpected Helm behaviour."
  value       = yamlencode(local.helm_values)
}
