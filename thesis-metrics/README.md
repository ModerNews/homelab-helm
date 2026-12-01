# thesis-metrics

A long-lived Prometheus that stores the engineering thesis bench's metrics.

The bench (`~/Projects/thesis/iac`) is a throwaway six-node RKE2 cluster that is
**destroyed and rebuilt for every test run**, and its own Prometheus stores on an
`emptyDir` — chapter 3 of the thesis lists no storage provisioner, so that TSDB
does not survive even a pod restart. The cost measures of section 5.4.2 are read
entirely from metrics, so without somewhere off-bench to put them there is
nothing left to re-read or plot once a run ends.

This chart is that somewhere. It scrapes nothing: the bench's Prometheus
remote-writes to it over the WireGuard tunnel, and this one only stores.

## How the samples get here

```
bench Prometheus (10.2.20.0/24)
  └─ remote_write → 10.10.0.104:9201        the wireguard pod's tunnel address
       └─ DNAT (../wireguard)               → thesis-metrics.monitoring:9090
            └─ /api/v1/write                --web.enable-remote-write-receiver
```

`10.10.0.104` is the `wireguard` release's own tunnel address, and the DNAT for
port 9201 is declared in `../wireguard/values.yaml` under `forward.ports`. The
bench side is `platform/monitoring/values.yaml` in the thesis repository.

## Reading it afterwards

`https://thesis-metrics.gruzin.eu` (Prometheus' own UI), or point Grafana at the
in-cluster Service. Every series carries `bench="thesis"` and
`collector="thesis-metrics"`; which **variant** a series belongs to is resolved
through the run artifact, which records the variant, the run id and the run's
start and end — the same window that matches a series to a scenario result.
A `variant` label is not stamped here on purpose, see the note in the bench's
values.

## Retention

400 days and 20 GiB, which has to cover the whole measurement campaign
(section 5.4.3 asks for five runs of each of three variants) rather than a
week. `local-path` is the only storage class in this cluster, so the volume is
node-local — if the node is rebuilt, this store goes with it.
