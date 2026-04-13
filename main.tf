resource "helm_release" "traefik" {
  name             = var.release_name
  repository       = "https://traefik.github.io/charts"
  chart            = "traefik"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = var.create_namespace

  atomic          = var.atomic
  cleanup_on_fail = var.cleanup_on_fail
  timeout         = var.timeout
  wait            = var.wait

  # Merge order: structured typed variables first, then extra_values last.
  # extra_values wins on any key conflict, making it a full override escape hatch.
  values = compact([
    yamlencode(local.helm_values),
    length(var.extra_values) > 0 ? var.extra_values : null,
  ])
}
