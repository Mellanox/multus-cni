# Contributing to this distribution

**The `nais` and `nais-release-*` branches do not accept pull requests.**
There are three routes:

1. **To contribute a change**, send it to the
   [upstream project](https://github.com/k8snetworkplumbingwg/multus-cni).

   Changes accepted upstream can reach a later release when `nais` is
   rebased onto a newer upstream baseline.
2. **To report a problem with this distribution**, including the Helm chart and
   the NVIDIA changes listed in [CHANGELOG.md](CHANGELOG.md), open an
   [issue](https://github.com/Mellanox/multus-cni/issues).

   If you attach a patch, sign off its commits with `git commit -s`, which
   certifies the [Developer Certificate of Origin](https://developercertificate.org/).
3. **To report a security vulnerability**, follow [SECURITY.md](SECURITY.md).

   Never use a public issue or pull request.

Participation is governed by the [Code of Conduct](CODE_OF_CONDUCT.md).

## Contributing upstream

See upstream [CONTRIBUTING.md](https://github.com/k8snetworkplumbingwg/multus-cni/blob/master/CONTRIBUTING.md).
Upstream's maintainers are listed in [MAINTAINERS.md](MAINTAINERS.md).

## Review on these branches

There is no pull request review here. Issues are triaged on a best-effort basis
by the owner named in [CODEOWNERS](CODEOWNERS), and NVIDIA's own changes are
reviewed inside NVIDIA before a release is published (see
[GOVERNANCE.md](GOVERNANCE.md)).

## Building and testing locally

To build this distribution and run the same checks as CI before you open an
issue, see [BUILD.md](BUILD.md).
