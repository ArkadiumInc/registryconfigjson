{{/*
Expand the name of the chart.
*/}}
{{- define "registry-config-secrets.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "registry-config-secrets.fullname" -}}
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
{{- define "registry-config-secrets.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "registry-config-secrets.labels" -}}
helm.sh/chart: {{ include "registry-config-secrets.chart" . }}
{{ include "registry-config-secrets.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "registry-config-secrets.selectorLabels" -}}
app.kubernetes.io/name: {{ include "registry-config-secrets.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "registry-config-secrets.serviceAccountName" -}}
{{- if .Values.rbac.serviceAccount.create }}
{{- default (include "registry-config-secrets.fullname" .) .Values.rbac.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.rbac.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Generate dockerconfigjson for a registry
*/}}
{{- define "registry-config-secrets.dockerconfigjson" -}}
{{- $auth := printf "%s:%s" .username .password | b64enc }}
{{- $config := printf "{\"auths\":{\"%s\":{\"username\":\"%s\",\"password\":\"%s\",\"email\":\"%s\",\"auth\":\"%s\"}}}" .registry .username .password .email $auth }}
{{- $config | b64enc }}
{{- end }}

{{/*
Generate registry secret name
*/}}
{{- define "registry-config-secrets.secretName" -}}
{{- if .secretName }}
{{- .secretName }}
{{- else }}
{{- printf "%s-%s" (include "registry-config-secrets.fullname" $) .name }}
{{- end }}
{{- end }}
