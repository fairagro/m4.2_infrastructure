# Argo CD notifications on fizz (email)

Deploy visibility for colleagues without Argo UI ([#43](https://github.com/fairagro/m4.2_infrastructure/issues/43)).
Platform prerequisite: self-service notifications ([zalf-rdm/misc#571](https://github.com/zalf-rdm/misc/issues/571) /
misc PR#652).

## What you get

When enabled, the project namespace `fairagro-m42-applications` owns:

- ConfigMap `argocd-notifications-cm` — SMTP `service.email`
- Secret `argocd-notifications-secret` — SMTP username/password
- Subscribe annotations on **child** Applications only (not the Path-A wrapper) for:
  - `on-sync-failed`
  - `on-health-degraded`
  - `on-sync-succeeded`

Recipients live in **one** place: fizz applications values. Wrapper-only sync failures without child impact are out of
scope for MVP (children stay the operational signal).

## Sender vs recipients

| Role                        | Address                                 | Where                             |
| --------------------------- | --------------------------------------- | --------------------------------- |
| **SMTP sender** (technical) | `deployment-notifications@fairagro.net` | Hetzner mailbox; password in SOPS |
| **Recipients** (people)     | Institutional employer addresses        | Plaintext list in fizz values     |

Staff do **not** need Hetzner mailboxes. Edit the values list to add/remove people (Git PR).

MVP recipients:

- `carsten.scharfenberg@zalf.de`
- `brizuela@ipk-gatersleben.de`

DFN Listserv (`*@listserv.dfn.de`) as a single fan-out address is a later option (not wired here).

## SMTP

- Host: `www623.your-server.de`
- Port: `587` (STARTTLS + AUTH)
- From / username: `deployment-notifications@fairagro.net`
- Password: SOPS file `environments/fizz/values/fairagro-m42-applications.enc.yaml` → `notifications.smtp.password`

Set or rotate the password:

```bash
sops environments/fizz/values/fairagro-m42-applications.enc.yaml
```

Replace the `REPLACE_ME` placeholder before relying on live alerts.

## Enable / disable / change recipients

- Toggle: `notifications.enabled` in `environments/fizz/values/fairagro-m42-applications.yaml`
- Recipients: `notifications.recipients` (same file)
- Chart defaults (host/port/from) live under `charts/fairagro-m42-applications/values.yaml`

Children pick up annotation and CM/Secret changes via normal GitOps sync of the applications chart. Re-apply the Path-A
wrapper only when its manifest or valueFiles change (e.g. first enable of the SOPS valueFile).

## Post-rollout checklist

1. SOPS password is real (not `REPLACE_ME`).
2. Wrapper includes the `fairagro-m42-applications.enc.yaml` valueFile (re-apply once if needed).
3. Children synced; CM/Secret present in `fairagro-m42-applications`; child Applications carry email subscribe
   annotations.
4. Optional: from a fizz workload, confirm egress to `www623.your-server.de:587` (Dev Container already could; cluster
   NetworkPolicy/firewall may differ).
5. Trigger a controlled child sync failure or use Argo Notifications test tooling; confirm mail at both institutional
   addresses.
6. If too noisy, drop `on-sync-succeeded` from the chart helper in a follow-up change.
