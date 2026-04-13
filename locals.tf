locals {
  # Assembles the complete Helm values document from typed Terraform variables.
  # Key names use the camelCase conventions of the Traefik chart values.yaml.
  # This map is yamlencode'd in main.tf and passed as the primary values document.
  # The extra_values string variable is appended last and wins on any conflicts.

  helm_values = {
    image        = var.image
    commonLabels = var.common_labels

    deployment = {
      enabled                       = var.deployment.enabled
      kind                          = var.deployment.kind
      replicas                      = var.deployment.replicas
      revisionHistoryLimit          = var.deployment.revisionHistoryLimit
      terminationGracePeriodSeconds = var.deployment.terminationGracePeriodSeconds
      minReadySeconds               = var.deployment.minReadySeconds
      healthchecksPort              = var.deployment.healthchecksPort
      healthchecksHost              = var.deployment.healthchecksHost
      healthchecksScheme            = var.deployment.healthchecksScheme
      readinessPath                 = var.deployment.readinessPath
      livenessPath                  = var.deployment.livenessPath
      annotations                   = var.deployment.annotations
      labels                        = var.deployment.labels
      podAnnotations                = var.deployment.podAnnotations
      podLabels                     = var.deployment.podLabels
      additionalContainers          = var.deployment.additionalContainers
      additionalVolumes             = var.deployment.additionalVolumes
      initContainers                = var.deployment.initContainers
      shareProcessNamespace         = var.deployment.shareProcessNamespace
      hostUsers                     = var.deployment.hostUsers
      dnsPolicy                     = var.deployment.dnsPolicy
      dnsConfig                     = var.deployment.dnsConfig
      hostAliases                   = var.deployment.hostAliases
      imagePullSecrets              = var.deployment.imagePullSecrets
      lifecycle                     = var.deployment.lifecycle
      runtimeClassName              = var.deployment.runtimeClassName
      goMemLimitPercentage          = var.deployment.goMemLimitPercentage
    }

    podDisruptionBudget = {
      enabled        = var.pod_disruption_budget.enabled
      maxUnavailable = var.pod_disruption_budget.maxUnavailable
      minAvailable   = var.pod_disruption_budget.minAvailable
    }

    ingressClass = {
      enabled        = var.ingress_class.enabled
      isDefaultClass = var.ingress_class.isDefaultClass
      name           = var.ingress_class.name
    }

    core = {
      defaultRuleSyntax = var.core.defaultRuleSyntax
    }

    experimental = {
      abortOnPluginFailure = var.experimental.abortOnPluginFailure
      fastProxy            = var.experimental.fastProxy
      kubernetesGateway    = var.experimental.kubernetesGateway
      plugins              = var.experimental.plugins
      localPlugins         = var.experimental.localPlugins
      otlpLogs             = var.experimental.otlpLogs
      knative              = var.experimental.knative
    }

    gateway = {
      enabled        = var.gateway.enabled
      name           = var.gateway.name
      namespace      = var.gateway.namespace
      annotations    = var.gateway.annotations
      infrastructure = var.gateway.infrastructure
      defaultScope   = var.gateway.defaultScope
      listeners      = var.gateway.listeners
    }

    gatewayClass = {
      enabled = var.gateway_class.enabled
      name    = var.gateway_class.name
      labels  = var.gateway_class.labels
    }

    api = {
      dashboard     = var.api.dashboard
      dashboardName = var.api.dashboardName
      insecure      = var.api.insecure
      debug         = var.api.debug
      basePath      = var.api.basePath
    }

    ingressRoute = {
      dashboard   = var.ingress_route.dashboard
      healthcheck = var.ingress_route.healthcheck
    }

    updateStrategy = {
      type          = var.update_strategy.type
      rollingUpdate = var.update_strategy.rollingUpdate
    }

    readinessProbe = var.readiness_probe
    livenessProbe  = var.liveness_probe
    startupProbe   = var.startup_probe

    providers = {
      kubernetesCRD          = var.providers.kubernetesCRD
      kubernetesIngress      = var.providers.kubernetesIngress
      kubernetesGateway      = var.providers.kubernetesGateway
      file                   = var.providers.file
      kubernetesIngressNginx = var.providers.kubernetesIngressNginx
      knative                = var.providers.knative
    }

    volumes                = var.volumes
    additionalVolumeMounts = var.additional_volume_mounts

    logs    = var.logs
    metrics = var.metrics
    ocsp    = var.ocsp
    tracing = var.tracing

    global = {
      checkNewVersion        = var.global.checkNewVersion
      sendAnonymousUsage     = var.global.sendAnonymousUsage
      notAppendXForwardedFor = var.global.notAppendXForwardedFor
      azure                  = var.global.azure
    }

    additionalArguments = var.additional_arguments
    env                 = var.env
    envFrom             = var.env_from

    ports = var.ports

    tlsOptions = var.tls_options
    tlsStore   = var.tls_store

    service = {
      enabled                  = var.service.enabled
      single                   = var.service.single
      type                     = var.service.type
      annotations              = var.service.annotations
      annotationsTCP           = var.service.annotationsTCP
      annotationsUDP           = var.service.annotationsUDP
      labels                   = var.service.labels
      spec                     = var.service.spec
      loadBalancerSourceRanges = var.service.loadBalancerSourceRanges
      externalIPs              = var.service.externalIPs
      additionalServices       = var.service.additionalServices
    }

    autoscaling = {
      enabled     = var.autoscaling.enabled
      minReplicas = var.autoscaling.minReplicas
      maxReplicas = var.autoscaling.maxReplicas
      metrics     = var.autoscaling.metrics
      behavior    = var.autoscaling.behavior
    }

    persistence = {
      enabled       = var.persistence.enabled
      name          = var.persistence.name
      existingClaim = var.persistence.existingClaim
      accessMode    = var.persistence.accessMode
      size          = var.persistence.size
      storageClass  = var.persistence.storageClass
      volumeName    = var.persistence.volumeName
      path          = var.persistence.path
      annotations   = var.persistence.annotations
      subPath       = var.persistence.subPath
    }

    certificatesResolvers = var.certificates_resolvers
    hostNetwork           = var.host_network

    rbac = {
      enabled     = var.rbac.enabled
      namespaced  = var.rbac.namespaced
      aggregateTo = var.rbac.aggregateTo
    }

    podSecurityPolicy = {
      enabled = var.pod_security_policy.enabled
    }

    serviceAccount            = var.service_account
    serviceAccountAnnotations = var.service_account_annotations

    resources                 = var.resources
    affinity                  = var.affinity
    nodeSelector              = var.node_selector
    tolerations               = var.tolerations
    topologySpreadConstraints = var.topology_spread_constraints
    priorityClassName         = var.priority_class_name

    securityContext    = var.security_context
    podSecurityContext = var.pod_security_context

    extraObjects          = var.extra_objects
    namespaceOverride     = var.namespace_override
    instanceLabelOverride = var.instance_label_override
    versionOverride       = var.version_override
    nameOverride          = var.name_override
    fullnameOverride      = var.fullname_override

    hub = var.hub
  }
}
