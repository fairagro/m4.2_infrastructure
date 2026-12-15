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
Subscribe annotations for Argo CD Notifications (misc self-service).
Email when notifications.email.enabled; Rocket.Chat when notifications.rocketchat.enabled.
Renders nothing when notifications.enabled is false.
*/}}
{{- define "fairagro-m42-applications.notificationAnnotations" -}}
{{- if .Values.notifications.enabled -}}
{{- $email := .Values.notifications.email.enabled | default false -}}
{{- $rc := .Values.notifications.rocketchat.enabled | default false -}}
{{- if and (not $email) (not $rc) -}}
{{- fail "notifications.enabled requires notifications.email.enabled and/or notifications.rocketchat.enabled" -}}
{{- end -}}
{{- if $email -}}
{{- $recipients := (.Values.notifications.email).recipients | default list -}}
{{- if not $recipients -}}
{{- fail "notifications.email.recipients must be a non-empty list when notifications.email.enabled is true" -}}
{{- end -}}
{{- $to := $recipients | join "," }}
notifications.argoproj.io/subscribe.on-sync-failed.email: {{ $to | quote }}
notifications.argoproj.io/subscribe.on-health-degraded.email: {{ $to | quote }}
notifications.argoproj.io/subscribe.on-sync-succeeded.email: {{ $to | quote }}
{{- end }}
{{- if $rc }}
{{- $channel := .Values.notifications.rocketchat.channel | default "" -}}
{{- if not $channel -}}
{{- fail "notifications.rocketchat.channel must be set when notifications.rocketchat.enabled is true" -}}
{{- end }}
notifications.argoproj.io/subscribe.on-sync-failed.rocketchat: {{ $channel | quote }}
notifications.argoproj.io/subscribe.on-health-degraded.rocketchat: {{ $channel | quote }}
notifications.argoproj.io/subscribe.on-sync-succeeded.rocketchat: {{ $channel | quote }}
{{- end }}
{{- end -}}
{{- end -}}
