# k8s-image-swapper

![Version: 1.17.0](https://img.shields.io/badge/Version-1.17.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 1.6.11](https://img.shields.io/badge/AppVersion-1.6.11-informational?style=flat-square)

Mirror images into your own registry and swap image references automatically.

**Homepage:** <https://github.com/estahn/charts/tree/main/charts/k8s-image-swapper>

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| estahn | <enrico.stahn@gmail.com> |  |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` |  |
| autoscaling.enabled | bool | `false` |  |
| autoscaling.maxReplicas | int | `100` |  |
| autoscaling.minReplicas | int | `1` |  |
| autoscaling.targetCPUUtilizationPercentage | int | `80` |  |
| awsSecretKeys | object | `{"accessKeyID":"aws_access_key_id","secretAccessKey":"aws_secret_access_key"}` | Specify which keys to pull from the .awsSecretName secret for the associated environment variables. |
| awsSecretKeys.accessKeyID | string | `"aws_access_key_id"` | If using Hashicorp Vault Operator w/ AWS engine, use `access_key` |
| awsSecretKeys.secretAccessKey | string | `"aws_secret_access_key"` | If using Hashicorp Vault Operator w/ AWS engine, use `secret_key` |
| awsSecretName | string | `""` | If set, the secret will be used as environment variables, see awsSecretKeys. |
| cacheVolume | object | `{"emptyDir":{}}` | The type of volume to be used for caching images |
| certmanager.enabled | bool | `false` | Should cert-manager be used to issue the certificate use by the k8s-image-swapper endpoints |
| certmanager.issuerKind | string | `"Issuer"` | Whether cert-manager should use an Issuer or ClusterIssuer to issue the cert |
| certmanager.issuerName | string | `""` | If set, the name of the cert-manager issuer to use to issue the cert, otherwise a self-signed issuer will be created |
| clusterSuffix | string | `"cluster.local"` | The DNS suffix of cluster addresses |
| commonLabels | object | `{}` | Labels that will be added on all the resources (not in selectors) |
| config.dryRun | bool | `false` | Only log the copies and swaps instead of making them. Has an effect from k8s-image-swapper 2.0.0 on; earlier versions ignore it. |
| config.logFormat | string | `"console"` |  |
| config.logLevel | string | `"info"` |  |
| config.source.filters[0].jmespath | string | `"obj.metadata.namespace == 'kube-system'"` |  |
| config.target.aws.accountId | string | `"12345678"` |  |
| config.target.aws.region | string | `"ap-southeast-2"` |  |
| containerPort | int | `8443` |  |
| deployment.annotations | object | `{}` |  |
| deployment.priorityClassName | string | `""` |  |
| dev.enabled | bool | `false` |  |
| dev.webhookURL | string | `"https://xxx.ngrok.io"` |  |
| extraEnv | list | `[]` | Additional environment variables to be defined on the container Follows the same syntax as containers.env in a Pod v1 API |
| extraManifests | list | `[]` | Additional manifests to be deployed Can be either a full object OR a string containing valid YAML |
| extraManifestsTemplated | list | `[]` | Additional manifests to be deployed. These will be passed through the templating engine Useful if you need to use values from this chart in your manifests |
| extraVolumeMounts | list | `[]` | Additional volume mounts for the k8s-image-swapper container. Follows the same syntax as containers.volumeMounts in a Pod v1 API |
| extraVolumes | list | `[]` | Additional volumes for the pod, e.g. a ConfigMap with the files for config.imageVerification (a containers-policy.json and a registries.d directory). Follows the same syntax as volumes in a Pod v1 API |
| fullnameOverride | string | `""` |  |
| hostNetwork | bool | `false` |  |
| image.pullPolicy | string | `"IfNotPresent"` |  |
| image.repository | string | `"ghcr.io/estahn/k8s-image-swapper"` |  |
| image.tag | string | `""` |  |
| imagePullSecrets | list | `[]` |  |
| lifecycle | object | `{}` | Lifecycle hooks for the k8s-image-swapper container, for example a preStop sleep so the webhook keeps serving while its endpoint is removed. On Kubernetes 1.30+ use the built-in sleep action: `preStop: {sleep: {seconds: 15}}`. The `exec` form (`/bin/sleep`) only works while the image ships a shell userland. |
| nameOverride | string | `""` |  |
| networkPolicy | object | `{"enabled":false,"from":[]}` | Restrict ingress to the webhook port. Off by default because the API server's source address differs per cluster (host network, managed control plane, custom CNI). |
| networkPolicy.from | list | `[]` | Peers allowed to reach the webhook port, as NetworkPolicy `from` entries. Empty allows every source on the webhook port only. Set this to your API server's addresses, e.g. `[{ipBlock: {cidr: 10.0.0.0/16}}]`. |
| nodeSelector | object | `{}` |  |
| patch.affinity | object | `{}` |  |
| patch.enabled | bool | `true` |  |
| patch.image.pullPolicy | string | `"IfNotPresent"` |  |
| patch.image.repository | string | `"registry.k8s.io/ingress-nginx/kube-webhook-certgen"` |  |
| patch.image.sha | string | `"01038e7de14b78d702d2849c3aad72fd25903c4765af63cf16aa3398f5d5f2dd"` | Image digest, without the `sha256:` prefix. Set to "" to pull by tag only. |
| patch.image.tag | string | `"v1.6.9"` |  |
| patch.nodeSelector | object | `{}` |  |
| patch.podAnnotations | object | `{}` |  |
| patch.podSecurityContext | object | `{"runAsGroup":65532,"runAsNonRoot":true,"runAsUser":65532,"seccompProfile":{"type":"RuntimeDefault"}}` | Pod security context for the certificate jobs |
| patch.priorityClassName | string | `""` |  |
| patch.resources | object | `{}` |  |
| patch.securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true}` | Container security context for the certificate jobs |
| patch.tolerations | list | `[]` |  |
| pdb.enabled | bool | `false` |  |
| pdb.minAvailable | string | `"1"` |  |
| podAnnotations | object | `{}` |  |
| podSecurityContext | object | `{"fsGroup":65532,"runAsGroup":65532,"runAsNonRoot":true,"runAsUser":65532,"seccompProfile":{"type":"RuntimeDefault"}}` | Pod security context. The defaults meet the Kubernetes "restricted" Pod Security Standard. fsGroup makes projected service account tokens (IRSA, Workload Identity) readable by the non-root user. To drop a default, set the key to null, e.g. `podSecurityContext.runAsUser: null`. |
| rbac.create | bool | `true` |  |
| replicaCount | int | `1` |  |
| resources | object | `{}` |  |
| secretReader.enabled | bool | `false` |  |
| secretReader.secretNames | list | `[]` |  |
| securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true}` | Container security context. `/tmp` is a writable volume (see `cacheVolume`), so the root filesystem can stay read-only. |
| service.port | int | `443` |  |
| service.type | string | `"ClusterIP"` |  |
| serviceAccount.annotations | object | `{}` |  |
| serviceAccount.create | bool | `true` |  |
| serviceAccount.name | string | `""` |  |
| terminationGracePeriodSeconds | int | `nil` | Optional duration in seconds the pod needs to terminate gracefully. Uses the Kubernetes default (30) when unset |
| test.affinity | object | `{}` | Set affinity for the test pod |
| test.enabled | bool | `true` | Should the test be included with the release |
| test.image | string | `"busybox:1.37.0"` | The image to use for running the test |
| test.nodeSelector | object | `{}` | Set a node selector for the test pod |
| test.tolerations | list | `[]` | Set tolerations for the test pod |
| tolerations | list | `[]` |  |
| webhook.failurePolicy | string | `"Ignore"` |  |
| webhook.namespaceSelector | object | `{}` |  |
| webhook.objectSelector | object | `{}` |  |
| webhook.reinvocationPolicy | string | `"Never"` |  |
| webhook.timeoutSeconds | int | `10` |  |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.11.0](https://github.com/norwoodj/helm-docs/releases/v1.11.0)
