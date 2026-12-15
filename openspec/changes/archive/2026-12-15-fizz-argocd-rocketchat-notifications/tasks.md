## 1. Chart / values

- [x] 1.1 Add `notifications.rocketchat` values (enabled default false, serverUrl `https://all-chat.nfdi.de`, channel,
      email/password placeholders) to `charts/fairagro-m42-applications/values.yaml`
- [x] 1.2 Extend CM template: when rocketchat.enabled, add `service.rocketchat` (email/password refs + serverUrl); keep
      `service.email` when notifications.enabled
- [x] 1.3 Extend Secret template with `rocketchat-email` / `rocketchat-password` when rocketchat.enabled
- [x] 1.4 Extend `notificationAnnotations` helper: keep email annotations; when rocketchat.enabled require channel and
      add on-sync-failed / on-health-degraded / on-sync-succeeded `.rocketchat` annotations

## 2. Fizz overlay

- [x] 2.1 Enable rocketchat on fizz values with channel `#fairagro-middleware-deployments` (email recipients unchanged)
- [x] 2.2 Add SOPS placeholders for Rocket.Chat username/password in fizz `fairagro-m42-applications.enc.yaml`

## 3. Docs / verify

- [x] 3.1 Update `docs/ops/argocd-notifications-fizz.md` for dual email + Rocket.Chat (SOPS keys, channel, membership,
      RC-only disable, login-breakage note)
- [x] 3.2 `helm template` fizz: email + rocketchat services and child annotations when RC on; rocketchat absent when RC
      off; email unchanged
