# terraform-aks-traefik-module

Terraform module that wraps the [Traefik](https://traefik.io) Helm chart for deployment on Azure Kubernetes Service (AKS). Configured for the **Kubernetes Gateway API** by default.

| Chart version | App version | Kubernetes |
|---|---|---|
| 39.0.5 | v3.6.12 | >= 1.25.0 |

## Requirements

| Requirement | Version |
|---|---|
| Terraform | >= 1.3.0 |
| hashicorp/helm | ~> 3.1 |
| hashicorp/kubernetes | ~> 3.0 |

### Gateway API prerequisites

The Kubernetes Gateway API CRDs must be installed in the cluster before applying this module. On AKS 1.30+ with the Gateway API preview feature enabled, CRDs are installed automatically. On older clusters:

```bash
kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.0/standard-install.yaml
```

---

## Usage

### Minimal — all defaults (Gateway API mode)

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"
}
```

This deploys Traefik with:
- Kubernetes Gateway API provider enabled
- Kubernetes Ingress provider disabled
- LoadBalancer service on port 80/443
- Dashboard enabled (accessible via the `traefik` entrypoint)

---

## Examples

### AKS with internal load balancer

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  namespace        = "traefik-system"
  create_namespace = true

  service = {
    annotations = {
      "service.beta.kubernetes.io/azure-load-balancer-internal"       = "true"
      "service.beta.kubernetes.io/azure-load-balancer-resource-group" = "my-aks-rg"
    }
  }
}
```

### AKS Workload Identity

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  service_account_annotations = {
    "azure.workload.identity/client-id" = var.traefik_managed_identity_client_id
  }
}
```

---

### Scaling — Horizontal Pod Autoscaler

Scale Traefik horizontally based on CPU utilisation. Setting `deployment.replicas` to `null` lets the HPA manage the replica count exclusively.

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  namespace = "traefik-system"

  deployment = {
    replicas = null  # HPA manages replica count
  }

  resources = {
    requests = {
      cpu    = "200m"
      memory = "128Mi"
    }
    limits = {
      cpu    = "500m"
      memory = "256Mi"
    }
  }

  autoscaling = {
    enabled     = true
    minReplicas = 2
    maxReplicas = 10
    metrics = [
      {
        type = "Resource"
        resource = {
          name = "cpu"
          target = {
            type               = "Utilization"
            averageUtilization = 60
          }
        }
      }
    ]
  }
}
```

### Scaling — HPA with CPU and memory targets

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  namespace = "traefik-system"

  deployment = {
    replicas = null
  }

  resources = {
    requests = {
      cpu    = "250m"
      memory = "256Mi"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
  }

  autoscaling = {
    enabled     = true
    minReplicas = 2
    maxReplicas = 20
    metrics = [
      {
        type = "Resource"
        resource = {
          name = "cpu"
          target = {
            type               = "Utilization"
            averageUtilization = 60
          }
        }
      },
      {
        type = "Resource"
        resource = {
          name = "memory"
          target = {
            type               = "Utilization"
            averageUtilization = 80
          }
        }
      }
    ]
    behavior = {
      scaleDown = {
        stabilizationWindowSeconds = 300
        policies = [
          {
            type          = "Pods"
            value         = 1
            periodSeconds = 60
          }
        ]
      }
      scaleUp = {
        stabilizationWindowSeconds = 0
        policies = [
          {
            type          = "Pods"
            value         = 2
            periodSeconds = 30
          }
        ]
      }
    }
  }
}
```

### Scaling — DaemonSet (one pod per node)

Use a DaemonSet when you need Traefik on every node (e.g. bare-metal or host-port scenarios). HPA does not apply in this mode.

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  namespace = "traefik-system"

  deployment = {
    kind = "DaemonSet"
  }

  resources = {
    requests = {
      cpu    = "200m"
      memory = "128Mi"
    }
    limits = {
      cpu    = "500m"
      memory = "256Mi"
    }
  }
}
```

### Scaling — fixed replicas with Pod Disruption Budget

For production deployments where you want a guaranteed minimum number of available replicas during node drains and rolling updates.

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  namespace = "traefik-system"

  deployment = {
    replicas = 3
  }

  pod_disruption_budget = {
    enabled      = true
    minAvailable = "2"
  }

  update_strategy = {
    type = "RollingUpdate"
    rollingUpdate = {
      maxUnavailable = 1
      maxSurge       = 1
    }
  }

  topology_spread_constraints = [
    {
      maxSkew           = 1
      topologyKey       = "kubernetes.io/hostname"
      whenUnsatisfiable = "DoNotSchedule"
      labelSelector = {
        matchLabels = {
          "app.kubernetes.io/name" = "traefik"
        }
      }
    }
  ]

  resources = {
    requests = {
      cpu    = "200m"
      memory = "128Mi"
    }
    limits = {
      cpu    = "500m"
      memory = "256Mi"
    }
  }
}
```

### Scaling — HPA with PDB and zone spread (production)

A complete production-grade configuration combining autoscaling, high availability, and observability.

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  namespace        = "traefik-system"
  create_namespace = true

  deployment = {
    replicas = null  # HPA manages replica count
  }

  resources = {
    requests = {
      cpu    = "500m"
      memory = "256Mi"
    }
    limits = {
      cpu    = "2000m"
      memory = "512Mi"
    }
  }

  autoscaling = {
    enabled     = true
    minReplicas = 3
    maxReplicas = 20
    metrics = [
      {
        type = "Resource"
        resource = {
          name = "cpu"
          target = {
            type               = "Utilization"
            averageUtilization = 60
          }
        }
      }
    ]
    behavior = {
      scaleDown = {
        stabilizationWindowSeconds = 300
        policies = [
          {
            type          = "Pods"
            value         = 1
            periodSeconds = 60
          }
        ]
      }
    }
  }

  pod_disruption_budget = {
    enabled      = true
    minAvailable = "2"
  }

  topology_spread_constraints = [
    {
      maxSkew           = 1
      topologyKey       = "topology.kubernetes.io/zone"
      whenUnsatisfiable = "DoNotSchedule"
      labelSelector = {
        matchLabels = {
          "app.kubernetes.io/name" = "traefik"
        }
      }
    },
    {
      maxSkew           = 1
      topologyKey       = "kubernetes.io/hostname"
      whenUnsatisfiable = "ScheduleAnyway"
      labelSelector = {
        matchLabels = {
          "app.kubernetes.io/name" = "traefik"
        }
      }
    }
  ]

  service = {
    annotations = {
      "service.beta.kubernetes.io/azure-load-balancer-internal" = "true"
    }
  }

  service_account_annotations = {
    "azure.workload.identity/client-id" = var.traefik_managed_identity_client_id
  }

  logs = {
    access = {
      enabled = true
    }
  }

  metrics = {
    prometheus = {
      serviceMonitor = {
        enabled = true
      }
    }
  }
}
```

