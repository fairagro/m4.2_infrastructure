## Context

misc enables `notificationscontroller.selfservice` and ships cluster-wide triggers/templates (`on-sync-failed`,
`on-health-degraded`, `on-sync-succeeded`, …) including **email** message formats. Projects must place **exact** names
`argocd-notifications-cm` / `argocd-notifications-secret` in `<project>-applications` (here:
`fairagro-m42-applications`). Subscribe with annotations like
`notifications.argoproj.io/subscribe.on-sync-failed.email: 'addr1@…,addr2@…'`.

Argo’s **email** service uses SMTP (`host`, `port`, `username`, `password`, `from`). Hetzner technical mailbox
`deployment-notifications@fairagro.net` on `www623.your-server.de` (submission **587** STARTTLS + AUTH, or **465**
SMTPS) is the **sender only**. Real staff keep institutional employer addresses; they are listed as annotation
recipients in Git values (self-managed). DFN Listserv (`*@listserv.dfn.de`) may fan out later once a dedicated ops list
exists and create rights are available — not MVP.

**Apps:** wrapper Application `fairagro-m42-applications` (checked-in under `environments/fizz/argocd/`); children
rendered by `charts/fairagro-m42-applications` (`basic-middleware`, `fairagro-advanced-middleware`, harvester,
sql-to-arc). MVP subscribes **children only** so recipients stay in one values list (no duplicate on the static wrapper
manifest). Wrapper-only sync failures without child impact are accepted as out of scope.

## Goals / Non-Goals

**Goals:**

- Fizz-only GitOps wiring for email notifications (CM/secret + annotations)
- All three misc triggers above; configurable recipient list / off-switch in values
- Short ops doc: Hetzner mailbox, SOPS SMTP secret, children-only subscribe, how to test, how to edit recipients

**Non-Goals:**

- Creating the Hetzner mailbox inside this repo (operator already created it)
- Elise/draven enablement (follow-up)
- Replacing misc templates/triggers
- Rocket.Chat / Slack in this slice
- DFN Listserv as recipient (follow-up)
- Probing SMTP egress from fizz nodes in-repo (manual post-rollout check)

## Decisions

1. **New capability `argocd-notifications`** — Keep bootstrap Path-A specs unchanged; notifications are a separate
   contract. _Alternative:_ MODIFIED `argocd-gitops-bootstrap` (rejected — different concern).

2. **Render CM/Secret from the applications umbrella chart when values enable notifications** — Same namespace as
   children; Argo syncs them with the wrapper. Secret values from SOPS `*.enc.yaml` valueFile already used by children.
   _Alternative:_ raw manifests only under `environments/fizz/argocd/` (rejected — secrets harder + dual apply paths).

3. **No subscribe annotations on the Path-A wrapper** — Avoids duplicating institutional recipients on the static
   manifest. Wrapper still loads the SOPS valueFile for CM/Secret rendering. Re-apply only when the wrapper manifest /
   valueFiles change.

4. **Subscribe all enabled children only** — Values can disable notifications entirely or change the recipient list.

5. **Email via Hetzner technical mailbox + values-managed institutional recipients** —
   - SMTP: `host: www623.your-server.de`, `port: 587`, `from` / `username: deployment-notifications@fairagro.net`,
     password in SOPS
   - Recipients (MVP): `carsten.scharfenberg@zalf.de`, `brizuela@ipk-gatersleben.de` in plaintext values (not secrets)
   - Service name in CM matches misc email templates (typically `email` / `service.email`); annotation suffix `.email`
   - Multiple recipients: comma-separated annotation value from values list join
   - _Deferred:_ DFN ops list as single `to`; Rocket.Chat

6. **Change renamed** from `fizz-argocd-rocketchat-notifications` → `fizz-argocd-email-notifications` after delivery
   pivot.

## Risks / Trade-offs

- **[Risk] fizz node egress to Hetzner SMTP blocked** → Mitigation: post-rollout probe from a fizz pod/Job; Dev
  Container already reached 587/465 with AUTH; if blocked, open egress or use another relay
- **[Risk] SMTP auth / From mismatch** → Mitigation: use full mailbox address as username and `from`
- **[Risk] Recipient churn needs Git PR** → Accepted for MVP; document; DFN list later
- **[Risk] `on-sync-succeeded` noise** → Mitigation: MVP keeps all three per earlier lock-in; tune later via values
- **[Risk] Self-heal overwrites manual CM edits** → Mitigation: only Git-owned config
- **[Trade-off] Children-only** — wrapper-only sync failures without child impact stay silent until noticed otherwise

## Migration Plan

1. Confirm Hetzner mailbox + password; SOPS-encrypt SMTP username/password into fizz enc values
2. Merge chart/values + wrapper annotations; sync children; `kubectl apply` / bootstrap re-apply wrapper on fizz
3. Probe SMTP from fizz if first alert fails; force a harmless sync or test failure to exercise triggers
4. Rollback: disable notifications in values / remove annotations; delete CM/secret if needed

## Open Questions

- (none for MVP) Confirm misc template expects service name `email` when wiring CM (check cluster CM / misc PR#652 at
  apply time)
