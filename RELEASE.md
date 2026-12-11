# Releases

## Version numbering

A release carries the version of the Helm chart in `charts/multus`, for example
1.1.0. [CHANGELOG.md](CHANGELOG.md) names the upstream Multus CNI release and
commit that each release is based on.

## Release branches

- `nais` is the development line. It carries the next minor version with a
  `-pr` suffix, for example 1.2.0-pr, until that release is cut.
- `nais-release-<major>.<minor>` carries the releases of one minor version, for
  example `nais-release-1.1` for 1.1.0 and the 1.1 patch releases after it. It is cut from
  `nais` and never rebased. Each release is tagged `nais-v<version>`, for
  example `nais-v1.1.0`.

## What a release contains

Source only: the Go code, the image build in `deployments/Dockerfile` and the
chart in `charts/multus`. No images, binaries or packaged charts are published;
[BUILD.md](BUILD.md) shows how to build them.

## Version files

A release changes these places:

| Place | What changes |
|---|---|
| `charts/multus/Chart.yaml` | `version` and `appVersion` |
| `charts/multus/README.md` | the version badges; regenerate it with `helm-docs` |
| `charts/multus/CHANGELOG.md` | a section for the release |
| `CHANGELOG.md` | a section for the release, with its upstream baseline |

## Release cadence

Releases follow the upstream releases they are based on and the fixes that
NVIDIA ships; there is no fixed calendar.

## Supported versions

Fixes go into the newest release only. Earlier releases receive no further
fixes, so upgrade to the newest release.

## Who cuts a release

The NVIDIA team that maintains this distribution cuts releases from `nais`,
after review and CI.
