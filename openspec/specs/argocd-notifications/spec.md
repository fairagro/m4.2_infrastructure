# argocd-notifications

## Purpose

Fizz project-namespace Argo CD Notifications for deploy visibility: Hetzner SMTP email and/or Rocket.Chat, children-only
subscriptions, independent channel toggles. Synced from change `fizz-argocd-rocketchat-notifications` (prior email slice
`fizz-argocd-email-notifications`).

## Requirements

### Requirement: Fizz project namespace hosts Argo CD notifications ConfigMap and Secret

For environment **fizz**, the repository SHALL provide GitOps resources that render Kubernetes objects named exactly
`argocd-notifications-cm` and `argocd-notifications-secret` in namespace `fairagro-m42-applications` when
`notifications.enabled` is true. At least one of `notifications.email.enabled` or `notifications.rocketchat.enabled`
SHALL be true. When email is enabled, the ConfigMap SHALL configure Argo CD Notifications **email** service
(`service.email`) via SMTP using credentials from the Secret; default SMTP endpoint SHALL be Hetzner submission for the
technical mailbox `deployment-notifications@fairagro.net` (`www623.your-server.de`, port `587` unless values override).
SMTP credentials and nested email values (`notifications.email.smtp`, `notifications.email.recipients`) SHALL be
supplied via Git values / SOPS (password not plaintext). Because fizz self-service does not merge cluster triggers with
project services for send, the project ConfigMap SHALL also include `context` (with `notifications.argocdUrl` and
`notifications.environment`, e.g. `fizz (test)`) and the catalog `trigger.*` / `template.*` for `on-sync-failed`,
`on-health-degraded`, and `on-sync-succeeded`. Templates SHALL surface that environment label in subjects and message
bodies. Successful-sync templates SHALL NOT include Git revision or container image tags; they SHALL state that a new
version was deployed. When notifications are disabled in fizz values, those objects SHALL NOT be required to exist.

#### Scenario: Enabled fizz overlay renders notifications CM and Secret names

- **WHEN** notifications and at least one channel are enabled in fizz applications values and an operator renders or
  syncs the fizz applications umbrella
- **THEN** the desired state includes ConfigMap `argocd-notifications-cm` and Secret `argocd-notifications-secret` in
  `fairagro-m42-applications` with service definitions for each enabled channel

#### Scenario: Project CM includes triggers and templates for self-service send

- **WHEN** notifications are enabled and an operator inspects the rendered `argocd-notifications-cm`
- **THEN** the ConfigMap data includes `context`, `trigger.on-sync-failed`, `trigger.on-health-degraded`,
  `trigger.on-sync-succeeded`, and matching `template.app-sync-failed` / `template.app-health-degraded` /
  `template.app-sync-succeeded` keys alongside the enabled `service.*` entries

### Requirement: Fizz children subscribe to standard sync and health triggers via email

When email notifications are enabled on fizz (`notifications.email.enabled`), each enabled child Application rendered
for fizz SHALL carry subscribe annotations for triggers `on-sync-failed`, `on-health-degraded`, and `on-sync-succeeded`
targeting the email service and a configurable recipient list of institutional addresses under
`notifications.email.recipients`. The Path-A wrapper Application SHALL NOT be required to carry those subscribe
annotations (children-only MVP). Which children are subscribed and which addresses receive mail SHALL be adjustable in
project values without a misc change.

#### Scenario: Child Application carries email subscribe annotations

- **WHEN** an operator inspects a rendered fizz child Application with email notifications enabled
- **THEN** its metadata annotations include `notifications.argoproj.io/subscribe.on-sync-failed.email`,
  `notifications.argoproj.io/subscribe.on-health-degraded.email`, and
  `notifications.argoproj.io/subscribe.on-sync-succeeded.email` whose values list the configured institutional
  recipients

#### Scenario: Wrapper Application has no email subscribe annotations

- **WHEN** an operator inspects `environments/fizz/argocd/fairagro-m42-applications.yaml` for the MVP
- **THEN** its metadata does not require `notifications.argoproj.io/subscribe.on-sync-failed.email` (or the sibling
  health/succeeded email subscribe keys)

#### Scenario: MVP recipients are the locked institutional addresses

- **WHEN** email notifications are enabled with the MVP fizz values defaults from this change
- **THEN** the child subscribe annotation recipient set includes `carsten.scharfenberg@zalf.de` and
  `brizuela@ipk-gatersleben.de`

