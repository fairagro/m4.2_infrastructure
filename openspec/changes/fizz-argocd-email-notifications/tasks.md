## 1. Chart / values wiring

- [ ] 1.1 Add optional `notifications` values to `charts/fairagro-m42-applications` (enable, smtp host/port/from,
      recipients list) default off
- [ ] 1.2 Template `argocd-notifications-cm` + `argocd-notifications-secret` when enabled (exact names; email/SMTP
      service; secret keys from values / enc)
- [ ] 1.3 Add subscribe annotations helper (email service; join recipients); apply to all child Application templates
      when enabled
- [ ] 1.4 Enable on fizz values (`environments/fizz/values/fairagro-m42-applications.yaml`) with MVP recipients
      `carsten.scharfenberg@zalf.de`, `brizuela@ipk-gatersleben.de`; wire SOPS SMTP keys in fizz enc (placeholders until
      password is encrypted)

## 2. Wrapper

- [ ] 2.1 Add the three email subscribe annotations to `environments/fizz/argocd/fairagro-m42-applications.yaml`
      (document re-apply)

## 3. Docs / verify

- [ ] 3.1 Ops doc: Hetzner technical mailbox as sender, SOPS username/password, values recipients (institutional),
      triggers, disable/recipient change, wrapper re-apply, post-rollout checklist (incl. optional fizz→SMTP egress
      probe); note DFN Listserv as deferred
- [ ] 3.2 `helm template` fizz apps: CM/Secret + child annotations present when enabled; absent when disabled
