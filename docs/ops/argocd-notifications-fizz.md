# Argo CD notifications on fizz (email + Rocket.Chat)

Deploy visibility for colleagues without Argo UI ([#43](https://github.com/fairagro/m4.2_infrastructure/issues/43)).
Platform prerequisite: self-service notifications ([zalf-rdm/misc#571](https://github.com/zalf-rdm/misc/issues/571) /
misc PR#652).

## What you get

When `notifications.enabled` is true, the project namespace `fairagro-m42-applications` owns:

- ConfigMap `argocd-notifications-cm` — `service.email` / `service.rocketchat`, **plus** project-local `trigger.*` /
  `template.*` / `context` (needed for self-service send path on fizz)
- Secret `argocd-notifications-secret` — credentials for the enabled channel(s)
- Subscribe annotations on **child** Applications only (not the Path-A wrapper) for:
  - `on-sync-failed`
  - `on-health-degraded`
  - `on-sync-succeeded`

At least one of `notifications.email.enabled` / `notifications.rocketchat.enabled` must be true. Recipients and channel
live in fizz applications values. Wrapper-only sync failures without child impact are out of scope for MVP.

### Why triggers live in the project CM

On fizz, self-service is on, but the controller does **not** merge cluster `trigger.*` with project `service.*` for
send. Logs showed triggers firing under namespace `argocd` (“notification service 'email' is not supported”) while the
project CM lacked triggers (“trigger is not configured”). Workaround: ship the same catalog triggers/templates in the
project CM next to services (see `charts/fairagro-m42-applications/files/notifications/`). Platform docs / misc should
document this until a true merge exists.

### Template body (environment + images, no Git revision)

Messages and subjects are prefixed with **`notifications.environment`** from values (MVP: `fizz (test)`; later
`draven (prod)`), via notification `context.environment`. They also list **Images** from `app.status.summary.images`
(container image refs including tags, e.g. `zalf/…:2.1.0`). There is **no Revision line**: multi-source apps leave
`sync.revision` empty, and resolved Git SHAs are not the product release tag / “main branch” signal operators want.
Note: Argo’s image summary can lag or still list older tags when completed Jobs (or other live objects) still reference
them even after the CronJob/Deployment moved on.

## Email: sender vs recipients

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
- Password: SOPS file `environments/fizz/values/fairagro-m42-applications.enc.yaml` →
  `notifications.email.smtp.password`

```bash
sops environments/fizz/values/fairagro-m42-applications.enc.yaml
```

Passwords must be real (not empty / `REPLACE_ME`) or helm render fails when the channel is enabled.

## Rocket.Chat

Optional channel (`notifications.rocketchat.enabled`), independent of email. Native Argo `service.rocketchat` uses
**username + password** (not PAT alone).

| Setting  | MVP value                          | Where                                    |
| -------- | ---------------------------------- | ---------------------------------------- |
| Server   | `https://all-chat.nfdi.de`         | Chart default / values                   |
| Channel  | `#fairagro-middleware-deployments` | Plaintext fizz values                    |
| Username | RC account login                   | SOPS `notifications.rocketchat.email`    |
| Password | RC account password                | SOPS `notifications.rocketchat.password` |

The account **must be a member** of the channel (leading `#` required; bare names are treated as room IDs).

Disable one channel (keep the other): flip `notifications.email.enabled` or `notifications.rocketchat.enabled`.

**Known risk:** some Rocket.Chat versions (&gt; ~6.5) break Argo’s native login (upstream SDK). If posts fail with
Unauthorized after correct credentials, email still works; Incoming Webhook would be a follow-up.

## Enable / disable / change recipients or channel

- Master toggle: `notifications.enabled` in `environments/fizz/values/fairagro-m42-applications.yaml`
- Environment label in subjects/body: `notifications.environment` (required when enabled; MVP `fizz (test)`)
- Argo UI base URL: `notifications.argocdUrl` (required when enabled)
- Email: `notifications.email.enabled` / `recipients` (same file)
- Rocket.Chat: `notifications.rocketchat.enabled` / `channel` (same file)
- Chart defaults (SMTP under `notifications.email.smtp`, RC `serverUrl`) under
  `charts/fairagro-m42-applications/values.yaml`

Children pick up annotation and CM/Secret changes via normal GitOps sync of the applications chart. Re-apply the Path-A
wrapper only when its manifest or valueFiles change (e.g. first enable of the SOPS valueFile).

## Post-rollout checklist

1. SOPS SMTP password and Rocket.Chat username/password are real (not `REPLACE_ME`).
2. **Re-apply** the Path-A wrapper so live `valueFiles` include `fairagro-m42-applications.enc.yaml` (Git merge alone
   does not update the Application CR).
3. Children synced; CM has `service.*` **and** `trigger.*` / `template.*`; child Applications carry subscribe
   annotations.
4. Optional: confirm egress from the notifications controller to `www623.your-server.de:587` and `all-chat.nfdi.de:443`.
5. Force a **new** child sync (new revision / Sync in UI); confirm mail and RC. Look for
   `notified.notifications.argoproj.io/…` on the Application and controller logs **in the project namespace** config
   path.
6. If too noisy, drop `on-sync-succeeded` subscribe annotations from the chart helper in a follow-up change.
