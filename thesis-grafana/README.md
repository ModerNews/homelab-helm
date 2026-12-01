# thesis-grafana

Grafana over the engineering thesis bench's metrics.

Reads one datasource: `thesis-metrics` (`../thesis-metrics`), the long-lived
store the bench remote-writes into. It deliberately does **not** read anything
on the bench itself — that cluster is destroyed and rebuilt per test run, and
its own Grafana goes with it.

## One manual step before it starts

The admin credential is a Secret created directly on the cluster — not a
literal in git, and not the upstream chart's generator, which mints a new
random password on every render and leaves the Application permanently
OutOfSync with selfHeal cycling the pod. Create it once:

```sh
kubectl -n monitoring create secret generic thesis-grafana-admin \
  --from-literal=admin-user=admin \
  --from-literal=admin-password="$(openssl rand -base64 24)"
```

Not VSO/Vault like this repo's OIDC clients: Vault's `vso` Kubernetes auth role
does not bind the `default` service account in `monitoring`, so a
VaultStaticSecret here fails its login with 403, and the sync-wave ordering
then blocks the whole release. Binding another namespace is a change to live
Vault config that nothing in this repository declares, so this follows the
`secret.example.yaml` convention (`../wireguard`) instead.

## Where it is

`https://thesis-grafana.gruzin.eu` — the record is public DNS pointing at the
Tailscale address, like the rest of this cluster's apps, so it resolves only
where Tailscale does. The bench itself never talks to this hostname; it writes
to the WireGuard tunnel address by IP.

## Attributing a series to a run

Everything in the store carries `bench="thesis"` and
`collector="thesis-metrics"`. There is no `variant` label — see the note in the
thesis repository's `platform/monitoring/values.yaml` — so a panel is scoped to
a variant by the time window of the run, which the run artifact records
alongside its `variant` and `run_id`.
