# Security Policy: Multus CNI

NVIDIA is dedicated to the security and trust of our software products and services,
including all source code repositories managed through our organization.

If you need to report a security issue, please use the appropriate contact points
outlined below. **Please do not report security vulnerabilities through GitHub
issues or pull requests.**

## Reporting a Vulnerability

To report a potential security vulnerability in Multus CNI:

* **Web (preferred):** [NVIDIA Vulnerability Disclosure Program](https://www.nvidia.com/en-us/security/)
  The preferred method for reporting security concerns across all NVIDIA products.
* **E-Mail:** [psirt@nvidia.com](mailto:psirt@nvidia.com)
  - We encourage you to use the following PGP key for secure email communication:
    [NVIDIA public PGP Key](https://www.nvidia.com/en-us/security/pgp-key)

Report through NVIDIA PSIRT only, using one of the channels above. Do not
report through GitHub: not in a public issue, a pull request, or the
repository's Security tab.

Please include the following information:

- Product/project name and version or branch affected
- Type of vulnerability (e.g., privilege escalation, cross-tenant network attachment, path traversal)
- Step-by-step instructions to reproduce the issue
- Proof-of-concept code or exploit (if available)
- Potential impact assessment

**Detailed reports help NVIDIA evaluate and address issues faster.**

NVIDIA's Product Security Incident Response Team (PSIRT) will acknowledge receipt,
validate severity, develop fixes, and publish security bulletins as appropriate.

## Supported Versions

Only the **latest release** on the `nais` and `nais-release-*` branches (see
[RELEASE.md](RELEASE.md)) receives security fixes. Earlier releases are not
patched. Issues that also affect the upstream project should additionally be
reported to its maintainers through their own channel.

## Coordinated Disclosure

NVIDIA PSIRT acknowledges reports and follows its published disclosure policy
for validation, fix timelines and embargo; see
<https://www.nvidia.com/en-us/security/psirt-policies/>. Please keep details
private until a fix or bulletin is published.

The same policy covers credit. Security bulletins typically credit the reporter
of the vulnerability, and with the reporter's agreement NVIDIA PSIRT may also
list them on the
[NVIDIA Product Security Acknowledgements](https://www.nvidia.com/en-us/security/acknowledgements/)
page.

## Security Architecture & Context

Multus CNI is a CNI *meta-plugin*: the container runtime invokes it as the node's
CNI plugin, and it in turn invokes other CNI plugins to attach additional network
interfaces to a pod. It ships in two forms. The **thin plugin** (`cmd/multus`) is a
binary that the runtime executes directly, installed onto the node by
`cmd/thin_entrypoint`; this is what the Helm chart in [`charts/multus`](charts/multus)
deploys. The **thick plugin** adds a node-local daemon (`cmd/multus-daemon`) that
does the work on behalf of a small shim binary (`cmd/multus-shim`) over a Unix
socket.

This software operates at the **Service / privileged node agent** level. Its primary
security responsibility is to attach only the networks a pod is actually entitled to,
and to execute delegate CNI plugins with configuration that a tenant cannot steer.

**Repository Exposure Classification:** Public.
Basis: NVIDIA's distribution of Multus CNI, published on the `nais` and
`nais-release-*` branches of a public repository,
<https://github.com/Mellanox/multus-cni>.

**Service Exposure Classification:** Public-Sensitive (high confidence).
Basis: root-privileged CNI meta-plugin on every Kubernetes node; executes delegate
CNI binaries, attaches pod network interfaces, and holds a cluster-scoped Kubernetes
credential on the host filesystem; distributed as source. See
[`.security-triage.yaml`](.security-triage.yaml).

Key security boundaries and interfaces:

- **Untrusted pod input:** The `k8s.v1.cni.cncf.io/networks` and
  `v1.multus-cni.io/default-network` annotations are written by whoever creates the
  pod. `parsePodNetworkAnnotation` in `pkg/k8sclient/k8sclient.go` parses both the
  comma-delimited and JSON forms and validates the MAC address, InfiniBand GUID, IP
  requests and the requested interface name. The interface name is validated because
  it is passed to libcni as `RuntimeConf.IfName` and becomes part of the cache file
  path in `libcni.cacheFileName`.
- **Operator-trusted cluster input:** `NetworkAttachmentDefinition` custom resources
  hold the delegate CNI configuration. `getKubernetesDelegate` reads them and
  `pkg/types/conf.go` turns them into delegate configs. Whoever can create a NAD in a
  namespace a pod may reference controls what runs.
- **Delegate CNI execution:** `pkg/multus/multus.go` builds the plugin search path
  from the Multus `binDir` plus `CNI_PATH` and calls libcni
  (`NewCNIConfigWithCacheDir`, `AddNetworkList`, `DelNetworkList`) to execute plugin
  binaries from the host's CNI bin directory, as root, with the delegate config on
  stdin.
- **Node filesystem state:** `cmd/thin_entrypoint` writes the Multus configuration
  into `/etc/cni/net.d` and a kubeconfig to `/etc/cni/net.d/multus.d/multus.kubeconfig`
  at mode `0600`, carrying the DaemonSet's service account token; `createKubeConfig`
  rewrites it when the token or CA changes. libcni result caches live under the
  configured `cniDir`.
- **Thick plugin API:** `pkg/server/server.go` serves `/cni`, `/delegate` and
  `/healthz` over a Unix socket (`multus.sock`), chmod `0600`
  (`config.UserRWPermission`). There is no application-level authentication; the
  trust model is filesystem permissions. An optional Prometheus endpoint listens on
  `metricsPort` on all interfaces, which on a `hostNetwork` pod means the node's
  addresses.
- **Kubelet state:** `pkg/checkpoint` reads
  `/var/lib/kubelet/device-plugins/kubelet_internal_checkpoint` and
  `pkg/kubeletclient` dials the kubelet podresources gRPC socket to map resource
  names to the device IDs a pod was allocated.
- **Kubernetes API:** the chart's `multus` ClusterRole grants cluster-wide
  `get`/`list`/`watch` on `network-attachment-definitions`, `get`/`update` on `pods`
  and `pods/status`, and event creation.

There is no application-level authentication, TLS or RBAC inside Multus itself;
access control is delegated to Kubernetes RBAC, the kubelet, and host filesystem
permissions.

### Threat Model

The following scenarios represent the primary security concerns for this project
(including auxiliary/support code):

1. **Cross-namespace network attachment through a pod annotation:** A pod author
   names a `NetworkAttachmentDefinition` in another namespace
   (`other-ns/their-net`) in its networks annotation and is attached to a network
   belonging to a different tenant. `namespaceIsolation` with `globalNamespaces`
   exists to prevent this, and the Helm chart leaves it **off** by default
   (`namespaceIsolation: false` in `charts/multus/values.yaml`). Without it, any
   pod author who can read or guess a NAD name reaches that network.

2. **Delegate CNI execution driven by a NetworkAttachmentDefinition:** A NAD's
   `config` names the plugin binary and supplies its configuration, and Multus
   executes it as root on the node through libcni. Anyone able to create or modify
   a NAD that a pod may reference chooses which host binary runs and with what
   input, which makes NAD write access equivalent to root on every node that
   schedules a referencing pod.

3. **Attacker-influenced paths derived from annotation fields:** Fields taken from
   the pod annotation flow into filesystem paths — most directly the interface name,
   which libcni concatenates into its cache file path. A name containing `/` or
   `..` would steer a root-owned write outside the cache directory, so
   `parsePodNetworkAnnotation` rejects names that are over-long or contain a
   separator or whitespace. Any future field that reaches a path needs the same
   treatment.

4. **Theft of the Multus kubeconfig from the node:** `multus.kubeconfig` sits on the
   host filesystem under `/etc/cni/net.d/multus.d/` and holds a token for a service
   account with cluster-wide pod read and update rights. A container that obtains a
   host mount of the CNI configuration directory, or any local root compromise,
   inherits that credential and can read and modify pods cluster-wide.

5. **Abuse of the thick plugin Unix socket:** `/cni` and `/delegate` on
   `multus.sock` perform CNI operations with no authentication beyond the socket's
   `0600` mode. A node-local process running as root, or any workload granted a host
   mount of the socket directory, can request attachments and detachments for
   arbitrary pods.

6. **Exposure of the metrics endpoint on the host network:** When `metricsPort` is
   set, `cmd/multus-daemon` serves Prometheus metrics on all interfaces. Combined
   with `hostNetwork: true`, that reaches the node's routable addresses unless
   constrained by a firewall or NetworkPolicy, disclosing per-handler request
   patterns.

7. **Disclosure through the Multus log file:** At debug level Multus logs the raw
   pod annotation and the full delegate configuration (for example in
   `parsePodNetworkAnnotation` and `LoadDelegateNetConf`). The chart ships
   `logLevel: verbose` writing to `/var/log/multus.log`. Raising the level, or
   broad read permissions on that path, exposes delegate configuration — which can
   include runtime secrets — to anything that can read the node's logs.

8. **Stale result cache and pod identity confusion:** Multus reconciles CNI DEL and
   garbage-collection requests against its libcni result cache and the pod's UID. A
   cache entry that outlives its pod, or a UID mismatch supplied by the runtime, can
   cause an attachment belonging to one pod to be torn down or reported against
   another; the code warns rather than fails on several of these paths so that a
   delete is never blocked.

### Critical Security Assumptions

- The container runtime and kubelet are trusted and are the only intended callers of
  the Multus CNI binary and of the thick plugin's Unix socket; filesystem permissions
  on `/etc/cni/net.d`, the CNI bin directory and the socket directory enforce that
  boundary.
- Kubernetes RBAC and admission control restrict who may create or modify
  `NetworkAttachmentDefinition` resources. Multus validates the shape of a delegate
  configuration but does not independently authorize which plugin a NAD may run.
- Delegate CNI plugins installed in the host's CNI bin directory are trusted,
  correctly implemented binaries placed there by cluster operators. Multus does not
  verify their provenance, signature or behavior before executing them.
- When tenants share a cluster, operators enable `namespaceIsolation` and set
  `globalNamespaces` deliberately. The default configuration is single-tenant and
  places no restriction on which namespace's networks a pod may select.
- Pod annotations are attacker-controlled, but the Kubernetes API server is trusted
  to report pod and NAD objects faithfully; Multus does not re-verify them against a
  second source.
- Host sysfs, the kubelet checkpoint file and the podresources API report device
  allocations correctly; Multus passes the resulting device IDs to delegates without
  independently confirming that the pod is entitled to that hardware.
- Node-level Kubernetes controls (RBAC, PodSecurity, NetworkPolicy, admission) and
  host OS hardening constrain who can schedule privileged workloads or host-mount the
  paths this DaemonSet uses.
- Dependencies (`github.com/containernetworking/cni`, `k8s.io/client-go`, the
  net-attach-def client library, `google.golang.org/grpc`) are kept updated through
  the project's vulnerability scanning process.

## Deployment Assumptions

- Deployed as a per-node DaemonSet in production Kubernetes clusters (commonly
  `kube-system`), alongside a cluster network CNI plugin that provides the pod's
  default interface.
- Runs as root with `hostNetwork: true` and hostPath mounts for the CNI
  configuration and binary directories, because installing and invoking CNI plugins
  requires them.
- Not internet-facing; exposure is limited to the node, the kubelet control path and
  the Kubernetes API.
- Image provenance and registry access controls are operator-managed; this
  distribution publishes source only, and deployments may pull from private
  registries.

## Helm Chart

The Helm chart in `charts/multus` deploys Multus so that pods can be given more
than one network interface.

**Deployment model: thin plugin only.** The chart's DaemonSet runs
`command: ["/thin_entrypoint"]` and the chart refers nowhere to `multus-daemon`,
thick mode, `socketDir` or `daemon-config`. Kubelet invokes the Multus binary
directly, so the thick plugin's shim, its Unix domain socket and its HTTP server
are never started and threats 5 and 6 above do not arise in a chart deployment.
Switching the chart to thick mode means re-evaluating those two against the code
paths it would enable.

Chart-specific concerns:

- **Registry credentials.** With `dockerConfigSecret.create: true` the chart
  builds a `kubernetes.io/dockerconfigjson` Secret out of Helm values, so a
  leaked values file or broad Secret RBAC exposes registry credentials. The
  default is `false`.
- **ServiceAccount privileges.** The `multus` ClusterRole reads
  NetworkAttachmentDefinitions cluster-wide and can `get` and `update` pods and
  `pods/status`. A stolen token carries those rights everywhere.
- **Namespace isolation.** `namespaceIsolation` defaults to `false` and
  `globalNamespaces` to `default`, so until an operator enables isolation a pod
  may reference a NetworkAttachmentDefinition from any namespace.
- **Image integrity.** The DaemonSet sets `imagePullPolicy: Always`, and unless
  `useImageDigest` is enabled the image is named by tag alone, so a tag that is
  moved or replaced reaches every node on the next pull.

Accepted risks for the chart are recorded in `.security-triage.yaml`.

## Out of Scope

- Misconfiguration of `NetworkAttachmentDefinition` resources, delegate plugin
  settings, or namespace isolation by cluster operators (Multus reflects configured
  policy).
- Vulnerabilities solely in delegate CNI plugins, the container runtime, kubelet, or
  NIC firmware and drivers, unless Multus uniquely amplifies them.
- Reports that assume unrestricted local root on the node without a Multus-specific
  boundary bypass (the DaemonSet is intentionally privileged).
