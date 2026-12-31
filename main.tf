terraform {
  required_version = ">= 1.2.0"

  required_providers {
    http = {
      source = "hashicorp/http"
    }
    local = {
      source = "hashicorp/local"
    }
  }
}

data "local_file" "argocd_template" {
  filename = "${path.module}/argocd.yaml.tpl"
}

variable "tenant_key" {
  type        = string
  description = "this is also known as the tenant name or company key"
}

variable "glueops_root_domain" {
  type        = string
  description = "this is the root domain for the glueops platform (e.g. onglueops.rocks, onglueops.com, etc.))"
}

variable "cluster_environment" {
  type        = string
  description = "this is the cluster environment name (e.g. dev, staging, prod, nonprod, uswestprod, etc.))"
}

variable "client_secret" {
  type        = string
  description = "this is the client secret for the argocd admin user. Should be identical to what is being used in the dex configuration"
}

variable "argocd_rbac_policies" {
  type        = string
  description = "policy csv for tenants: https://argo-cd.readthedocs.io/en/stable/operator-manual/rbac/"
  default     = <<EOT
      g, glueops-rocks:developers, role:developers
      p, role:developers, clusters, get, *, allow
      p, role:developers, *, get, development, allow
      p, role:developers, repositories, *, development/*, allow
      p, role:developers, applications, *, development/*, allow
      p, role:developers, exec, *, development/*, allow
EOT
}

variable "argocd_app_version" {
  type        = string
  description = "This is the appVersion of argocd. Example: v2.7.11"
}

variable "gatekeeper_tag" {
  type        = string
  description = "Image tag (SHA or semver) for ghcr.repo.gpkg.io/glueops/gatekeeper.platform.glueops.dev"
}

# The OTEL extension frontend is installed when the caller passes its version and
# checksum. The defaults are deliberately invalid: without real values Argo CD runs
# normally, just without the extension. The frontend renders NOTHING when it
# has no links to show (see StatusPanel in GlueOps/argo-cd-ui-extention): a cluster
# whose backend is not up yet shows no panel at all, rather than an error box.
#
# Scope: this module configures the FRONTEND only. The backend (Deployment/Service
# argocd-extension-backend-api) is owned by platform-helm-chart-platform, which
# deploys it as an Argo CD Application into glueops-core-argocd-extension-backend.
# This module must never deploy a second copy of it.
variable "otel_extension_version" {
  type        = string
  description = "GitHub release tag of the ArgoCD OTEL extension (GlueOps/argo-cd-ui-extention). Example: v0.4.0"
  default     = "placeholder_otel_extension_version"

  validation {
    condition     = can(regex("^(placeholder_otel_extension_version|v[0-9]+\\.[0-9]+\\.[0-9]+(-rc[0-9]+)?)$", var.otel_extension_version))
    error_message = "otel_extension_version must be a release tag such as v0.4.0"
  }
}

variable "otel_extension_sha256" {
  type        = string
  description = "SHA-256 checksum of extension.tar.gz in that release. The extension is only installed if it matches."
  default     = "placeholder_otel_extension_sha256"

  validation {
    condition     = can(regex("^(placeholder_otel_extension_sha256|[0-9a-f]{64})$", var.otel_extension_sha256))
    error_message = "otel_extension_sha256 must be 64 lowercase hex characters, without \"sha256:\""
  }
}


output "helm_values" {
  value = replace(replace(replace(replace(replace(replace(
    replace(
      replace(
        replace(
          data.local_file.argocd_template.content,
        "placeholder_tenant_key", var.tenant_key),
      "placeholder_cluster_environment", var.cluster_environment),
    "placeholder_argocd_oidc_client_secret_from_dex", var.client_secret),
    "placeholder_glueops_root_domain", var.glueops_root_domain),
    "      placeholder_argocd_rbac_policies", var.argocd_rbac_policies),
    "placeholder_argocd_app_version", var.argocd_app_version),
    "placeholder_gatekeeper_tag", var.gatekeeper_tag),
    "placeholder_otel_extension_version", var.otel_extension_version),
    "placeholder_otel_extension_sha256", var.otel_extension_sha256
  )
}
