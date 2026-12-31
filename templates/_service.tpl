{{/* Accès au composant dans le cluster */}}
{{- define "library--chart.service" -}}
apiVersion: v1
kind: Service
metadata:
  name: {{ include "library--chart.fullname" . }}
  labels:
    {{- include "library--chart.labels" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - name: http
      port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
  selector:
    {{- include "library--chart.selectorLabels" . | nindent 4 }}
{{- end -}}
