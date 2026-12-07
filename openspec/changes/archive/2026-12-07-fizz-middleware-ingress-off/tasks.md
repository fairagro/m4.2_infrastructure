## 1. Fizz values (Ingress-off)

- [x] 1.1 Set `api.ingress.enabled: false` in `environments/fizz/values/fairagro-advanced-middleware.yaml`; keep
      host/tls/annotations; update comment to Gateway-sole (elise pattern)
- [x] 1.2 Leave `api.httpRoute` / `clientTls` / `parentRefs` unchanged

## 2. Verification

- [x] 2.1 `helm template` fizz advanced-middleware: no API Ingress object; HTTPRoute + SnippetsFilter present
- [x] 2.2 Spot-check: elise still Gateway-sole; draven still dual-path (`ingress.enabled: true`)

## 3. Docs / handoff

- [x] 3.1 Note rollback in PR body (re-enable Ingress and/or DNS to Ingress LB); link sub-issue #151 for draven
