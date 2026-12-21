{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "radar-self-enrolment-ui.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Return the proper image name
*/}}
{{- define "radar-self-enrolment-ui.image" -}}
{{ include "common.images.image" (dict "imageRoot" .Values.image "global" .Values.global "chart" .Chart ) }}
{{- end -}}

{{/*
Return the proper Docker Image Registry Secret Names
*/}}
{{- define "radar-self-enrolment-ui.imagePullSecrets" -}}
{{- include "common.images.pullSecrets" (dict "images" (list .Values.image) "global" .Values.global) -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "radar-self-enrolment-ui.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "radar-self-enrolment-ui.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "radar-self-enrolment-ui.labels" -}}
app.kubernetes.io/name: {{ include "radar-self-enrolment-ui.name" . }}
helm.sh/chart: {{ include "radar-self-enrolment-ui.chart" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Selector labels
*/}}
{{- define "radar-self-enrolment-ui.selectorLabels" -}}
app.kubernetes.io/name: {{ include "radar-self-enrolment-ui.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Create a secret name which can be overridden.
*/}}
{{- define "radar-self-enrolment-ui.secretname" -}}
{{- if .Values.secret.nameOverride -}}
{{- .Values.secret.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{ include "radar-self-enrolment-ui.fullname" . }}
{{- end -}}
{{- end -}}

{{/*
Set value from existing secret if defined
I tried using "common.secrets.password.manage" but it gives errors on helm upgrades.
Arguments (dict):
- secret: the name of the secret
- key: the key in the secret
- contxt: global/root helm context
*/}}
{{- define "radar-self-enrolment-ui.secret.value" -}}
{{- $secretObj := (lookup "v1" "Secret" .context.Release.Namespace .secret) | default dict }}
{{- $secretData := (get $secretObj "data") | default dict }}
{{- get $secretData .key | b64dec }}
{{- end -}}

{{/*
Auth app (apps/auth): login/consent UI, token hook and the portal's internal
account API. It is the only component with Ory access.
*/}}
{{- define "radar-self-enrolment-ui.auth.name" -}}
{{- printf "%s-auth" (include "radar-self-enrolment-ui.name" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "radar-self-enrolment-ui.auth.fullname" -}}
{{- printf "%s-auth" (include "common.names.fullname" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "radar-self-enrolment-ui.auth.selectorLabels" -}}
app.kubernetes.io/name: {{ include "radar-self-enrolment-ui.auth.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: auth
{{- end -}}

{{- define "radar-self-enrolment-ui.auth.labels" -}}
{{ include "radar-self-enrolment-ui.auth.selectorLabels" . }}
helm.sh/chart: {{ include "radar-self-enrolment-ui.chart" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/* Auth image; tag and digest default to the portal's (both are built from the same commit) */}}
{{- define "radar-self-enrolment-ui.auth.image" -}}
{{- $root := deepCopy .Values.authApp.image -}}
{{- if not $root.tag }}{{- $_ := set $root "tag" .Values.image.tag -}}{{- end -}}
{{- if and (not $root.digest) (not .Values.authApp.image.tag) }}{{- $_ := set $root "digest" .Values.image.digest -}}{{- end -}}
{{ include "common.images.image" (dict "imageRoot" $root "global" .Values.global "chart" .Chart ) }}
{{- end -}}

{{- define "radar-self-enrolment-ui.auth.imagePullSecrets" -}}
{{- include "common.images.pullSecrets" (dict "images" (list .Values.authApp.image) "global" .Values.global) -}}
{{- end -}}

{{/* Base path with a leading slash, e.g. "/study" */}}
{{- define "radar-self-enrolment-ui.basePath" -}}
{{- printf "/%s" (trimAll "/" .Values.basePath) -}}
{{- end -}}

{{/* In-cluster URL of the auth app, used by the portal */}}
{{- define "radar-self-enrolment-ui.portal.internalUrl" -}}
{{- printf "http://%s:%v" (include "common.names.fullname" .) .Values.service.port -}}
{{- end -}}

{{- define "radar-self-enrolment-ui.auth.internalUrl" -}}
{{- printf "http://%s:%v" (include "radar-self-enrolment-ui.auth.fullname" .) .Values.authApp.service.port -}}
{{- end -}}
