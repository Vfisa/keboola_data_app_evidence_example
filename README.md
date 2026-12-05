# Evidence on Keboola: data app example

An [Evidence](https://evidence.dev) report that runs as a Keboola
[Python/JS data app](https://help.keboola.com/data-apps/) and queries Keboola
Storage **live** through the Keboola Query Service, using Evidence's Keboola
connector. There's no build step and no redeploy to refresh data: every page view
reads the current tables.

```
Keboola data app container
├── setup.sh       (image build) downloads the Evidence binary
├── supervisord    start.sh picks bigquery/ or snowflake/, runs `evidence serve` on 127.0.0.1:3000
└── nginx :8888    proxies to Evidence and answers Keboola's startup POST /
        │
        └── connection.yaml (type: keboola) → Query Service → the app's workspace
                                                              → in.c-evidence_test
```

The report (an AI transformation assessment) has two pages:

- **Dashboard** (`pages/index.md`): readiness by industry, the tokenizability /
  testability / accountability triad, and adoption over time, with a survey-year
  selector.
- **Triad details** (`pages/triad.md`): year-over-year change and a
  tokenizability-vs-testability bubble chart.

## Repository layout

| Path | Purpose |
| --- | --- |
| `sample/` | The two CSV tables and [where to upload them](sample/README.md). |
| `bigquery/` | The report for BigQuery projects: `connection.yaml` + `pages/`. |
| `snowflake/` | The same report in Snowflake SQL. |
| `keboola-config/setup.sh` | Runs during the image build: downloads Evidence. Runtime variables aren't available here. |
| `keboola-config/start.sh` | Runs at start: detects the project's backend and serves `bigquery/` or `snowflake/`. |
| `keboola-config/supervisord/services/app.conf` | Runs `start.sh`. |
| `keboola-config/nginx/sites/default.conf` | Port 8888 → Evidence, plus Keboola's startup check. |
| `pyproject.toml`, `uv.lock` | Empty Python project the data app image build requires. Nothing is installed. |

The two reports are identical apart from SQL: the Query Service passes SQL to the
project's backend unchanged, so a page is written for one backend.

## Deploy

1. **Load the sample data**: create bucket `in.c-evidence_test` with tables
   `ai_readiness` and `adoption_timeline` from [`sample/`](sample/README.md).
2. In Keboola: **Data Apps → Create Data App → Python/JS**, and point it at this
   repository (or your copy) and branch.
3. **Advanced Settings → Storage Access**: turn it on. Don't add writable tables.
4. **Authentication**: choose an identity provider or a password.
5. Deploy, and open the app.

No secrets, workspace or Storage token are needed: Keboola injects the token,
workspace, branch and Query Service URL, and the connector reads them.

Optional secrets:

| Secret | Value |
| --- | --- |
| `EVIDENCE_BINARY_URL` | A Linux Evidence build. Default: the [Keboola connector preview build](https://github.com/Vfisa/evidence/releases/tag/keboola-connector-preview.2), until the connector is in an Evidence release. |
| `EVIDENCE_VERSION` | An Evidence release that includes the connector (instead of the preview build). |
| `EVIDENCE_PROJECT` | `bigquery` or `snowflake`. Default: detected from the project's backend. |
| `EVIDENCE_TELEMETRY_DISABLED` | `1` to turn off Evidence telemetry. |

To see that data is live, change a value in `in.c-evidence_test.ai_readiness` and
reload the page.

## Security

The app queries with the data app's workspace, so every signed-in viewer can read
any table that workspace can read, not only the ones on these pages (Evidence's
`/api/query` relays the SQL the browser sends). Restrict who can open the app, and
never give it writable tables. Keboola's row-level security isn't supported yet.

## Local development

Run the Evidence CLI with credentials for a workspace. Add these to the report's
`connection.yaml` (don't commit the token):

```yaml
type: keboola
kbc_url: https://connection.us-east4.gcp.keboola.com
token: ${KBC_TOKEN}           # needs read access to every bucket
branch_id: "123"              # numeric default branch ID
workspace_id: "456"           # numeric workspace ID, not the ULID in the UI URL
buckets: ["in.c-evidence_test"]
```

```bash
evidence --project bigquery validate   # checks pages against the live catalog
evidence --project bigquery dev        # local preview
```

Without credentials, `evidence validate` still checks page syntax.
See the [Keboola connector docs](https://github.com/Vfisa/evidence/blob/main/docs/direct-connectors/keboola.mdx)
and the [data app guide](https://github.com/Vfisa/evidence/blob/main/docs/self-host/keboola.mdx).

## Writing your own pages

- Evidence pages are Markdown with SQL fences and Markdoc tags, for example
  `{% bar_chart data="q" x="..." y="sum(col)" /%}`. Queries reference each other
  with `{{query_name}}`.
- Keboola tables are untyped (text) unless you define column types: cast numbers
  and dates once in a base query, as the pages here do.
- On Snowflake, quote the lowercase Keboola column names and alias them back to
  lowercase (`"year"::integer as "year"`).
