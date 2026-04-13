# =============================================================================
# MODULE META-VARIABLES (not Helm chart values)
# =============================================================================

variable "release_name" {
  description = "Helm release name."
  type        = string
  default     = "traefik"
}

variable "namespace" {
  description = "Kubernetes namespace to deploy Traefik into."
  type        = string
  default     = "traefik"
}

variable "create_namespace" {
  description = "Create the namespace if it does not exist."
  type        = bool
  default     = true
}

variable "chart_version" {
  description = "Traefik Helm chart version to deploy."
  type        = string
  default     = "39.0.5"
}

variable "atomic" {
  description = "If true, installation process purges the chart on failure."
  type        = bool
  default     = false
}

variable "cleanup_on_fail" {
  description = "Allow deletion of new resources created during an upgrade when the upgrade fails."
  type        = bool
  default     = false
}

variable "timeout" {
  description = "Time in seconds to wait for Helm operations to complete."
  type        = number
  default     = 300
}

variable "wait" {
  description = "Wait until all resources are in a ready state before marking the release as successful."
  type        = bool
  default     = true
}

variable "extra_values" {
  description = "Raw YAML string of additional Helm values merged last (wins over all typed variables). Use for chart settings not exposed as variables, additional entrypoints, or Hub enterprise config."
  type        = string
  default     = ""
}

# =============================================================================
# CHART VALUES — image
# =============================================================================

variable "image" {
  description = "Traefik container image configuration."
  type = object({
    registry   = optional(string, "docker.io")
    repository = optional(string, "traefik")
    tag        = optional(string, null)
    pullPolicy = optional(string, "IfNotPresent")
  })
  default = {}
}

variable "common_labels" {
  description = "Additional labels added to all Kubernetes resources created by the chart."
  type        = map(string)
  default     = {}
}

# =============================================================================
# CHART VALUES — deployment
# =============================================================================

variable "deployment" {
  description = "Deployment (or DaemonSet) configuration for the Traefik pod."
  type = object({
    enabled                       = optional(bool, true)
    kind                          = optional(string, "Deployment")
    replicas                      = optional(number, 1)
    revisionHistoryLimit          = optional(number, null)
    terminationGracePeriodSeconds = optional(number, 60)
    minReadySeconds               = optional(number, 0)
    healthchecksPort              = optional(number, null)
    healthchecksHost              = optional(string, "")
    healthchecksScheme            = optional(string, null)
    readinessPath                 = optional(string, "")
    livenessPath                  = optional(string, "")
    annotations                   = optional(map(string), {})
    labels                        = optional(map(string), {})
    podAnnotations                = optional(map(string), {})
    podLabels                     = optional(map(string), {})
    additionalContainers          = optional(list(any), [])
    additionalVolumes             = optional(list(any), [])
    initContainers                = optional(list(any), [])
    shareProcessNamespace         = optional(bool, false)
    hostUsers                     = optional(bool, null)
    dnsPolicy                     = optional(string, "")
    dnsConfig                     = optional(map(any), {})
    hostAliases                   = optional(list(any), [])
    imagePullSecrets              = optional(list(any), [])
    lifecycle                     = optional(map(any), {})
    runtimeClassName              = optional(string, "")
    goMemLimitPercentage          = optional(number, 0.9)
  })
  default = {}
}

# =============================================================================
# CHART VALUES — podDisruptionBudget
# =============================================================================

variable "pod_disruption_budget" {
  description = "Pod Disruption Budget configuration."
  type = object({
    enabled        = optional(bool, false)
    maxUnavailable = optional(string, null)
    minAvailable   = optional(string, null)
  })
  default = {}
}

# =============================================================================
# CHART VALUES — ingressClass
# =============================================================================

variable "ingress_class" {
  description = "IngressClass resource configuration. Consider setting enabled=false when using Gateway API exclusively."
  type = object({
    enabled        = optional(bool, true)
    isDefaultClass = optional(bool, true)
    name           = optional(string, "")
  })
  default = {}
}

