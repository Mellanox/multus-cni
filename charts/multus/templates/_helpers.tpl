{{- /*
SPDX-FileCopyrightText: Copyright (c) 2026 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
SPDX-License-Identifier: Apache-2.0
*/ -}}
{{/*
Expand the name of the chart.
*/}}
{{- define "multus.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "multus.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "multus.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "multus.labels" -}}
helm.sh/chart: {{ include "multus.chart" . }}
{{ include "multus.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "multus.selectorLabels" -}}
app.kubernetes.io/name: {{ include "multus.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create dockerconfigjson to access container registry
*/}}
{{- define "multus.dockerconfigjson" -}}
{{- dict "auths" (dict .registry (dict "auth" .auth)) | toJson }}
{{- end }}

{{/*
multus.getClusterDefaultNad returns the cluster wide default net-attach-def from
global.clusterDefaultNad, else from the deprecated top-level clusterDefaultNad
*/}}
{{- define "multus.getClusterDefaultNad" }}
{{- $clusterDefaultNad := coalesce (.Values.global | default dict).clusterDefaultNad .Values.clusterDefaultNad "default/cluster-network" }}
{{- if not (regexMatch "^[^/]+/[^/]+$" $clusterDefaultNad) }}
  {{- fail "clusterDefaultNad must be in the format of namespace/name" }}
{{- end }}
{{- print $clusterDefaultNad }}
{{- end }}

{{/*
Generate full container image string by combining repository, tag and possible sha256 signature.
When image.repository has no registry host, global.imageRepositoryPrefix is prepended to it,
allowing the same image name and tag to be relocated to another registry/project.
When useImageDigest is true, image.sha256 is appended as "@sha256:<digest>".
*/}}
{{- define "multus.generateContainerImageString" -}}
  {{- $image := .Values.image | default dict }}
  {{- if not (and $image.repository $image.tag) }}
    {{- fail "image requires repository and tag" }}
  {{- end }}
  {{- $repository := $image.repository }}
  {{- /* A first path segment carrying a "." or a ":" (or spelled "localhost") is a
         registry host, so the repository is already fully qualified and callers
         passing one must not have the prefix prepended on top of it. */}}
  {{- $host := splitList "/" $repository | first }}
  {{- if not (or (contains "." $host) (contains ":" $host) (eq $host "localhost")) }}
    {{- $prefix := required "global.imageRepositoryPrefix is required unless image.repository includes a registry host" .Values.global.imageRepositoryPrefix | trimSuffix "/" }}
    {{- $repository = printf "%s/%s" $prefix $repository }}
  {{- end }}
  {{- $imageString := printf "%s:%s" $repository $image.tag }}
  {{- if .Values.useImageDigest | default false }}
    {{- $sha256 := $image.sha256 | toString | trimPrefix "sha256:" }}
    {{- if not (regexMatch "^[a-f0-9]{64}$" $sha256) }}
      {{- fail "image.sha256 must be a 64-character hex digest when useImageDigest is true" }}
    {{- end }}
    {{- $imageString = printf "%s@sha256:%s" $imageString $sha256 }}
  {{- end }}
  {{- trim $imageString }}
{{- end }}
