## Context

Fizz already enables `api.httpRoute` with optional client TLS and stable ListenerSet `parentRefs` (merged #135). Ingress
remained enabled for dual-path while DNS still targeted the Ingress LB. Operators have moved DNS for
`middleware-test.fairagro.net` to the Gateway LB and confirmed the path works. Elise already uses
`api.ingress.enabled: false`. Draven dual-path / Ingress-off is deferred (#151).

## Goals / Non-Goals

**Goals:**

- Make fizz Gateway-sole via values (`ingress.enabled: false`), host/tls retained for rollback
- Align `middleware-gateway` main-spec language with fizz Gateway-sole
- Verify with `helm template`: no Ingress; HTTPRoute + SnippetsFilter remain

**Non-Goals:**

- Draven Ingress-off or DNS (#151 / open `draven-middleware-gateway-api`)
- Chart pin bumps, image tags, ListenerSet / clientTls changes
- Changing public DNS records from this repo

## Decisions

1. **Values-only flip (mirror elise)** — Set `api.ingress.enabled: false` in
   `environments/fizz/values/fairagro-advanced-middleware.yaml`; keep hosts/tls/annotations. _Alternative:_ delete
   ingress block (rejected — harder rollback).

2. **MODIFIED fizz requirement in place** — Replace dual-path / SHOULD-disable wording with SHALL Gateway-sole
   (`ingress.enabled: false`), same shape as elise. _Alternative:_ ADDED separate requirement (rejected — one fizz
   external-entry contract).

3. **Leave draven scenarios untouched in this change** — Even if some main-spec text is stale vs live dual-path, fixing
   draven belongs with #151 / the open draven change.

## Risks / Trade-offs

- **[Risk] DNS still hits Ingress on some resolvers** → Mitigation: operator confirmed cutover; rollback by re-enabling
  Ingress and/or DNS to Ingress LB
- **[Risk] Argo self-heal recreates Ingress until values sync** → Mitigation: merge/sync values; do not rely on manual
  kubectl delete
- **[Trade-off] Spec still describes outdated draven Ingress-only scenario** → Accepted until #151

## Migration Plan

1. Merge values + spec delta; fizz Argo syncs (tracks `main`)
2. Confirm Ingress gone; HTTPRoute Accepted; public DNS check with/without client cert
3. Rollback: `ingress.enabled: true` (+ DNS to Ingress LB if needed)

## Open Questions

- None for this slice (DNS cutover and `use opsx` locked by operator).
