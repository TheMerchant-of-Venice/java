{{- define "myapp.fullname" -}}
{{- .Chart.Name -}}
{{- end -}}

{{- define "myapp.labels" -}}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: Helm
{{- end -}}
