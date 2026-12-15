## ADDED Requirements

### Requirement: Fizz notifications ConfigMap MAY include Rocket.Chat service

When notifications are enabled on fizz **and** Rocket.Chat is enabled in project values, the rendered
`argocd-notifications-cm` SHALL include a `service.rocketchat` definition using Argo’s native Rocket.Chat service
parameters (`email` / `password` from Secret keys, `serverUrl`). Default `serverUrl` SHALL be `https://all-chat.nfdi.de`
unless values override. Credentials SHALL be supplied via SOPS (not plaintext in git). Existing `service.email`
behaviour SHALL remain when notifications are enabled. When Rocket.Chat is disabled in values, `service.rocketchat`
SHALL NOT be required.

#### Scenario: RC enabled renders rocketchat service alongside email

- **WHEN** notifications and Rocket.Chat are enabled in fizz applications values and an operator renders the fizz
  applications umbrella
- **THEN** ConfigMap `argocd-notifications-cm` includes both `service.email` and `service.rocketchat`, and Secret
  `argocd-notifications-secret` includes Rocket.Chat credential keys in addition to SMTP keys

#### Scenario: RC disabled leaves email-only service keys

- **WHEN** notifications are enabled but Rocket.Chat is disabled in values
- **THEN** the ConfigMap is not required to define `service.rocketchat`

### Requirement: Fizz children subscribe to Rocket.Chat channel for sync and health triggers

When Rocket.Chat notifications are enabled on fizz, each enabled child Application rendered for fizz SHALL carry
subscribe annotations for triggers `on-sync-failed`, `on-health-degraded`, and `on-sync-succeeded` targeting the
`rocketchat` service and the configured channel (MVP: `#fairagro-middleware-deployments`). The Path-A wrapper SHALL NOT
be required to carry those Rocket.Chat subscribe annotations. Email subscribe annotations SHALL continue to apply per
existing email requirements when notifications are enabled. Channel and RC enablement SHALL be adjustable in project
values without a misc change.

#### Scenario: Child Application carries rocketchat subscribe annotations

- **WHEN** an operator inspects a rendered fizz child Application with Rocket.Chat notifications enabled
- **THEN** its metadata annotations include `notifications.argoproj.io/subscribe.on-sync-failed.rocketchat`,
  `notifications.argoproj.io/subscribe.on-health-degraded.rocketchat`, and
  `notifications.argoproj.io/subscribe.on-sync-succeeded.rocketchat` whose values equal the configured channel
  (including a leading `#` when the destination is a channel)

#### Scenario: MVP channel is fairagro-middleware-deployments

- **WHEN** Rocket.Chat is enabled with the MVP fizz values defaults from this change
- **THEN** the child rocketchat subscribe annotation value is `#fairagro-middleware-deployments`

## MODIFIED Requirements

### Requirement: Operators can document and toggle fizz email notifications

The repository SHALL document that the SMTP sender is the Hetzner technical mailbox
`deployment-notifications@fairagro.net`, where to put SOPS SMTP credentials, that recipients are institutional addresses
in values (not Hetzner staff mailboxes), that subscriptions are children-only, and how to disable notifications or
change recipients via values. It SHALL also document optional Rocket.Chat delivery on `https://all-chat.nfdi.de` (native
username/password in SOPS, channel in values, children-only subscribe), how to enable/disable RC independently of email
recipients, and that the account must be a member of the target channel. DFN Listserv MAY be mentioned as a later
fan-out option only.

#### Scenario: Ops doc covers SMTP sender, recipients, and toggle

- **WHEN** an operator opens the documented notifications ops page for this change
- **THEN** the page describes Hetzner SMTP sender setup, SOPS keys, values-managed institutional recipients
  (children-only), and values toggles for enablement/recipients

#### Scenario: Ops doc covers Rocket.Chat alongside email

- **WHEN** an operator opens the documented notifications ops page after this change
- **THEN** the page describes Rocket.Chat server URL, SOPS username/password keys, values channel
  `#fairagro-middleware-deployments`, children-only RC subscribe, and how to disable RC while leaving email enabled
