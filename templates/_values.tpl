{{/*
Valeurs par défaut communes. Helm range les valeurs de la library sous sa clé (.Values.library--chart) :
elles sont remontées à la racine, puis surchargées par celles du composant et de l'environnement.
*/}}
{{- define "library--chart.init" -}}
{{- $defaults := index .Values "library--chart" | default dict -}}
{{- if $defaults -}}
{{- $own := omit .Values "library--chart" -}}
{{- $_ := set . "Values" (mustMergeOverwrite (deepCopy $defaults) (deepCopy $own)) -}}
{{- end -}}
{{- include "library--chart.database.check" . -}}
{{- end -}}
