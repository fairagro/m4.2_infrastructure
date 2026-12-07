## RENAMED Requirements

- FROM: `### Requirement: Fizz enables HTTPRoute with optional client TLS (dual-path)`
- TO: `### Requirement: Fizz exposes Middleware API via Gateway as sole external entry`

## MODIFIED Requirements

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
