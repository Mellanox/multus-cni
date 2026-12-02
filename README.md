# Multus-CNI

[![Build][build-badge]][build-url]
[![License][apache2-badge]][apache2-url]

[build-badge]: https://github.com/Mellanox/multus-cni/actions/workflows/build.yml/badge.svg?branch=nais
[build-url]: https://github.com/Mellanox/multus-cni/actions/workflows/build.yml?query=branch%3Anais
[apache2-badge]: https://img.shields.io/badge/License-Apache%202.0-blue.svg
[apache2-url]: https://opensource.org/licenses/Apache-2.0
[upstream]: https://github.com/k8snetworkplumbingwg/multus-cni

Multus CNI enables attaching multiple network interfaces to pods in Kubernetes.

The `nais` and `nais-release-*` branches carry NVIDIA's distribution of
that project for NVIDIA Cloud Partners (NCPs) and independent software vendors
(ISVs) building networking on NVIDIA infrastructure: the upstream code at
release v4.2.4 plus NVIDIA modifications. See [NOTICE](NOTICE) for the
relationship to the upstream baseline.

### What these branches are not

- **Not the upstream project.** Upstream lives at
  [k8snetworkplumbingwg/multus-cni][upstream], where the community develops,
  reviews, and releases Multus CNI.
- **Not a vendor-neutral build.** It is built and validated for NVIDIA
  platforms. If you want a general-purpose Multus CNI, build from upstream.

## Capabilities

Multus CNI is a meta-plugin: it calls other CNI plugins to attach additional
network interfaces to a pod, as described below. This distribution adds:

- A Helm chart, [`charts/multus`](charts/multus), that deploys Multus as a thin
  plugin DaemonSet. The DaemonSet runs `/thin_entrypoint` with a Multus
  configuration file that the chart renders from its values. The chart's README
  lists the values and shows how to install it from a checkout of this
  branch.
- Kubeconfig refresh for a named configuration file: `thin_entrypoint` rewrites
  the kubeconfig that Multus uses when the pod's service account token or CA
  changes, for a configuration file it is given as well as for
  `--multus-conf-file=auto`, unless `--skip-config-watch` is set.
- An image build on the NVIDIA distroless Go base,
  [`deployments/Dockerfile`](deployments/Dockerfile), and dependency updates.
  [CHANGELOG.md](CHANGELOG.md) lists them.

## How it works

Multus CNI is a container network interface (CNI) plugin for Kubernetes that enables attaching multiple network interfaces to pods. Typically, in Kubernetes each pod only has one network interface (apart from a loopback) -- with Multus you can create a multi-homed pod that has multiple interfaces. This is accomplished by Multus acting as a "meta-plugin", a CNI plugin that can call multiple other CNI plugins.

Multus CNI follows the [Kubernetes Network Custom Resource Definition De-facto Standard](https://github.com/k8snetworkplumbingwg/multi-net-spec) to provide a standardized method by which to specify the configurations for additional network interfaces. This standard is put forward by the Kubernetes [Network Plumbing Working Group](https://github.com/k8snetworkplumbingwg/community).

### Multi-Homed pod

Here's an illustration of the network interfaces attached to a pod, as provisioned by Multus CNI. The diagram shows the pod with three interfaces: `eth0`, `net0` and `net1`. `eth0` connects kubernetes cluster network to connect with kubernetes server/services (e.g. kubernetes api-server, kubelet and so on). `net0` and `net1` are additional network attachments and connect to other networks by using [other CNI plugins](https://kubernetes.io/docs/concepts/extend-kubernetes/compute-storage-net/network-plugins/) (e.g. vlan/vxlan/ptp).

![multus-pod-image](docs/images/multus-pod-image.svg)

## Quickstart Installation Guide

The quickstart installation method for Multus requires that you have first installed a Kubernetes CNI plugin to serve as your pod-to-pod network, which we refer to as your "default network" (a network interface that every pod will be created with). Each network attachment created by Multus will be in addition to this default network interface. For more detail on installing a default network CNI plugin, refer to our [quick-start guide](docs/quickstart.md).

Clone this GitHub repository, and apply a daemonset which installs Multus using `kubectl`. From the root directory of the clone, apply the daemonset YAML file:

```
cat ./deployments/multus-daemonset-thick.yml | kubectl apply -f -
```

This will configure your systems to be ready to use Multus CNI, but, to get started with adding additional interfaces to your pods, refer to our complete [quick-start guide](docs/quickstart.md)

## Thin Plugin v.s Thick Plugin

With the multus 4.0 release, we introduce a new client/server-style plugin deployment. This new deployment is called ['thick plugin'](docs/thick-plugin.md), in contrast to deployments in previous versions, which is now called a 'thin plugin'. The new thick plugin consists of two binaries, multus-daemon and multus-shim CNI plugin. The 'multus-daemon' will be deployed to all nodes as a local agent and supports additional features, such as metrics, which were not available with the 'thin plugin' deployment before. Due to these additional features, the 'thick plugin' comes with the trade-off of consuming more resources than the 'thin plugin'.

We recommend using the thick plugin in most environments, but if you wish to run the thin plugin, or are in a resource-constrained environment, you may do so with:

```
cat ./deployments/multus-daemonset.yml | kubectl apply -f -
```

## Additional Installation Options

In addition to the [quick-start guide](docs/quickstart.md), you may:

- Download binaries from [release page](https://github.com/k8snetworkplumbingwg/multus-cni/releases)
- By Docker image from [GitHub Container Registry](https://github.com/orgs/k8snetworkplumbingwg/packages/container/package/multus-cni)
- Or, roll-your-own and build from source
  - See [Development](docs/development.md)

## Comprehensive Documentation

- [How to use](docs/how-to-use.md)
- [Quick Start Guide](docs/quickstart.md)
- [Configuration](docs/configuration.md)
- [Development and Support Information](docs/development.md)
- [Thick Plugin](docs/thick-plugin.md)
- [Building multus-cni](BUILD.md)
- [Contributing](CONTRIBUTING.md)
- [Security policy and threat model](SECURITY.md)
- [Governance](GOVERNANCE.md)
- [Releases](RELEASE.md)
- [Changelog](CHANGELOG.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)

## Versions and releases

Releases on these branches carry the version of the Helm chart in
[`charts/multus`](charts/multus). The first, 1.0.11, is based on upstream Multus
CNI v4.2.4; its branch is `nais-release-1.0` and its tag `release-1.0.11`. [CHANGELOG.md](CHANGELOG.md)
names the upstream baseline of each release, and [RELEASE.md](RELEASE.md)
describes how releases are cut.

## Contact Us

These branches accept issues but not pull requests. See
[CONTRIBUTING.md](CONTRIBUTING.md) for how to report a problem and where to send
changes.

- **A problem with this distribution**, including the Helm chart and the changes
  in [CHANGELOG.md](CHANGELOG.md): open an
  [issue](https://github.com/Mellanox/multus-cni/issues).
- **A security vulnerability**: follow [SECURITY.md](SECURITY.md). Never use a
  public issue or pull request.
- **A question about Multus CNI itself, or a change to propose**: the upstream
  project is the place for it — ask in `#general` in the
  [NPWG Slack](https://npwg-team.slack.com/)
  ([invite](https://join.slack.com/t/npwg-team/shared_invite/zt-1u2vmsn2b-tKdOokdPY73zn9B32JoAOg))
  or open an issue [upstream](https://github.com/k8snetworkplumbingwg/multus-cni/issues).
