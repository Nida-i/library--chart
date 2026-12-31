{{/* Nom complet des ressources : <release>-nida-i, ou <release> s'il contient déjà le nom du chart */}}
{{- define "library--chart.fullname" -}}
{{- if contains .Chart.Name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "library--chart.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "library--chart.labels" -}}
{{ include "library--chart.selectorLabels" . }}
app.kubernetes.io/version: {{ .Values.image.tag | default .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" }}
{{- end -}}

{{- define "library--chart.image" -}}
{{- $repository := .Values.image.repository | default (printf "ghcr.io/nida-i/%s" .Chart.Name) -}}
{{- printf "%s:%s" $repository (.Values.image.tag | default .Chart.AppVersion) -}}
{{- end -}}

{{/* Postgres embarqué (postgresql.enabled) */}}
{{- define "library--chart.postgresql.fullname" -}}
{{- printf "%s-postgresql" (include "library--chart.fullname" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "library--chart.postgresql.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}-postgresql
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "library--chart.postgresql.image" -}}
{{- printf "%s:%s" .Values.postgresql.image.repository .Values.postgresql.image.tag -}}
{{- end -}}

{{/* Nom de la base : celui du composant par défaut, sans tirets (api--club -> api_club) */}}
{{- define "library--chart.database.name" -}}
{{- $configured := ternary .Values.postgresql.database .Values.externalDatabase.name (.Values.postgresql.enabled | default false) -}}
{{- $configured | default (regexReplaceAll "-+" .Chart.Name "_") -}}
{{- end -}}

{{- define "library--chart.database.host" -}}
{{- if .Values.postgresql.enabled -}}
{{- include "library--chart.postgresql.fullname" . -}}
{{- else -}}
{{- .Values.externalDatabase.host -}}
{{- end -}}
{{- end -}}

{{- define "library--chart.database.port" -}}
{{- ternary 5432 (int .Values.externalDatabase.port) (.Values.postgresql.enabled | default false) -}}
{{- end -}}

{{/* Échoue au rendu si la configuration de la base est incohérente */}}
{{- define "library--chart.database.check" -}}
{{- if and .Values.postgresql.enabled .Values.externalDatabase.host -}}
{{- fail "postgresql.enabled et externalDatabase.host s'excluent : choisir la base embarquée ou une base existante" -}}
{{- end -}}
{{- if include "library--chart.database.host" . -}}
{{- $_ := required "une base de données exige secretEnv.DB_USERNAME" .Values.secretEnv.DB_USERNAME -}}
{{- $_ := required "une base de données exige secretEnv.DB_PASSWORD" .Values.secretEnv.DB_PASSWORD -}}
{{- end -}}
{{- end -}}
