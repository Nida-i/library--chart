# library--chart

Helm library chart shared by the components of the organization. A component keeps a small chart with its own name and version; the templates and the default values come from here.

## Usage

```yaml
# deploy/helm/<component>/Chart.yaml
apiVersion: v2
name: <component>
type: application
version: 0.0.0
appVersion: "0.0.0"
dependencies:
  - name: library--chart
    version: 0.1.0
    repository: oci://ghcr.io/nida-i/charts
```

```yaml
# deploy/helm/<component>/templates/all.yaml
{{ include "library--chart.all" . }}
```

The component's own `values.yaml` only lists what differs from the defaults in [`values.yaml`](values.yaml). Values are written at the root, not under a `library--chart` key. Priority, lowest to highest: library, component, environment.

## What it deploys

| Resource | When |
|---|---|
| Deployment, Service, ConfigMap (`application.yml`) | Always |
| Secret | `secretEnv` is not empty |
| ConfigMap of extra files | `files` is not empty |
| PostgreSQL (StatefulSet, Service, volume) | `postgresql.enabled` |
| Ingress | `ingress.enabled` |

## Database

Two exclusive options. Both need `secretEnv.DB_USERNAME` and `secretEnv.DB_PASSWORD`, compute `DB_URL` and wait for the database before starting the component.

- `postgresql.enabled: true`: a PostgreSQL deployed with the component.
- `externalDatabase.host`: an existing PostgreSQL, inside or outside the cluster.

## Extra files

```yaml
files:
  collection.json: |
    { ... }
```

Mounted read-only in `/application/files`. Changing a file restarts the pods.

## Changing the chart

1. Increase `version` in `Chart.yaml`: a published version never changes. CI checks it.
2. Run `bash tests/run.sh` (needs Helm and Docker). Test cases are in `tests/component/ci`.
3. Merging into `main` publishes the chart, the tag and the GitHub Release.
