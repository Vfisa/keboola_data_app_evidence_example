# Evidence.dev on Keboola — Demo Data App

This project demonstrates how to deploy an [Evidence.dev](https://evidence.dev) BI-as-code project as a [Keboola Python/JS Data App](https://help.keboola.com/data-apps/python-js/).

## How It Works

```
┌──────────────────────────────────────────────────────────┐
│  Keboola Python/JS Data App Container                    │
│                                                          │
│  0. Keboola Input Mapping:                               │
│     Storage tables → /data/in/tables/*.csv               │
│                                                          │
│  1. setup.sh runs:                                       │
│     npm install          → installs Evidence + Express   │
│     cp CSVs              → /data/in/tables → sources/    │
│     npm run sources      → Evidence reads the CSVs       │
│     npm run build        → builds static HTML site       │
│                                                          │
│  2. supervisord starts:                                  │
│     node server.js       → Express serves /build folder  │
│                                                          │
│  3. Nginx (managed by Keboola):                          │
│     port 8888 → proxy → port 3000 (Express)              │
│                                                          │
│  Result: Evidence static site served at Data App URL     │
└──────────────────────────────────────────────────────────┘
```

## Project Structure

```
evidence-keboola-demo/
├── keboola-config/                    # Required by Keboola
│   ├── nginx/sites/default.conf       # Proxy 8888 → 3000
│   ├── supervisord/services/app.conf  # Start Express server
│   └── setup.sh                       # Install + copy CSVs + build Evidence
├── pages/                             # Evidence markdown pages
│   ├── index.md                       # Dashboard homepage
│   └── triad.md                       # Detailed analysis page
├── sources/                           # Evidence data sources
│   └── keboola/
│       ├── connection.yaml            # CSV connector config
│       ├── ai_readiness.csv           # Sample data (replaced at deploy by Input Mapping)
│       └── adoption_timeline.csv      # Sample data (replaced at deploy by Input Mapping)
├── evidence.config.yaml               # Evidence plugin config
├── package.json                       # Node dependencies
├── server.js                          # Express static file server
└── README.md
```

## Deploying to Keboola

### Step 1 — Push to GitHub

```bash
git init
git add .
git commit -m "Initial Evidence + Keboola demo"
git remote add origin https://github.com/YOUR_USER/evidence-keboola-demo.git
git push -u origin main
```

### Step 2 — Create Data App in Keboola

1. Go to **Data Apps** → **Create Data App**
2. Choose **Python/JS** as the type
3. Enter your GitHub repository URL
4. Select branch `main`
5. (If private repo) Enable **Private repository** and add credentials
6. Click **Deploy**

First deployment will take a few minutes as Evidence installs, fetches data, and builds.

### Step 3 — Refresh Data

Evidence builds data at deploy time. To refresh:

- **Manual**: Click **Redeploy** in the Data App configuration
- **Automated**: Set up a Keboola Flow to trigger redeployment on a schedule

## Connecting to Real Data Sources

This demo uses CSV files, but Evidence supports many databases. To connect to a warehouse:

1. Replace or add a source in `sources/` (e.g., `sources/my_snowflake/connection.yaml`)
2. Add database credentials as **Secrets** in the Keboola Data App config:

   | Key                                        | Value                |
   |--------------------------------------------|----------------------|
   | `#EVIDENCE_SOURCE__my_snowflake__account`   | `your-account`       |
   | `#EVIDENCE_SOURCE__my_snowflake__username`  | `your-user`          |
   | `#EVIDENCE_SOURCE__my_snowflake__password`  | `your-password`      |
   | `#EVIDENCE_SOURCE__my_snowflake__database`  | `your-database`      |
   | `#EVIDENCE_SOURCE__my_snowflake__warehouse` | `your-warehouse`     |

   The `#` prefix encrypts the value. Keboola strips the `#` and makes the variable
   available as an environment variable, which Evidence reads automatically.

3. Add the corresponding Evidence plugin to `package.json` and `evidence.config.yaml`
4. Push and redeploy

## How Data Flows from Keboola to Evidence

This project uses **Keboola Input Mapping** as its data source:

1. Configure **Input Mapping** in the Data App settings to select Storage tables
2. Keboola loads them as CSV files into `/data/in/tables/` before the app starts
3. `setup.sh` copies those CSVs into Evidence's `sources/keboola/` directory
4. Evidence reads them via its CSV connector and builds pages from the data

The CSV filenames become table names in Evidence SQL. For example, if your
Input Mapping produces `/data/in/tables/ai_readiness.csv`, you query it as:

```sql
select * from keboola.ai_readiness
```

To refresh data: update the source tables in Keboola Storage, then **Redeploy**
the Data App (or trigger redeployment via a Flow).

## Local Development

```bash
npm install
npm run sources
npm run dev
# Opens at http://localhost:3000
```

## Key Design Decisions

- **Express instead of pure Nginx**: Keboola sends a POST request to `/` on startup.
  Static file serving doesn't handle POST, so a thin Express layer ensures the
  health check passes while serving the same static files.

- **Build at deploy time**: Evidence queries run during `setup.sh`, not at runtime.
  This means fast page loads but data is a snapshot from the last deploy.

- **CSV demo data**: Easily replaceable with any Evidence-supported data source
  (Snowflake, BigQuery, Postgres, DuckDB, etc.) by adding the plugin and secrets.
