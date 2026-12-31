# docs-argocd

This repo outlines how to install argocd using the official argocd helm chart. This is part of the opionated GlueOps Platform. If you came here directly then you should probably visit https://github.com/glueops/admiral as that is the starting point.

## Prerequisites

- Connection to the Kubernetes server. The authentication methods will vary by Cloud Provider and are documented within their respective wikis.

- Prepare a argocd.yaml to use for your argocd installation
  
```bash
wget -O argocd.yaml https://raw.githubusercontent.com/GlueOps/docs-argocd/main/argocd.yaml.tpl
```

- Read the comments in the file and update the values in the argocd.yaml file.
  - Quick Notes:
    - Replace `placeholder_tenant_key` with your tenant/company key. Example: `antoniostacos`
    - Replace `placeholder_cluster_environment` with your cluster_environment name. Example: `nonprod`
    - The `placeholder_argocd_oidc_client_secret_from_dex` that you specify needs to be the same one you use in the `platform.yaml` for ArgoCD. If they do not match you will not be able to login.
    - The OTEL observability extension is installed when `otel_extension_version` and `otel_extension_sha256` are set. Without valid values, ArgoCD starts and works normally, just without the extension. It is defined in `argocd.yaml` and loaded by ArgoCD itself, so it applies to every Argo application without changing app templates.
      - `otel_extension_version` is a release tag of [GlueOps/argo-cd-ui-extention](https://github.com/GlueOps/argo-cd-ui-extention), and `otel_extension_sha256` is the SHA-256 checksum of `extension.tar.gz` in that same release. GitHub shows it next to the file on the release page; leave out the `sha256:` in front. Always change both together.
      - The checksum protects against a file that changed on the mirror or in the release after you pinned it. It does not protect against a bad release or changed container images.
      - The extension's **backend API is not deployed by this module**. It ships with the GlueOps platform chart as the `glueops-argocd-extension-backend` Application; this module only points `extension.config` at its in-cluster Service.
      - Every logged-in user can use the extension, through the default role `role:otel-extension`. They only get links for applications they can already open.
    - If you are installing from the downloaded template directly instead of using Terraform, you must substitute every `placeholder_*` yourself. They are all ordinary scalar values, so `argocd.yaml.tpl` is valid YAML as downloaded. For the OTEL extension, that is `placeholder_otel_extension_version` and `placeholder_otel_extension_sha256`.

- Install ArgoCD

```bash
kubectl apply --server-side --force-conflicts -k "https://github.com/argoproj/argo-cd/manifests/crds?ref=v3.4.9"
helm repo add argo https://argoproj.github.io/argo-helm # Adds the argo helm repository to your local environment
helm install argocd argo/argo-cd --skip-crds --version 10.2.2 -f argocd.yaml --namespace=glueops-core --create-namespace #this command includes --skip-crds but the way the chart works we also have a value we need to set to false so that the CRD's do not work. This value is in the argocd.yaml
```

- Check to see if all ArgoCD pods are in a good state with: 

```bash
kubectl get pods -n glueops-core
```

- Using the command above, ensure that the ArgoCD pods are stable and no additional pods/containers are coming online. If there is a pod that is 1/3 wait until it's 3/3 and has been running for at least a minute. This entire bootstrap can take about 5mins as we are deploying a number of services in HA mode.

- Check that every ArgoCD server pod installed the extension. Each pod should show `UI extension installed successfully`:

```bash
kubectl -n glueops-core logs -l app.kubernetes.io/name=argocd-server -c otel-extension --prefix --tail=-1 | grep -E '\] (ERROR: extension|ERROR: failed|UI extension installed)'
```

`extension checksum mismatch` means that the version and the checksum don't belong together. For a download error, restart the pods with `kubectl -n glueops-core rollout restart deployment argocd-server`.

## If you are using the terraform module, below is an example

```hcl
module "argocd_helm_values" {
  source              = "git::https://github.com/GlueOps/docs-argocd.git?ref=v0.24.0"
  tenant_key          = "antoniostacos"
  cluster_environment = "nonprod"
  # Must match the dex client secret used in platform.yaml, or login will fail.
  client_secret        = "<dex argocd client secret>"
  glueops_root_domain  = "onglueops.com"
  argocd_rbac_policies = "      g, glueops-rocks:super_admins, role:admin\n"
  argocd_app_version   = "v3.4.9"
  gatekeeper_tag       = "v0.1.1"

  # Must be from the same release.
  otel_extension_version = "v0.3.0"
  otel_extension_sha256  = "e79c61bac5c3fbc4d5f14e63ecb21a41287e533e809bcdedc168fe477d08a351"
}

output "argocd_helm_values" {
  value = module.argocd_helm_values.helm_values
}
```