# =============================================================================
# CHART VALUES — core
# =============================================================================

variable "core" {
  description = "Core Traefik settings."
  type = object({
    defaultRuleSyntax = optional(string, "")
  })
  default = {}
}

# =============================================================================
# CHART VALUES — experimental
# NOTE: kubernetesGateway.enabled defaults to true for Gateway API mode
#       (chart default is false)
# =============================================================================

variable "experimental" {
  description = "Experimental Traefik features. kubernetesGateway.enabled is set to true (Gateway API default; chart default is false)."
  type = object({
    abortOnPluginFailure = optional(bool, false)
    fastProxy = optional(object({
      enabled = optional(bool, false)
      debug   = optional(bool, false)
    }), {})
    kubernetesGateway = optional(object({
      enabled = optional(bool, true)
    }), {})
    plugins      = optional(map(any), {})
    localPlugins = optional(map(any), {})
    otlpLogs     = optional(bool, false)
    knative      = optional(bool, false)
  })
  default = {}
}

# =============================================================================
# CHART VALUES — gateway
# =============================================================================

variable "gateway" {
  description = "Kubernetes Gateway resource configuration. Enabled by default for Gateway API mode."
  type = object({
    enabled        = optional(bool, true)
    name           = optional(string, "")
    namespace      = optional(string, "")
    annotations    = optional(map(string), {})
    infrastructure = optional(map(any), {})
    defaultScope   = optional(string, null)
    listeners = optional(object({
      web = optional(object({
        port            = optional(number, 8000)
        hostname        = optional(string, "")
        protocol        = optional(string, "HTTP")
        namespacePolicy = optional(any, null)
      }), {})
      websecure = optional(object({
        port            = optional(number, 8443)
        hostname        = optional(string, "")
        protocol        = optional(string, "HTTPS")
        namespacePolicy = optional(any, null)
        certificateRefs = optional(list(any), null)
        mode            = optional(string, null)
      }), null)
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — gatewayClass
# =============================================================================

variable "gateway_class" {
  description = "GatewayClass resource configuration."
  type = object({
    enabled = optional(bool, true)
    name    = optional(string, "")
    labels  = optional(map(string), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — api
# =============================================================================

variable "api" {
  description = "Traefik API and dashboard configuration."
  type = object({
    dashboard     = optional(bool, true)
    dashboardName = optional(string, null)
    insecure      = optional(bool, null)
    debug         = optional(bool, null)
    basePath      = optional(string, "")
  })
  default = {}
}

# =============================================================================
# CHART VALUES — ingressRoute
# NOTE: Disabled by default; use HTTPRoute resources with Gateway API instead.
# =============================================================================

variable "ingress_route" {
  description = "IngressRoute resources for dashboard and healthcheck. Disabled by default — use HTTPRoute with Gateway API instead."
  type = object({
    dashboard = optional(object({
      enabled     = optional(bool, false)
      annotations = optional(map(string), {})
      labels      = optional(map(string), {})
      matchRule   = optional(string, "PathPrefix(`/dashboard`) || PathPrefix(`/api`)")
      entryPoints = optional(list(string), ["traefik"])
      middlewares = optional(list(any), [])
      tls         = optional(map(any), {})
    }), {})
    healthcheck = optional(object({
      enabled     = optional(bool, false)
      annotations = optional(map(string), {})
      labels      = optional(map(string), {})
      matchRule   = optional(string, "PathPrefix(`/ping`)")
      entryPoints = optional(list(string), ["traefik"])
      middlewares = optional(list(any), [])
      tls         = optional(map(any), {})
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — updateStrategy
# =============================================================================

variable "update_strategy" {
  description = "Rolling update strategy for the Deployment or DaemonSet."
  type = object({
    type = optional(string, "RollingUpdate")
    rollingUpdate = optional(object({
      maxUnavailable = optional(any, 0)
      maxSurge       = optional(any, 1)
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — probes
# =============================================================================

variable "readiness_probe" {
  description = "Readiness probe configuration for the Traefik container."
  type = object({
    failureThreshold    = optional(number, 1)
    initialDelaySeconds = optional(number, 2)
    periodSeconds       = optional(number, 10)
    successThreshold    = optional(number, 1)
    timeoutSeconds      = optional(number, 2)
  })
  default = {}
}

variable "liveness_probe" {
  description = "Liveness probe configuration for the Traefik container."
  type = object({
    failureThreshold    = optional(number, 3)
    initialDelaySeconds = optional(number, 2)
    periodSeconds       = optional(number, 10)
    successThreshold    = optional(number, 1)
    timeoutSeconds      = optional(number, 2)
  })
  default = {}
}

variable "startup_probe" {
  description = "Startup probe configuration. Empty map disables the probe."
  type        = map(any)
  default     = {}
}

# =============================================================================
# CHART VALUES — providers
# NOTE: Gateway API defaults differ from chart defaults:
#   - kubernetesGateway.enabled = true  (chart default: false)
#   - kubernetesIngress.enabled = false (chart default: true)
# =============================================================================

variable "providers" {
  description = "Traefik provider configuration. Defaults are set for Gateway API mode: kubernetesGateway enabled, kubernetesIngress disabled."
  type = object({
    kubernetesCRD = optional(object({
      enabled                   = optional(bool, true)
      allowCrossNamespace       = optional(bool, false)
      allowExternalNameServices = optional(bool, false)
      allowEmptyServices        = optional(bool, true)
      ingressClass              = optional(string, "")
      labelSelector             = optional(string, "")
      namespaces                = optional(list(string), [])
      nativeLBByDefault         = optional(bool, false)
    }), {})

    kubernetesIngress = optional(object({
      enabled                   = optional(bool, false)
      allowExternalNameServices = optional(bool, false)
      allowEmptyServices        = optional(bool, true)
      disableIngressClassLookup = optional(bool, false)
      ingressClass              = optional(string, null)
      labelSelector             = optional(string, null)
      namespaces                = optional(list(string), [])
      publishedService = optional(object({
        enabled      = optional(bool, true)
        pathOverride = optional(string, "")
      }), {})
      nativeLBByDefault    = optional(bool, false)
      strictPrefixMatching = optional(bool, false)
    }), {})

    kubernetesGateway = optional(object({
      enabled             = optional(bool, true)
      experimentalChannel = optional(bool, false)
      namespaces          = optional(list(string), [])
      labelSelector       = optional(string, "")
      nativeLBByDefault   = optional(bool, false)
      statusAddress = optional(object({
        ip       = optional(string, "")
        hostname = optional(string, "")
        service = optional(object({
          enabled   = optional(bool, true)
          name      = optional(string, "")
          namespace = optional(string, "")
        }), {})
      }), {})
    }), {})

    file = optional(object({
      enabled = optional(bool, false)
      watch   = optional(bool, true)
      content = optional(string, "")
    }), {})

    kubernetesIngressNginx = optional(object({
      enabled                  = optional(bool, false)
      controllerClass          = optional(string, "k8s.io/ingress-nginx")
      ingressClass             = optional(string, "nginx")
      ingressClassByName       = optional(bool, false)
      watchIngressWithoutClass = optional(bool, false)
      watchNamespace           = optional(string, "")
      watchNamespaceSelector   = optional(string, "")
      publishService = optional(object({
        enabled      = optional(bool, false)
        pathOverride = optional(string, "")
      }), {})
      publishStatusAddress   = optional(string, "")
      defaultBackendService  = optional(string, "")
      disableSvcExternalName = optional(bool, false)
      throttleDuration       = optional(string, "")
      certAuthFilePath       = optional(string, "")
      endpoint               = optional(string, "")
      token                  = optional(string, "")
    }), {})

    knative = optional(object({
      enabled       = optional(bool, false)
      namespaces    = optional(list(string), [])
      labelSelector = optional(string, "")
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — volumes
# =============================================================================

variable "volumes" {
  description = "Volumes to mount into the Traefik pod."
  type        = list(any)
  default     = []
}

variable "additional_volume_mounts" {
  description = "Additional volumeMounts for the Traefik container."
  type        = list(any)
  default     = []
}

# =============================================================================
# CHART VALUES — logs
# =============================================================================

variable "logs" {
  description = "Logging configuration for general Traefik logs and access logs, including optional OTLP export."
  type = object({
    general = optional(object({
      format   = optional(string, null)
      level    = optional(string, "INFO")
      filePath = optional(string, "")
      noColor  = optional(bool, false)
      otlp = optional(object({
        enabled     = optional(bool, false)
        serviceName = optional(string, null)
        http = optional(object({
          enabled  = optional(bool, false)
          endpoint = optional(string, "")
          headers  = optional(map(string), {})
          tls = optional(object({
            ca                 = optional(string, "")
            cert               = optional(string, "")
            key                = optional(string, "")
            insecureSkipVerify = optional(bool, null)
          }), {})
        }), {})
        grpc = optional(object({
          enabled  = optional(bool, false)
          endpoint = optional(string, "")
          insecure = optional(bool, false)
          tls = optional(object({
            ca                 = optional(string, "")
            cert               = optional(string, "")
            key                = optional(string, "")
            insecureSkipVerify = optional(bool, null)
          }), {})
        }), {})
        resourceAttributes = optional(map(string), {})
      }), {})
    }), {})

    access = optional(object({
      enabled       = optional(bool, false)
      format        = optional(string, null)
      bufferingSize = optional(number, null)
      timezone      = optional(string, "")
      addInternals  = optional(bool, false)
      dualOutput    = optional(bool, false)
      filters = optional(object({
        statuscodes   = optional(string, "")
        retryattempts = optional(bool, false)
        minduration   = optional(string, "")
      }), {})
      fields = optional(object({
        general = optional(object({
          defaultmode = optional(string, "keep")
          names       = optional(map(string), {})
        }), {})
        headers = optional(object({
          defaultmode = optional(string, "drop")
          names       = optional(map(string), {})
        }), {})
      }), {})
      otlp = optional(object({
        enabled     = optional(bool, false)
        serviceName = optional(string, null)
        http = optional(object({
          enabled  = optional(bool, false)
          endpoint = optional(string, "")
          headers  = optional(map(string), {})
          tls = optional(object({
            ca                 = optional(string, "")
            cert               = optional(string, "")
            key                = optional(string, "")
            insecureSkipVerify = optional(bool, null)
          }), {})
        }), {})
        grpc = optional(object({
          enabled  = optional(bool, false)
          endpoint = optional(string, "")
          insecure = optional(bool, false)
          tls = optional(object({
            ca                 = optional(string, "")
            cert               = optional(string, "")
            key                = optional(string, "")
            insecureSkipVerify = optional(bool, null)
          }), {})
        }), {})
        resourceAttributes = optional(map(string), {})
      }), {})
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — metrics
# =============================================================================

variable "metrics" {
  description = "Metrics configuration including Prometheus scraping, ServiceMonitor, PrometheusRule, and OTLP export."
  type = object({
    addInternals = optional(bool, false)
    prometheus = optional(object({
      entryPoint           = optional(string, "metrics")
      addEntryPointsLabels = optional(bool, null)
      addRoutersLabels     = optional(bool, null)
      addServicesLabels    = optional(bool, null)
      buckets              = optional(string, "")
      manualRouting        = optional(bool, false)
      headerLabels         = optional(map(string), null)
      disableAPICheck      = optional(bool, null)
      service = optional(object({
        enabled     = optional(bool, false)
        labels      = optional(map(string), {})
        annotations = optional(map(string), {})
      }), {})
      serviceMonitor = optional(object({
        enabled           = optional(bool, false)
        apiVersion        = optional(string, "monitoring.coreos.com/v1")
        metricRelabelings = optional(list(any), [])
        relabelings       = optional(list(any), [])
        jobLabel          = optional(string, "")
        interval          = optional(string, "")
        honorLabels       = optional(bool, false)
        scrapeTimeout     = optional(string, "")
        honorTimestamps   = optional(bool, false)
        enableHttp2       = optional(bool, false)
        followRedirects   = optional(bool, false)
        additionalLabels  = optional(map(string), {})
        namespace         = optional(string, "")
        namespaceSelector = optional(map(any), {})
      }), {})
      prometheusRule = optional(object({
        enabled          = optional(bool, false)
        apiVersion       = optional(string, "monitoring.coreos.com/v1")
        additionalLabels = optional(map(string), {})
        namespace        = optional(string, "")
      }), {})
    }), {})

    otlp = optional(object({
      enabled              = optional(bool, false)
      addEntryPointsLabels = optional(bool, null)
      addRoutersLabels     = optional(bool, null)
      addServicesLabels    = optional(bool, null)
      explicitBoundaries   = optional(list(number), [])
      pushInterval         = optional(string, "")
      serviceName          = optional(string, null)
      http = optional(object({
        enabled  = optional(bool, false)
        endpoint = optional(string, "")
        headers  = optional(map(string), {})
        tls = optional(object({
          ca                 = optional(string, "")
          cert               = optional(string, "")
          key                = optional(string, "")
          insecureSkipVerify = optional(bool, null)
        }), {})
      }), {})
      grpc = optional(object({
        enabled  = optional(bool, false)
        endpoint = optional(string, "")
        insecure = optional(bool, false)
        tls = optional(object({
          ca                 = optional(string, "")
          cert               = optional(string, "")
          key                = optional(string, "")
          insecureSkipVerify = optional(bool, null)
        }), {})
      }), {})
      resourceAttributes = optional(map(string), {})
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — ocsp
# =============================================================================

variable "ocsp" {
  description = "OCSP stapling configuration."
  type = object({
    enabled            = optional(bool, false)
    responderOverrides = optional(map(string), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — tracing
# =============================================================================

variable "tracing" {
  description = "Distributed tracing configuration with OTLP export support."
  type = object({
    addInternals            = optional(bool, false)
    serviceName             = optional(string, null)
    resourceAttributes      = optional(map(string), {})
    capturedRequestHeaders  = optional(list(string), [])
    capturedResponseHeaders = optional(list(string), [])
    safeQueryParams         = optional(list(string), [])
    sampleRate              = optional(number, null)
    otlp = optional(object({
      enabled = optional(bool, false)
      http = optional(object({
        enabled  = optional(bool, false)
        endpoint = optional(string, "")
        headers  = optional(map(string), {})
        tls = optional(object({
          ca                 = optional(string, "")
          cert               = optional(string, "")
          key                = optional(string, "")
          insecureSkipVerify = optional(bool, null)
        }), {})
      }), {})
      grpc = optional(object({
        enabled  = optional(bool, false)
        endpoint = optional(string, "")
        insecure = optional(bool, false)
        tls = optional(object({
          ca                 = optional(string, "")
          cert               = optional(string, "")
          key                = optional(string, "")
          insecureSkipVerify = optional(bool, null)
        }), {})
      }), {})
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — global
# =============================================================================

variable "global" {
  description = "Global Traefik settings."
  type = object({
    checkNewVersion    = optional(bool, true)
    sendAnonymousUsage = optional(bool, false)
    notAppendXForwardedFor = optional(bool, false)
    azure = optional(object({
      enabled = optional(bool, false)
    }), {})
  })
  default = {}
}

variable "additional_arguments" {
  description = "Additional CLI arguments passed directly to the Traefik binary."
  type        = list(string)
  default     = []
}

variable "env" {
  description = "Environment variables for the Traefik container (list of envVar objects)."
  type        = list(any)
  default     = []
}

variable "env_from" {
  description = "Environment variables sourced from ConfigMaps or Secrets (envFrom)."
  type        = list(any)
  default     = []
}

# =============================================================================
# CHART VALUES — ports (entrypoints)
# =============================================================================

variable "ports" {
  description = "Entrypoint port configuration for the four built-in entrypoints: traefik (8080), web (8000/80), websecure (8443/443), and metrics (9100). Additional entrypoints can be added via extra_values."
  type = object({
    traefik = optional(object({
      port     = optional(number, 8080)
      hostPort = optional(number, null)
      hostIP   = optional(string, null)
      expose = optional(object({
        default = optional(bool, false)
      }), {})
      exposedPort = optional(number, 8080)
      protocol    = optional(string, "TCP")
      observability = optional(object({
        metrics        = optional(bool, null)
        accessLogs     = optional(bool, null)
        tracing        = optional(bool, null)
        traceVerbosity = optional(string, null)
      }), {})
    }), {})

    web = optional(object({
      asDefault = optional(bool, null)
      port      = optional(number, 8000)
      expose = optional(object({
        default = optional(bool, true)
      }), {})
      exposedPort      = optional(number, 80)
      targetPort       = optional(any, null)
      protocol         = optional(string, "TCP")
      nodePort         = optional(number, null)
      allowACMEByPass  = optional(bool, false)
      http = optional(object({
        redirections = optional(object({
          entryPoint = optional(map(any), {})
        }), {})
      }), {})
      forwardedHeaders = optional(object({
        trustedIPs            = optional(list(string), [])
        insecure              = optional(bool, false)
        notAppendXForwardedFor = optional(bool, null)
      }), {})
      proxyProtocol = optional(object({
        trustedIPs = optional(list(string), [])
        insecure   = optional(bool, false)
      }), {})
      transport = optional(object({
        respondingTimeouts = optional(object({
          readTimeout  = optional(any, null)
          writeTimeout = optional(any, null)
          idleTimeout  = optional(any, null)
        }), {})
        lifeCycle = optional(object({
          requestAcceptGraceTimeout = optional(any, null)
          graceTimeOut              = optional(any, null)
        }), {})
        keepAliveMaxRequests = optional(number, null)
        keepAliveMaxTime     = optional(any, null)
      }), {})
      observability = optional(object({
        metrics        = optional(bool, null)
        accessLogs     = optional(bool, null)
        tracing        = optional(bool, null)
        traceVerbosity = optional(string, null)
      }), {})
    }), {})

    websecure = optional(object({
      port          = optional(number, 8443)
      hostPort      = optional(number, null)
      containerPort = optional(number, null)
      expose = optional(object({
        default = optional(bool, true)
      }), {})
      exposedPort     = optional(number, 443)
      targetPort      = optional(any, null)
      protocol        = optional(string, "TCP")
      nodePort        = optional(number, null)
      appProtocol     = optional(string, null)
      allowACMEByPass = optional(bool, false)
      http = optional(object({
        encodedCharacters = optional(object({
          allowEncodedSlash         = optional(bool, null)
          allowEncodedBackSlash     = optional(bool, null)
          allowEncodedNullCharacter = optional(bool, null)
          allowEncodedSemicolon     = optional(bool, null)
          allowEncodedPercent       = optional(bool, null)
          allowEncodedQuestionMark  = optional(bool, null)
          allowEncodedHash          = optional(bool, null)
        }), {})
        maxHeaderBytes = optional(number, null)
        middlewares    = optional(list(string), [])
        sanitizePath   = optional(bool, null)
        tls = optional(object({
          enabled      = optional(bool, true)
          options      = optional(string, "")
          certResolver = optional(string, "")
          domains      = optional(list(any), [])
        }), {})
      }), {})
      http3 = optional(object({
        enabled        = optional(bool, false)
        advertisedPort = optional(number, null)
      }), {})
      forwardedHeaders = optional(object({
        trustedIPs            = optional(list(string), [])
        insecure              = optional(bool, false)
        notAppendXForwardedFor = optional(bool, null)
      }), {})
      proxyProtocol = optional(object({
        trustedIPs = optional(list(string), [])
        insecure   = optional(bool, false)
      }), {})
      transport = optional(object({
        respondingTimeouts = optional(object({
          readTimeout  = optional(any, null)
          writeTimeout = optional(any, null)
          idleTimeout  = optional(any, null)
        }), {})
        lifeCycle = optional(object({
          requestAcceptGraceTimeout = optional(any, null)
          graceTimeOut              = optional(any, null)
        }), {})
        keepAliveMaxRequests = optional(number, null)
        keepAliveMaxTime     = optional(any, null)
      }), {})
      observability = optional(object({
        metrics        = optional(bool, null)
        accessLogs     = optional(bool, null)
        tracing        = optional(bool, null)
        traceVerbosity = optional(string, null)
      }), {})
    }), {})

    metrics = optional(object({
      port = optional(number, 9100)
      expose = optional(object({
        default = optional(bool, false)
      }), {})
      exposedPort = optional(number, 9100)
      protocol    = optional(string, "TCP")
      observability = optional(object({
        metrics        = optional(bool, null)
        accessLogs     = optional(bool, null)
        tracing        = optional(bool, null)
        traceVerbosity = optional(string, null)
      }), {})
    }), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — TLS
# =============================================================================

variable "tls_options" {
  description = "TLS Options as TLSOption CRD entries. Keys are option names, values are option config maps."
  type        = map(any)
  default     = {}
}

variable "tls_store" {
  description = "TLS Store configuration (e.g. default certificate). Keys are store names."
  type        = map(any)
  default     = {}
}

# =============================================================================
# CHART VALUES — service
# =============================================================================

variable "service" {
  description = "Kubernetes Service configuration. For AKS, use annotations to configure Azure Load Balancer behaviour (e.g. internal LB, resource group)."
  type = object({
    enabled                  = optional(bool, true)
    single                   = optional(bool, true)
    type                     = optional(string, "LoadBalancer")
    annotations              = optional(map(string), {})
    annotationsTCP           = optional(map(string), {})
    annotationsUDP           = optional(map(string), {})
    labels                   = optional(map(string), {})
    spec                     = optional(map(any), {})
    loadBalancerSourceRanges = optional(list(string), [])
    externalIPs              = optional(list(string), [])
    additionalServices       = optional(map(any), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — autoscaling
# =============================================================================

variable "autoscaling" {
  description = "HorizontalPodAutoscaler configuration."
  type = object({
    enabled     = optional(bool, false)
    minReplicas = optional(number, null)
    maxReplicas = optional(number, null)
    metrics     = optional(list(any), [])
    behavior    = optional(map(any), {})
  })
  default = {}
}

# =============================================================================
# CHART VALUES — persistence
# =============================================================================

variable "persistence" {
  description = "PersistentVolumeClaim configuration, used for ACME/Let's Encrypt certificate storage."
  type = object({
    enabled       = optional(bool, false)
    name          = optional(string, "data")
    existingClaim = optional(string, "")
    accessMode    = optional(string, "ReadWriteOnce")
    size          = optional(string, "128Mi")
    storageClass  = optional(string, null)
    volumeName    = optional(string, "")
    path          = optional(string, "/data")
    annotations   = optional(map(string), {})
    subPath       = optional(string, "")
  })
  default = {}
}

variable "certificates_resolvers" {
  description = "ACME certificate resolver configurations. Keys are resolver names."
  type        = map(any)
  default     = {}
}

# =============================================================================
# CHART VALUES — hostNetwork
# =============================================================================

variable "host_network" {
  description = "Run Traefik in the host network namespace."
  type        = bool
  default     = false
}

# =============================================================================
# CHART VALUES — rbac
# =============================================================================

variable "rbac" {
  description = "RBAC configuration. Note: namespaced RBAC cannot be used with the Kubernetes Gateway provider."
  type = object({
    enabled     = optional(bool, true)
    namespaced  = optional(bool, false)
    aggregateTo = optional(list(string), [])
  })
  default = {}
}

variable "pod_security_policy" {
  description = "PodSecurityPolicy configuration. Deprecated and removed in Kubernetes 1.25+."
  type = object({
    enabled = optional(bool, false)
  })
  default = {}
}

# =============================================================================
# CHART VALUES — serviceAccount
# =============================================================================

variable "service_account" {
  description = "Service account name override. Leave empty to use the Helm-generated name."
  type = object({
    name = optional(string, "")
  })
  default = {}
}

variable "service_account_annotations" {
  description = "Annotations for the Traefik service account. Use for AKS Workload Identity: { 'azure.workload.identity/client-id' = '<client-id>' }."
  type        = map(string)
  default     = {}
}

# =============================================================================
# CHART VALUES — resources and scheduling
# =============================================================================

variable "resources" {
  description = "CPU and memory resource requests and limits for the Traefik container."
  type        = map(any)
  default     = {}
}

variable "affinity" {
  description = "Pod affinity and anti-affinity rules."
  type        = map(any)
  default     = {}
}

variable "node_selector" {
  description = "Node selector labels for pod scheduling."
  type        = map(string)
  default     = {}
}

variable "tolerations" {
  description = "Tolerations for pod scheduling."
  type        = list(any)
  default     = []
}

variable "topology_spread_constraints" {
  description = "Topology spread constraints for pod distribution across zones or nodes."
  type        = list(any)
  default     = []
}

variable "priority_class_name" {
  description = "Priority class name for the Traefik pods."
  type        = string
  default     = ""
}

# =============================================================================
# CHART VALUES — security contexts
# =============================================================================

variable "security_context" {
  description = "Container security context. Defaults match the chart's secure-by-default posture (non-root, read-only filesystem, no privilege escalation)."
  type = object({
    allowPrivilegeEscalation = optional(bool, false)
    capabilities = optional(object({
      drop = optional(list(string), ["ALL"])
      add  = optional(list(string), null)
    }), {})
    readOnlyRootFilesystem = optional(bool, true)
    runAsUser              = optional(number, null)
    runAsGroup             = optional(number, null)
    runAsNonRoot           = optional(bool, null)
  })
  default = {}
}

variable "pod_security_context" {
  description = "Pod-level security context."
  type = object({
    runAsGroup   = optional(number, 65532)
    runAsNonRoot = optional(bool, true)
    runAsUser    = optional(number, 65532)
    seccompProfile = optional(object({
      type = optional(string, "RuntimeDefault")
    }), {})
    fsGroup            = optional(number, null)
    supplementalGroups = optional(list(number), null)
  })
  default = {}
}

# =============================================================================
# CHART VALUES — extraObjects
# =============================================================================

variable "extra_objects" {
  description = "Extra Kubernetes objects to deploy alongside Traefik, evaluated as Helm templates."
  type        = list(any)
  default     = []
}

# =============================================================================
# CHART VALUES — name and namespace overrides
# =============================================================================

variable "namespace_override" {
  description = "Override the release namespace for chart resources."
  type        = string
  default     = ""
}

variable "instance_label_override" {
  description = "Override the app.kubernetes.io/instance label value."
  type        = string
  default     = ""
}

variable "version_override" {
  description = "Override the version label extracted from image.tag."
  type        = string
  default     = ""
}

variable "name_override" {
  description = "Override the app.kubernetes.io/name label value."
  type        = string
  default     = ""
}

variable "fullname_override" {
  description = "Override the full resource name prefix used in chart templates."
  type        = string
  default     = ""
}

# =============================================================================
# CHART VALUES — hub (enterprise)
# =============================================================================

variable "hub" {
  description = "Traefik Hub enterprise configuration (API management, MCP gateway, AI gateway, multi-cluster, Redis, Consul). Accepts any map structure to accommodate the deeply nested enterprise config. Set hub.token to enable Hub features."
  type        = any
  default     = {}
}
