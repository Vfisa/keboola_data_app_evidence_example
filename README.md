# Evidence on Keboola: data app template

An [Evidence](https://evidence.dev) report that runs as a Keboola
[Python/JS data app](https://help.keboola.com/data-apps/) and queries Keboola
Storage **live** through the Keboola Query Service. There's no build step and no
redeploy to refresh data: every page view reads the current tables.

```
Keboola data app container
├── setup.sh       downloads the Evidence binary
├── supervisord    runs `evidence serve` on 127.0.0.1:3000
└── nginx :8888    proxies to Evidence and answers Keboola's startup POST /
        │
        └── connection.yaml (type: keboola) → Query Service → the app's workspace
```

## Deploy

1. Copy this repository: use it as a template, or fork it.
2. In Keboola: **Data Apps → Create Data App → Python/JS**, and point it at your copy.
3. **Advanced Settings → Storage Access**: turn it on. Don't add writable tables.
4. **Authentication**: choose an identity provider or a password.
5. **Secrets**: set `EVIDENCE_VERSION` to an Evidence release that includes the
   Keboola connector, or `EVIDENCE_BINARY_URL` to a Linux build. Optionally set
   `EVIDENCE_TELEMETRY_DISABLED` = `1`.
6. Deploy.

Every signed-in viewer can query any table the app's workspace can read, not only
the ones on these pages. Restrict who can open the app.

## Write your own pages

Pages live in `pages/` as Markdown with SQL. Queries use the SQL of the project's
backend: these examples are for **BigQuery**, where bucket `in.c-evidence_test`
is the dataset `in_c_evidence_test`. On **Snowflake** write
`"in.c-evidence_test"."ai_readiness"` instead.

Keboola tables are untyped (text) unless you define column types, so cast numbers
and dates in the query, as `pages/index.md` does.

Preview locally with the Evidence CLI and a `connection.yaml` that points at a
workspace. See the
[Keboola connector docs](https://docs.evidence.dev/direct-connectors/keboola).

## Files

| Path | Purpose |
| --- | --- |
| `connection.yaml` | `type: keboola`. Everything else comes from the data app. |
| `keboola-config/setup.sh` | Downloads the Evidence binary for the container's architecture. |
| `keboola-config/supervisord/services/app.conf` | Starts `evidence serve`. |
| `keboola-config/nginx/sites/default.conf` | Port 8888 → Evidence, plus Keboola's startup check. |
| `pages/` | The report. |
