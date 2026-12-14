{{- define "manyfold-wrapper.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}-wrapper
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}
