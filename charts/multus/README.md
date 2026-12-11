# multus

-----------------------

![Version: 1.2.0-pr](https://img.shields.io/badge/Version-1.2.0--pr-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 2026-12.commitID](https://img.shields.io/badge/AppVersion-2026--12.commitID-informational?style=flat-square)

**Homepage:** <https://github.com/k8snetworkplumbingwg/multus-cni>

## Source Code

* <https://github.com/Mellanox/multus-cni/tree/nais>
* <https://github.com/k8snetworkplumbingwg/multus-cni>

Multus CNI is a container network interface (CNI) plugin for Kubernetes that
enables attaching multiple network interfaces to pods. Typically, in Kubernetes
each pod only has one network interface (apart from a loopback) -- with Multus
you can create a multi-homed pod that has multiple interfaces. This is
accomplished by Multus acting as a "meta-plugin", a CNI plugin that can call
multiple other CNI plugins.

Multus CNI follows the [Kubernetes Network Custom Resource Definition De-facto
Standard](https://docs.google.com/document/d/1Ny03h6IDVy_e_vmElOqR7UdTPAG_RNydhVE1Kx54kFQ/edit) to provide a standardized method by which to specify the
configurations
for additional network interfaces. This standard is put forward by the
Kubernetes Network Plumbing Working Group.

For more information see: https://github.com/k8snetworkplumbingwg/multus-cni

Installation
-----------------------

The chart is in the `charts/multus` directory of this branch. Copy its values.yaml, edit
the copy per deployment requirements and install the chart with it.
`imageRepositoryPrefix` is required unless `image.repository` includes a registry host, and
the chart has no default image tag: set `image.tag`.

```text
cp charts/multus/values.yaml my-values.yaml
# modify my-values.yaml per deployment requirements
helm install multus charts/multus -f my-values.yaml
```

Upgrading
-----------------------

To move to another version of the chart, check out that version and run 'helm upgrade'
instead of 'helm install'. To update a value of an installed chart, edit my-values.yaml
and run the same command.

```text
helm upgrade multus charts/multus -f my-values.yaml
```
-------

## Values

<table>
	<thead>
		<th>Key</th>
		<th>Type</th>
		<th>Default</th>
		<th>Description</th>
	</thead>
	<tbody>
		<tr>
			<td>clusterDefaultNad</td>
			<td>string</td>
			<td><pre lang="json">
""
</pre>
</td>
			<td>deprecated: use global.clusterDefaultNad, which wins when both are set</td>
		</tr>
		<tr>
			<td>dockerConfigSecret.auth</td>
			<td>string</td>
			<td><pre lang="">
""
</pre>
</td>
			<td>base64 encoded username:password credentials to pull all the multus K8s component's container images</td>
		</tr>
		<tr>
			<td>dockerConfigSecret.create</td>
			<td>bool</td>
			<td><pre lang="json">
false
</pre>
</td>
			<td>creates a k8s dockerconfigjson secret named imagePullSecretName using the registry and auth information</td>
		</tr>
		<tr>
			<td>dockerConfigSecret.registry</td>
			<td>string</td>
			<td><pre lang="json">
""
</pre>
</td>
			<td>name of the container registry hosting the images</td>
		</tr>
		<tr>
			<td>global.clusterDefaultNad</td>
			<td>string</td>
			<td><pre lang="">
"default/cluster-network"
</pre>
</td>
			<td>namespace/name of the NetworkAttachmentDefinition that multus delegates every pod's cluster network to. Its namespace becomes multusNamespace in the CNI configuration.</td>
		</tr>
		<tr>
			<td>global.imageRepositoryPrefix</td>
			<td>string</td>
			<td><pre lang="json">
""
</pre>
</td>
			<td>registry/project prepended to image.repository when it does not include a registry host</td>
		</tr>
		<tr>
			<td>globalNamespaces</td>
			<td>string</td>
			<td><pre lang="json">
"default"
</pre>
</td>
			<td>global namespaces accessible from all namespaces when namespace isolation is enabled</td>
		</tr>
		<tr>
			<td>image</td>
			<td>object</td>
			<td><pre lang="json">
{
  "repository": "multus-cni",
  "sha256": "",
  "tag": ""
}
</pre>
</td>
			<td>multus container image. Each deployment sets the tag, and the digest when useImageDigest is true.</td>
		</tr>
		<tr>
			<td>imagePullSecretName</td>
			<td>string</td>
			<td><pre lang="json">
""
</pre>
</td>
			<td>name of the secret used to pull container images used by multus pods</td>
		</tr>
		<tr>
			<td>namespace</td>
			<td>string</td>
			<td><pre lang="json">
"kube-system"
</pre>
</td>
			<td>namespace where all the multus' resources must be deployed</td>
		</tr>
		<tr>
			<td>namespaceIsolation</td>
			<td>bool</td>
			<td><pre lang="json">
false
</pre>
</td>
			<td>enable namespace isolation in CNI configuration</td>
		</tr>
		<tr>
			<td>nodeSelector</td>
			<td>object</td>
			<td><pre lang="">
""
</pre>
</td>
			<td>set the nodeSelector to run the multus pods on</td>
		</tr>
		<tr>
			<td>readinessIndicatorFile</td>
			<td>string</td>
			<td><pre lang="json">
"/etc/cni/net.d/10-ovn-kubernetes.conf"
</pre>
</td>
			<td>CNI configuration file of the default network; multus waits for it before handling a pod</td>
		</tr>
		<tr>
			<td>resources</td>
			<td>object</td>
			<td><pre lang="json">
{
  "limits": {
    "cpu": "100m",
    "memory": "50Mi"
  },
  "requests": {
    "cpu": "100m",
    "memory": "50Mi"
  }
}
</pre>
</td>
			<td>resource requests and limits of the multus container; keep requests equal to limits so the pod stays in the Guaranteed QoS class. The memory limit also has to hold the page cache of the multus binary that the container copies to the host at start; if that copy is OOMKilled, raise the memory request and limit together</td>
		</tr>
		<tr>
			<td>useImageDigest</td>
			<td>bool</td>
			<td><pre lang="json">
false
</pre>
</td>
			<td>pin the image by appending the "@sha256:" digest prefix and image.sha256 to the tag</td>
		</tr>
	</tbody>
</table>

