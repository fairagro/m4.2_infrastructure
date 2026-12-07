# middleware-gateway

## Purpose

Advanced-middleware environments that opt into Gateway API expose the API via HTTPRoute with optional client TLS
(`SnippetsFilter`), using the shared umbrella’s Gateway-capable OCI chart pin. Elise, fizz, and draven are Gateway-sole
after DNS cutover. Synced from change `draven-middleware-gateway-api` (prior Ingress-off from
`fizz-middleware-ingress-off`).

## Requirements

### Requirement: Shared umbrella pins Gateway-capable API chart

The infrastructure umbrella chart at `charts/fairagro-advanced-middleware` SHALL depend on an OCI
`fairagro-advanced-middleware-api-chart` version that includes Gateway HTTPRoute and optional client TLS
(`SnippetsFilter`) support (`3.0.0` or newer on that line). Chart defaults SHALL leave HTTPRoute disabled so
environments that do not opt in remain on Ingress-only behaviour.

#### Scenario: Umbrella dependency is Gateway-capable

- **WHEN** an operator reads `charts/fairagro-advanced-middleware/Chart.yaml`
- **THEN** the `fairagro-advanced-middleware-api-chart` dependency version is `3.0.0` or newer on the Gateway-capable
  line

#### Scenario: Non-opt-in environments stay Ingress-only by values

- **WHEN** an environment overlay does not enable `api.httpRoute`
- **THEN** rendering the umbrella for that environment keeps Ingress as the configured external path and does not
  require Gateway hostnames

### Requirement: HTTPRoute parentRefs use stable ListenerSet API group

Environment overlays that enable `api.httpRoute` SHALL override `parentRefs` to use `group: gateway.networking.k8s.io`,
`kind: ListenerSet`, `name: fairagro-https`, `namespace: kube-gateway-api`, and `sectionName: https`. They SHALL NOT
rely on the chart default `gateway.networking.x-k8s.io` group alone.

#### Scenario: Opt-in overlay overrides parentRefs

- **WHEN** an operator inspects elise, fizz, or draven advanced-middleware values with `api.httpRoute.enabled: true`
- **THEN** `api.httpRoute.parentRefs` includes the stable API group and `sectionName: https` for ListenerSet
  `fairagro-https`

### Requirement: Elise exposes Middleware API via Gateway as sole external entry

The elise overlay SHALL enable `api.httpRoute` for hostname `middleware-dev.fairagro.net` with optional client TLS
(`clientTls.enabled: true`, project `fairagro-m42`, `verifyDepth` matching the Ingress verify depth used before
cutover). Elise SHALL keep `api.ingress.enabled: false` so Gateway is the sole external entry after the elise live
check.

#### Scenario: Elise values opt into Gateway without Ingress

- **WHEN** an operator inspects elise advanced-middleware values
- **THEN** `api.httpRoute.enabled` is true for `middleware-dev.fairagro.net`, `api.httpRoute.clientTls.enabled` is true
  with project `fairagro-m42`, and `api.ingress.enabled` is false

### Requirement: Fizz exposes Middleware API via Gateway as sole external entry

The fizz overlay SHALL enable `api.httpRoute` for hostname `middleware-test.fairagro.net` with optional client TLS
(`clientTls.enabled: true`, project `fairagro-m42`, parentRefs per the stable ListenerSet contract). Fizz SHALL keep
`api.ingress.enabled: false` so Gateway is the sole external entry after DNS cutover to the Gateway load balancer.
Host/tls Ingress fields MAY remain in values for rollback but SHALL NOT render while `enabled` is false.

#### Scenario: Fizz values opt into Gateway without Ingress

- **WHEN** an operator inspects fizz advanced-middleware values
- **THEN** `api.httpRoute.enabled` is true for `middleware-test.fairagro.net`, `api.httpRoute.clientTls.enabled` is true
  with project `fairagro-m42`, and `api.ingress.enabled` is false

#### Scenario: Fizz template has no Ingress object

- **WHEN** an operator runs `helm template` for the fizz advanced-middleware umbrella with current values
- **THEN** the render includes HTTPRoute and SnippetsFilter for the API and does not include an Ingress object for the
  API

### Requirement: Draven exposes Middleware API via Gateway as sole external entry

The draven overlay SHALL enable `api.httpRoute` for hostname `middleware.fairagro.net` with optional client TLS
(`clientTls.enabled: true`, project `fairagro-m42`, parentRefs per the stable ListenerSet contract). Draven SHALL keep
`api.ingress.enabled: false` so Gateway is the sole external entry after DNS cutover to the Gateway load balancer.
Host/tls Ingress fields MAY remain in values for rollback but SHALL NOT render while `enabled` is false.

#### Scenario: Draven values opt into Gateway without Ingress

- **WHEN** an operator inspects draven advanced-middleware values
- **THEN** `api.httpRoute.enabled` is true for `middleware.fairagro.net`, `api.httpRoute.clientTls.enabled` is true with
  project `fairagro-m42`, and `api.ingress.enabled` is false

#### Scenario: Draven template has no Ingress object

- **WHEN** an operator runs `helm template` for the draven advanced-middleware umbrella with current values
- **THEN** the render includes HTTPRoute and SnippetsFilter for the API and does not include an Ingress object for the
  API
