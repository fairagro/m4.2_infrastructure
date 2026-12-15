## Context

Fizz already ships project-namespace Argo CD Notifications for **email** (Hetzner SMTP, children-only subscribe, SOPS
password). misc self-service CM/Secret names and cluster triggers/templates are unchanged. Issue #43 also allows chat
delivery; a Rocket.Chat account for `https://all-chat.nfdi.de` is now available. Channel lock-in:
`#fairagro-middleware-deployments`. Auth: native Argo `service.rocketchat` **username/password** in SOPS (not PAT-only).

## Goals / Non-Goals

**Goals:**

- Add Rocket.Chat service + children subscribe annotations alongside existing email on fizz
- Same three triggers: `on-sync-failed`, `on-health-degraded`, `on-sync-succeeded`
- Values-toggle for RC (channel + enable); credentials via SOPS; ops doc updated for dual delivery

**Non-Goals:**

- Removing or redesigning email
- Wrapper subscribe annotations
- Elise/draven enablement
- Slack; webhook/PAT path; dedicated bot User-Management workflow
- Fixing upstream Argo/Rocket.Chat Go SDK login breakage (document risk; manual verify)

## Decisions

1. **Additive RC under existing `notifications` block** — Keep `notifications.enabled` + email SMTP/recipients as today.
   Add `notifications.rocketchat.enabled`, `serverUrl` (default `https://all-chat.nfdi.de`), `channel`
   (`#fairagro-middleware-deployments` on fizz), and SOPS `email`/`password` keys for the RC account. _Alternative:_
   separate top-level `rocketchat` values (rejected — one CM/Secret owner).

2. **Both services in the same CM/Secret when RC enabled** — Render `service.email` as today whenever notifications
   master is on; additionally render `service.rocketchat` when `rocketchat.enabled`. Secret gains `rocketchat-email` /
   `rocketchat-password` alongside SMTP keys. _Alternative:_ split Secrets (rejected — misc expects one
   `argocd-notifications-secret`).

3. **Children-only RC annotations** — Helper adds
   `notifications.argoproj.io/subscribe.on-*.rocketchat: '#fairagro-middleware-deployments'` when RC enabled, in
   addition to existing email annotations. No wrapper annotations (same MVP as email).

4. **Native rocketchat service, not webhook** — Matches misc templates bound to service name `rocketchat`. Locked auth
   is username/password. Webhook deferred if server version breaks login.

## Risks / Trade-offs

- **[Risk] Rocket.Chat > ~6.5 rejects Argo native login (known SDK issue)** → Mitigation: post-rollout test notify; if
  Unauthorized, document webhook follow-up; email remains
- **[Risk] Account not in channel / wrong channel prefix** → Mitigation: require `#` prefix in values; ops checklist
  membership
- **[Risk] Credential churn in SOPS** → Accepted; same as SMTP password rotation
- **[Trade-off] Dual noise (mail + chat)** → Accepted per lock-in; can drop `on-sync-succeeded` later

## Migration Plan

1. Ensure RC account can post in `#fairagro-middleware-deployments`; SOPS-encrypt username/password
2. Merge chart/values/docs; sync fizz children (wrapper re-apply only if valueFiles already include enc)
3. Verify CM has `service.rocketchat`, children have RC annotations; trigger test / controlled failure
4. Rollback: `notifications.rocketchat.enabled: false` (email stays)

## Open Questions

- (none for MVP) Confirm misc template recipient service name is `rocketchat` at apply time (same as Argo docs)
