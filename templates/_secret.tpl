{{/* Variables d'environnement sensibles */}}
{{- define "library--chart.secret" -}}
apiVersion: v1
kind: Secret
metadata:
  name: {{ include "library--chart.fullname" . }}
  labels:
    {{- include "library--chart.labels" . | nindent 4 }}
type: Opaque
stringData:
  {{- range $key, $value := .Values.secretEnv }}
  {{ $key }}: {{ $value | toString | quote }}
  {{- end }}
{{- end -}}
