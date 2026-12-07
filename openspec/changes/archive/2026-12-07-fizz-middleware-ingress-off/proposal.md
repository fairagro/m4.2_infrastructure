## Why

Fizz DNS for `middleware-test.fairagro.net` now points at the Gateway LB; dual-path Ingress is leftover config and a
second traffic path. Operators confirmed Gateway live check succeeded. Disable Ingress so Gateway is the sole external
entry (elise pattern). Draven stays dual-path until its own cutover
([#151](https://github.com/fairagro/m4.2_infrastructure/issues/151)).

## What Changes

- Set fizz `api.ingress.enabled: false` while keeping host/tls blocks for rollback
- Keep fizz `api.httpRoute` + `clientTls` + stable ListenerSet `parentRefs` unchanged
- MODIFIED `middleware-gateway`: fizz becomes Gateway-sole (drop dual-path trial language); purpose text no longer says
  fizz dual-paths
- Draven wording in the same capability stays as-is for this change (still dual-path / later Ingress-off via #151)

## Capabilities

### New Capabilities

- (none)

### Modified Capabilities

- `middleware-gateway`: Fizz requirement moves from dual-path trial to Gateway as sole external entry
  (`api.ingress.enabled: false`); dual-path scenario removed/replaced

## Impact

- `environments/fizz/values/fairagro-advanced-middleware.yaml`
- Argo on fizz: Ingress pruned after sync; HTTPRoute + SnippetsFilter remain
- Rollback: re-enable Ingress in values and/or point DNS back at Ingress LB
- No chart/OCI pin change; no draven values in this slice
