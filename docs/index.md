# devspaces-pipeline-examples-rhdh-3

A Go application with CI/CD pipeline using Tekton and ArgoCD

## Overview

This application demonstrates a complete CI/CD pipeline using:

- **OpenShift Dev Spaces**: Cloud-based development environment
- **Tekton Pipelines**: Cloud-native CI/CD automation
- **ArgoCD (OpenShift GitOps)**: GitOps continuous delivery
- **Container Registry**: Image storage (Docker Hub, Quay.io, etc.)

## Architecture

```
Dev Spaces → Git Push → Tekton Pipeline → Container Build → GitOps Sync → Deployment
```

## Pipeline details

The Tekton pipeline (`.tekton/push.yaml`) always runs:

1. **clone-repo**: Clone the Git repository
2. **build-go**: Build the Go application
3. **build-image**: Create container image using Buildah
4. **update-deployment**: Update deployment manifest with new image tag


It also generates and attests an SBOM:

- **generate-sbom**: Generate a Software Bill of Materials for the built image
- **cosign-attest-sbom**: Sign the image and attest the SBOM keylessly via RHTAS/Tekton Chains


A Conforma Policy Gate verifies the image's signature, provenance, and SBOM attestation before deployment:

- **policy-gate**: `ec validate image` against the bundled `policy/enterprise-contract-policy.yaml`, enforcement: `fail-closed`


An RHACS Vulnerability Gate scans the built image for CVEs:

- **rhacs-image-scan**: Full CVE/CVSS report (evidence, always exits 0)
- **rhacs-image-check**: Enforces Central's build-time policy, enforcement: `fail-closed`


See [the supply-chain spec](https://github.com/rishabhsvats/devspaces-pipeline-examples-rhdh/blob/main/docs/supply-chain-spec.md)
and [BYO prerequisites](https://github.com/rishabhsvats/devspaces-pipeline-examples-rhdh/blob/main/docs/BYO-prerequisites.md)
for what a cluster needs before these pillars can run.

## Development workflow

1. **Open in Dev Spaces**:
   ```
   https://devspaces.apps.rosa.qvbwd-ccpos-crk.i4l2.p3.openshiftapps.com/#https://github.com/rishabhsvats-org/devspaces-pipeline-examples-rhdh-3
   ```

2. **Make changes** in the browser-based VS Code environment

3. **Commit and push** — this automatically triggers the pipeline above

4. **ArgoCD syncs** the changes to the cluster automatically

### ArgoCD Application

- **Name**: `devspaces-pipeline-examples-rhdh-3`
- **Namespace**: `pipeline-test`
- **Sync Policy**: Automatic (with self-heal)

### Accessing the application

Once deployed, access via:
```
https://devspaces-pipeline-examples-rhdh-3-pipeline-test.apps.rosa.qvbwd-ccpos-crk.i4l2.p3.openshiftapps.com
```

## Verifying the image

Signature and SBOM verification are CLI operations (the image digest doesn't exist until the pipeline runs, so there's no static link for it):

```bash
cosign verify --rekor-url <rhtas-rekor-url> \
  --certificate-identity-regexp '.*' --certificate-oidc-issuer-regexp '.*' \
  <image>@<digest>

cosign verify-attestation --type spdxjson --rekor-url <rhtas-rekor-url> \
  --certificate-identity-regexp '.*' --certificate-oidc-issuer-regexp '.*' \
  <image>@<digest>
```

## Monitoring

- **Tekton Pipelines**: https://console-openshift-console.apps.rosa.qvbwd-ccpos-crk.i4l2.p3.openshiftapps.com/dev-pipelines/ns/pipeline-test
- **ArgoCD Applications**: https://openshift-gitops-server-openshift-gitops..apps.rosa.qvbwd-ccpos-crk.i4l2.p3.openshiftapps.com/applications/devspaces-pipeline-examples-rhdh-3
- **Developer Hub**: Check the component page for integrated views

## References

- [Build a CI/CD Pipeline with OpenShift Dev Spaces and GitOps](https://developers.redhat.com/articles/2026/02/16/build-cicd-pipeline-openshift-dev-spaces-and-gitops)
- [Red Hat Developer Hub Documentation](https://access.redhat.com/documentation/en-us/red_hat_developer_hub)
- [OpenShift Pipelines Documentation](https://docs.openshift.com/pipelines/latest/about/understanding-openshift-pipelines.html)
- [OpenShift GitOps Documentation](https://docs.openshift.com/gitops/latest/understanding_openshift_gitops/about-redhat-openshift-gitops.html)