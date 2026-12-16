{{/*
Expand the name of the chart.
*/}}
{{- define "k8s-image-swapper.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "k8s-image-swapper.fullname" -}}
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
{{- define "k8s-image-swapper.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "k8s-image-swapper.labels" -}}
helm.sh/chart: {{ include "k8s-image-swapper.chart" . }}
{{ include "k8s-image-swapper.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- if .Values.commonLabels }}
{{- range $index, $content := .Values.commonLabels }}
{{ $index }}: {{ tpl $content $ }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "k8s-image-swapper.selectorLabels" -}}
app.kubernetes.io/name: {{ include "k8s-image-swapper.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- if contains "/job-patch/" .Template.Name }}
app.kubernetes.io/component: job-patch
{{- else }}
app.kubernetes.io/component: app
{{- end }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "k8s-image-swapper.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "k8s-image-swapper.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Image reference for the certificate jobs, pinned by digest when patch.image.sha is set
*/}}
{{- define "k8s-image-swapper.patchImage" -}}
{{- if .Values.patch.image.sha -}}
{{ .Values.patch.image.repository }}:{{ .Values.patch.image.tag }}@sha256:{{ .Values.patch.image.sha | trimPrefix "sha256:" }}
{{- else -}}
{{ .Values.patch.image.repository }}:{{ .Values.patch.image.tag }}
{{- end -}}
{{- end }}

{{/*
Returns "true" when self-healing is enabled in the k8s-image-swapper config, otherwise an empty string.
*/}}
{{- define "k8s-image-swapper.selfHealing" -}}
{{- $selfHealing := (.Values.config | default dict).selfHealing | default dict -}}
{{- if $selfHealing.enabled -}}true{{- end -}}
{{- end }}
