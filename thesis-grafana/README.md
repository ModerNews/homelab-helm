# thesis-grafana

Grafana over the engineering thesis bench's metrics.

Reads one datasource: `thesis-metrics` (`../thesis-metrics`), the long-lived
store the bench remote-writes into. It deliberately does **not** read anything
on the bench itself — that cluster is destroyed and rebuilt per test run, and
its own Grafana goes with it.

## One manual step before it starts

The admin credential comes from Vault through VSO, not from git and not from
the upstream chart's generator (which mints a new random password on every
render and leaves the Application permanently OutOfSync). Write the entry once:

```sh
vault kv put secret/grafana/thesis admin-user=admin admin-password=<password>
```

Until that exists, `Secret/thesis-grafana-admin` is not created and the pod
stays pending on it. That is the intended failure: a Grafana that came up with
a password nobody chose would be worse.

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
