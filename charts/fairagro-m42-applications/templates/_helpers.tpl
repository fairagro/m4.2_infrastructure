{{/*
Child Application targetRevision: optional lock_children_to_revision overrides
the per-app *_revision string while still using that key for enable/disable
(null/empty disables the Application).
*/}}
{{- define "fairagro-m42-applications.childRevision" -}}
{{- $lock := .root.Values.lock_children_to_revision -}}
{{- $rev := index .root.Values .key -}}
{{- if $lock -}}
{{- $lock -}}
{{- else -}}
{{- $rev -}}
{{- end -}}
{{- end -}}

{{/*
Subscribe annotations for Argo CD Notifications email service (misc self-service).
Renders nothing when notifications.enabled is false.
*/}}
{{- define "fairagro-m42-applications.notificationAnnotations" -}}
{{- if .Values.notifications.enabled -}}
{{- $recipients := .Values.notifications.recipients | default list -}}
{{- if not $recipients -}}
{{- fail "notifications.recipients must be a non-empty list when notifications.enabled is true" -}}
{{- end -}}
{{- $to := $recipients | join "," -}}
notifications.argoproj.io/subscribe.on-sync-failed.email: {{ $to | quote }}
notifications.argoproj.io/subscribe.on-health-degraded.email: {{ $to | quote }}
notifications.argoproj.io/subscribe.on-sync-succeeded.email: {{ $to | quote }}
{{- end -}}
{{- end -}}
