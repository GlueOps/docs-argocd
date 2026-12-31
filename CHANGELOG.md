# Changelog

## [0.24.0](https://github.com/GlueOps/docs-argocd/compare/v0.23.1...v0.24.0) (2026-12-31)


### Features

* show the links panel to every user, and take its version from the caller ([#76](https://github.com/GlueOps/docs-argocd/issues/76)) ([b6cdb9f](https://github.com/GlueOps/docs-argocd/commit/b6cdb9f88de43560230693529ed61e23d751e895))

## [0.23.1](https://github.com/GlueOps/docs-argocd/compare/v0.23.0...v0.23.1) (2026-09-18)


### Bug Fixes

* disable argo-helm 10.x default NetworkPolicies ([#69](https://github.com/GlueOps/docs-argocd/issues/69)) ([2033176](https://github.com/GlueOps/docs-argocd/commit/203317604ad42ae29e43617fb16abd45a7015df7))

## [0.23.0](https://github.com/GlueOps/docs-argocd/compare/v0.22.0...v0.23.0) (2026-09-18)


### Features

* prepare the values for Argo CD v3.4.9 on argo-helm chart 10.2.2 ([#67](https://github.com/GlueOps/docs-argocd/issues/67)) ([5bb9649](https://github.com/GlueOps/docs-argocd/commit/5bb964916e03f7f3bd4ddcba75568254b0fde8e7))

## [0.22.0](https://github.com/GlueOps/docs-argocd/compare/v0.21.0...v0.22.0) (2026-09-11)


### Features

* install the Argo CD OTEL UI extension on every cluster ([#53](https://github.com/GlueOps/docs-argocd/issues/53)) ([45a0911](https://github.com/GlueOps/docs-argocd/commit/45a091110d77ecd01db7eb94c114ad07ec051b33))

## [0.21.0](https://github.com/GlueOps/docs-argocd/compare/v0.20.0...v0.21.0) (2026-09-05)


### Features

* accept the toolbox edge token and route the CLI through bearer-preserving middlewares ([#63](https://github.com/GlueOps/docs-argocd/issues/63)) ([de01b66](https://github.com/GlueOps/docs-argocd/commit/de01b669fdd5a93f65ef5e8fd84580668ccae0dd))

## [0.20.0](https://github.com/GlueOps/docs-argocd/compare/v0.19.1...v0.20.0) (2026-08-26)


### ⚠ BREAKING CHANGES

* on existing clusters the next helm upgrade of the argocd release deletes the live gates.platform.glueops.dev CRD (no Gate resources exist in prod). Run the captain_utils crds step again after the argocd upgrade to recreate it from the bundle.

### Features

* remove the Gate CRD from extraObjects (shipped by platform-crds) ([#62](https://github.com/GlueOps/docs-argocd/issues/62)) ([ba17215](https://github.com/GlueOps/docs-argocd/commit/ba17215b8b94c04c429c30c397af3c061b9cec5e))


### Miscellaneous Chores

* add Apache-2.0 LICENSE ([#59](https://github.com/GlueOps/docs-argocd/issues/59)) ([9127232](https://github.com/GlueOps/docs-argocd/commit/91272326a18f634b2018e8f0698e018848087a17))

## [0.19.1](https://github.com/GlueOps/docs-argocd/compare/v0.19.0...v0.19.1) (2026-07-03)


### Miscellaneous Chores

* delete legacy PRCHECKLIST ([#56](https://github.com/GlueOps/docs-argocd/issues/56)) ([abe5df4](https://github.com/GlueOps/docs-argocd/commit/abe5df4e6ae3aa4a5ea4b03c6d22592e9f573a5f))


### Code Refactoring

* **argocd:** consolidate node pinning into global affinity preset ([d3ed075](https://github.com/GlueOps/docs-argocd/commit/d3ed075629609d5f8d3dd5b2f74708b1350b6239))


### Continuous Integration

* add release-please ([#57](https://github.com/GlueOps/docs-argocd/issues/57)) ([cc517cc](https://github.com/GlueOps/docs-argocd/commit/cc517ccb4b136a81e57e6fee3e3de05204028e38))
