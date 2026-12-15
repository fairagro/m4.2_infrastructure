## Why

Platform self-service Argo CD notifications are live on fizz (misc#571 / PR#652). Colleagues without Argo UI still need
sync/health visibility. Issue #43 asks for project-owned alerts; MVP is **fizz only**, delivery via **email**
(`service.email`): technical SMTP sender on Hetzner, recipients = institutional employer addresses managed in values.

Rocket.Chat was explored first but blocked (native service needs account password; no bot rights; personal password
unsuitable). DFN Listserv is a later option (no create rights yet).

## What Changes

- Add project `argocd-notifications-cm` + `argocd-notifications-secret` for namespace `fairagro-m42-applications` on
  fizz (email/SMTP service; credentials via SOPS)
- Subscribe **children only** (not the Path-A wrapper) to `on-sync-failed`, `on-health-degraded`, and
  `on-sync-succeeded` via `notifications.argoproj.io/subscribe.*.email` annotations (recipient list from values — single
  source, no wrapper duplicate)
- Make recipients / enablement configurable from fizz values (no misc change)
- Document Hetzner SMTP mailbox prerequisite and how to toggle subscriptions / edit recipients
- **Out of this MVP:** elise/draven overlays, Slack/Rocket.Chat, DFN Listserv fan-out, AppProject-level subscriptions

## Capabilities

### New Capabilities

- `argocd-notifications`: Project-namespace Argo CD notification ConfigMap/Secret and Application subscribe annotations
  for deploy visibility (email on fizz first)

### Modified Capabilities

- (none)

## Impact

- `charts/fairagro-m42-applications` (optional notifications resources + child Application annotations)
- `environments/fizz/argocd/fairagro-m42-applications.yaml` (wrapper annotations; re-apply bootstrap)
- `environments/fizz/values/` (+ `.enc.yaml` for SMTP username/password)
- Operator keeps technical mailbox `deployment-notifications@fairagro.net` on Hetzner; SOPS holds SMTP auth; MVP
  recipients in plaintext values: `carsten.scharfenberg@zalf.de`, `brizuela@ipk-gatersleben.de`
