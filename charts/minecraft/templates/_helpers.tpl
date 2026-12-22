{{/*
Expand the name of the chart.
*/}}
{{- define "minecraft.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "minecraft.edition" -}}
{{- $selectedEdition := lower (toString .Values.edition.selected) }}
{{- $edition := index .Values.edition $selectedEdition }}
{{- if $edition }}
{{ $edition | toYaml }}
{{- else }}
{{- fail (printf "selected edition %s yielded no image" $selectedEdition) }}
{{- end }}
{{- end }}

{{- define "minecraft.fullname_service_hyphen" -}}
{{- $edition := include "minecraft.edition" . | fromYaml }}
{{- printf "%s-service-%s-%s-helm" $edition.shortName (.Values.env.VERSION | replace "." "-") .Values.env.WORLD_NAME | replace "_" "-"  }}
{{- end }}

{{- define "minecraft.world_mount_path" -}}
{{- printf "/opt/minecraft/server/%s" .Values.env.WORLD_NAME }}
{{- end }}

{{- define "minecraft.repository" -}}
{{- $edition := include "minecraft.edition" . | fromYaml }}
{{- printf "%s/%s" .Values.image.repositoryHost $edition.image }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "minecraft.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else if .Values.env.WORLD_NAME }}
{{- $edition := include "minecraft.edition" . | fromYaml }}
{{- printf "%s-%s-%s-helm" $edition.shortName .Values.env.VERSION .Values.env.WORLD_NAME }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "minecraft.motd" -}}
{{- printf "%s-%s" .Values.env.WORLD_NAME .Values.env.VERSION }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "minecraft.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "minecraft.labels" -}}
helm.sh/chart: {{ include "minecraft.chart" . }}
{{ include "minecraft.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "minecraft.selectorLabels" -}}
app.kubernetes.io/name: {{ include "minecraft.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "minecraft.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "minecraft.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{- define "minecraft.pv_local_path" -}}
{{- $root := .root -}}
{{- $storageClass := .storageClass -}}
{{- $selectedEdition := lower (toString $root.Values.edition.selected) }}
{{- printf "%s/minecraft/%s/volumes-%s-%s" (index $root.Values.storageClasses $storageClass).volumeBase $selectedEdition ($root.Values.env.WORLD_NAME | replace "_" "-") $root.Values.env.VERSION }}
{{- end }}