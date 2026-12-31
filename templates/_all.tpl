{{/* Point d'entrée : toutes les ressources d'un composant */}}
{{- define "library--chart.all" -}}
{{- include "library--chart.init" . }}
---
{{ include "library--chart.configmap" . }}
{{- if .Values.files }}
---
{{ include "library--chart.files" . }}
{{- end }}
{{- if .Values.secretEnv }}
---
{{ include "library--chart.secret" . }}
{{- end }}
---
{{ include "library--chart.service" . }}
---
{{ include "library--chart.deployment" . }}
{{- if .Values.postgresql.enabled }}
---
{{ include "library--chart.postgresql" . }}
{{- end }}
{{- if .Values.ingress.enabled }}
---
{{ include "library--chart.ingress" . }}
{{- end }}
{{- end -}}
