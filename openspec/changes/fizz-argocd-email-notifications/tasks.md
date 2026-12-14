## 1. Chart / values wiring

- [x] 1.1 Add optional `notifications` values to `charts/fairagro-m42-applications` (enable, smtp host/port/from,
      recipients list) default off
- [x] 1.2 Template `argocd-notifications-cm` + `argocd-notifications-secret` when enabled (exact names; email/SMTP
      service; secret keys from values / enc)
- [x] 1.3 Add subscribe annotations helper (email service; join recipients); apply to all child Application templates
      when enabled
- [x] 1.4 Enable on fizz values (`environments/fizz/values/fairagro-m42-applications.yaml`) with MVP recipients
      `carsten.scharfenberg@zalf.de`, `brizuela@ipk-gatersleben.de`; wire SOPS SMTP keys in fizz enc (placeholders until
      password is encrypted)

## 2. Wrapper

- [x] 2.1 Wire fizz wrapper valueFiles for notifications SOPS enc (no subscribe annotations — children-only MVP)

## 3. Docs / verify

- [x] 3.1 Ops doc: Hetzner technical mailbox as sender, SOPS username/password, values recipients (institutional),
      triggers, disable/recipient change, wrapper re-apply, post-rollout checklist (incl. optional fizz→SMTP egress
      probe); note DFN Listserv as deferred
- [x] 3.2 `helm template` fizz apps: CM/Secret + child annotations present when enabled; absent when disabled