---

## Inputs

### Module configuration

| Name | Type | Default | Description |
|---|---|---|---|
| `release_name` | `string` | `"traefik"` | Helm release name |
| `namespace` | `string` | `"traefik"` | Kubernetes namespace |
| `create_namespace` | `bool` | `true` | Create namespace if missing |
| `chart_version` | `string` | `"39.0.5"` | Traefik Helm chart version |
| `atomic` | `bool` | `false` | Purge chart on failure |
| `cleanup_on_fail` | `bool` | `false` | Delete new resources on upgrade failure |
| `timeout` | `number` | `300` | Helm operation timeout (seconds) |
| `wait` | `bool` | `true` | Wait for all resources to be ready |
| `extra_values` | `string` | `""` | Raw YAML merged last — wins over all typed variables |

### Key chart variables

| Name | Default | Description |
|---|---|---|
| `image` | `{ registry="docker.io", repository="traefik", pullPolicy="IfNotPresent" }` | Container image |
| `deployment` | `{ kind="Deployment", replicas=1, terminationGracePeriodSeconds=60 }` | Deployment config |
| `autoscaling` | `{ enabled=false }` | HorizontalPodAutoscaler |
| `pod_disruption_budget` | `{ enabled=false }` | PodDisruptionBudget |
| `resources` | `{}` | CPU/memory requests and limits |
| `topology_spread_constraints` | `[]` | Zone/node spread constraints |
| `update_strategy` | `{ type="RollingUpdate", rollingUpdate={ maxUnavailable=0, maxSurge=1 } }` | Rolling update strategy |
| `providers` | kubernetesGateway enabled, kubernetesIngress disabled | Traefik providers |
| `gateway` | `{ enabled=true, listeners.web.port=8000, listeners.web.protocol="HTTP" }` | Gateway resource |
| `gateway_class` | `{ enabled=true }` | GatewayClass resource |
| `service` | `{ type="LoadBalancer" }` | Kubernetes Service |
| `service_account_annotations` | `{}` | AKS Workload Identity annotations |
| `logs` | `{ general.level="INFO", access.enabled=false }` | Logging config |
| `metrics` | `{ prometheus.entryPoint="metrics" }` | Prometheus metrics |
| `security_context` | no privilege escalation, read-only filesystem, drop ALL capabilities | Container security |
| `pod_security_context` | `{ runAsUser=65532, runAsGroup=65532, runAsNonRoot=true }` | Pod security |
| `hub` | `{}` | Traefik Hub enterprise config (pass-through `any` type) |

All chart variables are typed `object()` with `optional()` fields — only specify the fields you want to override.

---

## Outputs

| Name | Description |
|---|---|
| `release_name` | Helm release name |
| `release_namespace` | Deployed namespace |
| `release_status` | Helm release status |
| `release_revision` | Current release revision number |
| `chart_version` | Deployed chart version string |
| `app_version` | Deployed Traefik application version |
| `service_name` | Kubernetes Service name (use to look up the LoadBalancer IP) |
| `helm_values_rendered` | Full YAML values document sent to the chart — useful for debugging |

---

## Gateway API defaults

This module overrides three chart defaults to enable Gateway API mode out of the box:

| Setting | Chart default | Module default |
|---|---|---|
| `experimental.kubernetesGateway.enabled` | `false` | `true` |
| `providers.kubernetesGateway.enabled` | `false` | `true` |
| `providers.kubernetesIngress.enabled` | `true` | `false` |

To revert to Ingress mode:

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  experimental = {
    kubernetesGateway = { enabled = false }
  }

  providers = {
    kubernetesGateway = { enabled = false }
    kubernetesIngress = { enabled = true }
  }
}
```

---

## Advanced — extra_values override

For settings not exposed as typed variables (additional entrypoints, Hub enterprise config, etc.), pass raw YAML via `extra_values`. It merges last and wins over all typed variables.

```hcl
module "traefik" {
  source = "git@github.com:travismoran/terraform-aks-traefik-module.git"

  extra_values = <<-YAML
    ports:
      grpc:
        port: 9000
        expose:
          default: true
        exposedPort: 9000
        protocol: TCP
    hub:
      token: "${var.traefik_hub_token}"
      apimanagement:
        enabled: true
  YAML
}
```
