{{/* application.yml de l'environnement */}}
{{- define "library--chart.configmap" -}}
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "library--chart.fullname" . }}
  labels:
    {{- include "library--chart.labels" . | nindent 4 }}
data:
  application.yml: |
    {{- .Values.applicationConfig | nindent 4 }}
{{- end -}}

{{/* Fichiers supplémentaires de l'environnement */}}
{{- define "library--chart.files" -}}
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "library--chart.fullname" . }}-files
  labels:
    {{- include "library--chart.labels" . | nindent 4 }}
data:
  {{- range $name, $content := .Values.files }}
  {{ $name }}: |
    {{- $content | nindent 4 }}
  {{- end }}
{{- end -}}
