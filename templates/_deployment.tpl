{{/* Pod du composant */}}
{{- define "library--chart.deployment" -}}
{{- $databaseHost := include "library--chart.database.host" . }}
{{- $databasePort := include "library--chart.database.port" . }}
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "library--chart.fullname" . }}
  labels:
    {{- include "library--chart.labels" . | nindent 4 }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      {{- include "library--chart.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "library--chart.labels" . | nindent 8 }}
      annotations:
        # Un changement de configuration ou de secret redémarre les pods
        checksum/config: {{ include "library--chart.configmap" . | sha256sum }}
        {{- if .Values.secretEnv }}
        checksum/secret: {{ include "library--chart.secret" . | sha256sum }}
        {{- end }}
        {{- if .Values.files }}
        checksum/files: {{ include "library--chart.files" . | sha256sum }}
        {{- end }}
        {{- with .Values.podAnnotations }}
        {{- toYaml . | nindent 8 }}
        {{- end }}
    spec:
      {{- with .Values.imagePullSecrets }}
      imagePullSecrets:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      automountServiceAccountToken: false
      securityContext:
        {{- toYaml .Values.podSecurityContext | nindent 8 }}
      {{- if $databaseHost }}
      initContainers:
        # Attend que la base réponde, au lieu de faire redémarrer l'appli en boucle.
        # -U obligatoire : l'UID de l'appli n'existe pas dans l'image postgres (sinon « no attempt »)
        - name: wait-for-database
          image: {{ include "library--chart.postgresql.image" . | quote }}
          imagePullPolicy: {{ .Values.postgresql.image.pullPolicy }}
          command: ["sh", "-c", "until pg_isready -h {{ $databaseHost }} -p {{ $databasePort }} -U postgres; do echo 'base pas encore prête'; sleep 3; done"]
          securityContext:
            {{- toYaml .Values.securityContext | nindent 12 }}
          resources:
            requests:
              cpu: 10m
              memory: 16Mi
            limits:
              memory: 32Mi
      {{- end }}
      containers:
        - name: {{ .Chart.Name }}
          image: {{ include "library--chart.image" . | quote }}
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          securityContext:
            {{- toYaml .Values.securityContext | nindent 12 }}
          ports:
            - name: http
              containerPort: 8080
              protocol: TCP
          {{- if or .Values.env $databaseHost }}
          env:
            {{- if and $databaseHost (not (hasKey .Values.env "DB_URL")) }}
            - name: DB_URL
              value: {{ printf "jdbc:postgresql://%s:%s/%s" $databaseHost $databasePort (include "library--chart.database.name" .) | quote }}
            {{- end }}
            {{- range $key, $value := .Values.env }}
            - name: {{ $key }}
              value: {{ $value | toString | quote }}
            {{- end }}
          {{- end }}
          {{- if .Values.secretEnv }}
          envFrom:
            - secretRef:
                name: {{ include "library--chart.fullname" . }}
          {{- end }}
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: {{ .Values.probes.startup.periodSeconds }}
            failureThreshold: {{ .Values.probes.startup.failureThreshold }}
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: {{ .Values.probes.liveness.periodSeconds }}
            failureThreshold: {{ .Values.probes.liveness.failureThreshold }}
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: http
            periodSeconds: {{ .Values.probes.readiness.periodSeconds }}
            failureThreshold: {{ .Values.probes.readiness.failureThreshold }}
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
          volumeMounts:
            # Lu automatiquement par Spring Boot (répertoire de travail /application)
            - name: config
              mountPath: /application/config
              readOnly: true
            {{- if .Values.files }}
            - name: files
              mountPath: {{ .Values.filesMountPath }}
              readOnly: true
            {{- end }}
            # Système de fichiers en lecture seule : seul /tmp est inscriptible
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: config
          configMap:
            name: {{ include "library--chart.fullname" . }}
        {{- if .Values.files }}
        - name: files
          configMap:
            name: {{ include "library--chart.fullname" . }}-files
        {{- end }}
        - name: tmp
          emptyDir: {}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
{{- end -}}