### Requirement: Fizz notifications ConfigMap MAY include Rocket.Chat service

When notifications are enabled on fizz **and** Rocket.Chat is enabled in project values
(`notifications.rocketchat.enabled`), the rendered `argocd-notifications-cm` SHALL include a `service.rocketchat`
definition using Argo’s native Rocket.Chat service parameters (`email` / `password` from Secret keys, `serverUrl`).
Default `serverUrl` SHALL be `https://all-chat.nfdi.de` unless values override. Credentials SHALL be supplied via SOPS
(not plaintext in git). When Rocket.Chat is disabled in values, `service.rocketchat` SHALL NOT be required.

#### Scenario: RC and email both enabled render both services

- **WHEN** notifications, email, and Rocket.Chat are enabled in fizz applications values and an operator renders the
  fizz applications umbrella
- **THEN** ConfigMap `argocd-notifications-cm` includes both `service.email` and `service.rocketchat`, and Secret
  `argocd-notifications-secret` includes SMTP and Rocket.Chat credential keys

#### Scenario: RC disabled leaves email-only service keys

- **WHEN** notifications and email are enabled but Rocket.Chat is disabled in values
- **THEN** the ConfigMap is not required to define `service.rocketchat`

#### Scenario: Email disabled leaves rocketchat-only service keys

- **WHEN** notifications and Rocket.Chat are enabled but email is disabled in values
- **THEN** the ConfigMap is not required to define `service.email`

### Requirement: Fizz children subscribe to Rocket.Chat channel for sync and health triggers

When Rocket.Chat notifications are enabled on fizz, each enabled child Application rendered for fizz SHALL carry
subscribe annotations for triggers `on-sync-failed`, `on-health-degraded`, and `on-sync-succeeded` targeting the
`rocketchat` service and the configured channel (MVP: `#fairagro-middleware-deployments`). The Path-A wrapper SHALL NOT
be required to carry those Rocket.Chat subscribe annotations. Email subscribe annotations SHALL apply only when
`notifications.email.enabled` is true. Channel and RC enablement SHALL be adjustable in project values without a misc
change.

#### Scenario: Child Application carries rocketchat subscribe annotations

- **WHEN** an operator inspects a rendered fizz child Application with Rocket.Chat notifications enabled
- **THEN** its metadata annotations include `notifications.argoproj.io/subscribe.on-sync-failed.rocketchat`,
  `notifications.argoproj.io/subscribe.on-health-degraded.rocketchat`, and
  `notifications.argoproj.io/subscribe.on-sync-succeeded.rocketchat` whose values equal the configured channel
  (including a leading `#` when the destination is a channel)

#### Scenario: MVP channel is fairagro-middleware-deployments

- **WHEN** Rocket.Chat is enabled with the MVP fizz values defaults from this change
- **THEN** the child rocketchat subscribe annotation value is `#fairagro-middleware-deployments`

### Requirement: Operators can document and toggle fizz email notifications

The repository SHALL document that the SMTP sender is the Hetzner technical mailbox
`deployment-notifications@fairagro.net`, where to put SOPS SMTP credentials (`notifications.email.smtp.password`), that
recipients are institutional addresses in `notifications.email.recipients` (not Hetzner staff mailboxes), that
subscriptions are children-only, and how to disable notifications or change recipients via values. It SHALL also
document optional Rocket.Chat delivery on `https://all-chat.nfdi.de` (native username/password in SOPS, channel in
values, children-only subscribe), independent `notifications.email.enabled` / `notifications.rocketchat.enabled`
toggles, and that the Rocket.Chat account must be a member of the target channel. DFN Listserv MAY be mentioned as a
later fan-out option only.

#### Scenario: Ops doc covers SMTP sender, recipients, and toggle

- **WHEN** an operator opens the documented notifications ops page for this change
- **THEN** the page describes Hetzner SMTP sender setup, SOPS keys, values-managed institutional recipients
  (children-only), and values toggles for enablement/recipients

#### Scenario: Ops doc covers Rocket.Chat alongside email

- **WHEN** an operator opens the documented notifications ops page after this change
- **THEN** the page describes Rocket.Chat server URL, SOPS username/password keys, values channel
  `#fairagro-middleware-deployments`, children-only RC subscribe, and how to disable either channel independently
