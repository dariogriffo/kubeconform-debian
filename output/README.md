<div align="center">

# kubeconform

**A fast Kubernetes manifests validator, with support for Custom Resources.**

![GitHub Release](https://img.shields.io/github/v/release/yannh/kubeconform?display_name=tag&color=%23a6a)
![GitHub License](https://img.shields.io/github/license/yannh/kubeconform)

</div>

## About

kubeconform validates Kubernetes manifests (YAML or JSON files, folders, or
stdin) against the JSON schemas of the Kubernetes API. It is inspired by and
stays close to kubeval, but validates in parallel, caches downloaded schemas
in memory, and uses an up-to-date fork of the Kubernetes JSON schemas by
default.

Schema locations are configurable (`-schema-location`), so you can validate
Custom Resources (CRDs) and run fully offline against local schemas. Pick the
Kubernetes version with `-kubernetes-version`, reject unknown fields with
`-strict`, and print results as text, JSON, JUnit or TAP (`-output`) for CI.

Run `kubeconform -summary manifests/` to validate a folder, `kubeconform -h`
for every option and `kubeconform -v` for the version. Schemas are downloaded
over HTTPS on demand; `-cache <dir>` keeps them on disk between runs.

**[Read the documentation](https://github.com/yannh/kubeconform#readme)**
