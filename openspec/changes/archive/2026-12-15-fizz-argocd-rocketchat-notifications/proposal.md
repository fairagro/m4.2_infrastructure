## Why

Issue #43 wants deploy visibility without Argo UI. Fizz already has email (Hetzner SMTP, children-only). A suitable
Rocket.Chat account is now available, so we add **Rocket.Chat alongside email** for the same sync/health triggers —
matching the original “Slack and/or mail” intent with NFDI chat as the team channel.

## What Changes

- Extend `fairagro-m42-applications` notifications values/templates with optional **Rocket.Chat** service
  (`service.rocketchat`: email/password + `serverUrl`) in the same project CM/Secret as email
- When RC is enabled on fizz, child Applications also get `….rocketchat` subscribe annotations for `on-sync-failed`,
  `on-health-degraded`, `on-sync-succeeded` targeting `#fairagro-middleware-deployments`
- Keep existing email CM/Secret keys, recipients, and children-only subscribe behaviour unchanged
- SOPS placeholders for Rocket.Chat username/password; channel + server URL in plaintext values
- Update ops doc for dual delivery (email + Rocket.Chat)

## Capabilities

### New Capabilities

- (none)

### Modified Capabilities

- `argocd-notifications`: add Rocket.Chat service + children subscribe channel alongside existing email requirements;
  document dual toggle

## Impact

- Chart: `charts/fairagro-m42-applications` values, CM/Secret templates, notification annotation helper, child apps
- Fizz: `environments/fizz/values/fairagro-m42-applications.yaml` + `.enc.yaml` (RC credentials)
- Docs: `docs/ops/argocd-notifications-fizz.md`
- Platform: misc self-service notifications (unchanged); native Argo `service.rocketchat` (username/password)
- Out of scope: elise/draven, Slack, webhook/PAT fallback, wrapper subscribe annotations, DFN Listserv
