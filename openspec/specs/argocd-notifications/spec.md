# argocd-notifications

## Purpose

Fizz project-namespace Argo CD Notifications for deploy visibility: email via Hetzner SMTP, children-only subscriptions,
values-managed recipients. Synced from change `fizz-argocd-email-notifications`.

## Requirements

### Requirement: Fizz project namespace hosts Argo CD notifications ConfigMap and Secret

For environment **fizz**, the repository SHALL provide GitOps resources that render Kubernetes objects named exactly
`argocd-notifications-cm` and `argocd-notifications-secret` in namespace `fairagro-m42-applications`, configuring an
Argo CD Notifications **email** service (`service.email`) that sends via SMTP using credentials from the Secret. Default
SMTP endpoint SHALL be Hetzner submission for the technical mailbox `deployment-notifications@fairagro.net`
(`www623.your-server.de`, port `587` unless values override). Credentials SHALL be supplied via SOPS (not plaintext in
git). When notifications are disabled in fizz values, those objects SHALL NOT be required to exist.

#### Scenario: Enabled fizz overlay renders notifications CM and Secret names

- **WHEN** notifications are enabled in fizz applications values and an operator renders or syncs the fizz applications
  umbrella
- **THEN** the desired state includes ConfigMap `argocd-notifications-cm` and Secret `argocd-notifications-secret` in
  `fairagro-m42-applications` with an email/SMTP service definition

### Requirement: Fizz children subscribe to standard sync and health triggers via email

When notifications are enabled on fizz, each enabled child Application rendered for fizz SHALL carry subscribe
annotations for triggers `on-sync-failed`, `on-health-degraded`, and `on-sync-succeeded` targeting the email service and
a configurable recipient list of institutional addresses. The Path-A wrapper Application SHALL NOT be required to carry
those subscribe annotations (children-only MVP). Which children are subscribed and which addresses receive mail SHALL be
adjustable in project values without a misc change.

#### Scenario: Child Application carries email subscribe annotations

- **WHEN** an operator inspects a rendered fizz child Application with notifications enabled
- **THEN** its metadata annotations include `notifications.argoproj.io/subscribe.on-sync-failed.email`,
  `notifications.argoproj.io/subscribe.on-health-degraded.email`, and
  `notifications.argoproj.io/subscribe.on-sync-succeeded.email` whose values list the configured institutional
  recipients

#### Scenario: Wrapper Application has no email subscribe annotations

- **WHEN** an operator inspects `environments/fizz/argocd/fairagro-m42-applications.yaml` for the MVP
- **THEN** its metadata does not require `notifications.argoproj.io/subscribe.on-sync-failed.email` (or the sibling
  health/succeeded email subscribe keys)

#### Scenario: MVP recipients are the locked institutional addresses

- **WHEN** notifications are enabled with the MVP fizz values defaults from this change
- **THEN** the child subscribe annotation recipient set includes `carsten.scharfenberg@zalf.de` and
  `brizuela@ipk-gatersleben.de`

### Requirement: Operators can document and toggle fizz email notifications

The repository SHALL document that the SMTP sender is the Hetzner technical mailbox
`deployment-notifications@fairagro.net`, where to put SOPS SMTP credentials, that recipients are institutional addresses
in values (not Hetzner staff mailboxes), that subscriptions are children-only, and how to disable notifications or
change recipients via values. DFN Listserv MAY be mentioned as a later fan-out option only.

#### Scenario: Ops doc covers SMTP sender, recipients, and toggle

- **WHEN** an operator opens the documented notifications ops page for this change
- **THEN** the page describes Hetzner SMTP sender setup, SOPS keys, values-managed institutional recipients
  (children-only), and values toggles for enablement/recipients
