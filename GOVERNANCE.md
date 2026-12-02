# Governance

The `nais` and `nais-release-*` branches carry NVIDIA's distribution of
[Multus CNI](https://github.com/k8snetworkplumbingwg/multus-cni). Decisions fall into two scopes.

## The upstream project

Design, code review and releases of Multus CNI happen upstream, under the
upstream project's own process. Its maintainers are listed in
[MAINTAINERS.md](MAINTAINERS.md). Proposals and code changes go there; see
[CONTRIBUTING.md](CONTRIBUTING.md).

Upstream does not publish a written process for adding or removing
maintainers. MAINTAINERS.md lists the people who merged pull requests upstream
in the twelve months before a release, and it is refreshed with each release:
people who have stopped merging are removed and new ones are added.

## This distribution

The NVIDIA team that maintains this distribution decides what each release
contains: the upstream release it is based on, the NVIDIA changes it carries
(summarized in [CHANGELOG.md](CHANGELOG.md)), and the Helm chart and image
definitions. These decisions are made inside NVIDIA, not through a public
process, and these branches have no external maintainers.

- Releases are cut as described in [RELEASE.md](RELEASE.md).
- Issues about a release are triaged on a best-effort basis by the owner named
  in [CODEOWNERS](CODEOWNERS).
- Security reports are handled by NVIDIA PSIRT; see [SECURITY.md](SECURITY.md).
- Conduct reports go to the contact in [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

### Owner

The NVIDIA team that maintains this distribution appoints the owner from its own
members, and the owner is named in [CODEOWNERS](CODEOWNERS). When ownership
changes, the team updates CODEOWNERS in the next release and the previous owner
is removed.
