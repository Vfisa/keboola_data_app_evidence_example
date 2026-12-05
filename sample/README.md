# Sample data

The report in this repository reads two tables from Keboola Storage. Load these CSV
files into your project before you deploy the data app.

| File | Bucket | Table | Table ID |
| --- | --- | --- | --- |
| `ai_readiness.csv` | `in.c-evidence_test` | `ai_readiness` | `in.c-evidence_test.ai_readiness` |
| `adoption_timeline.csv` | `in.c-evidence_test` | `adoption_timeline` | `in.c-evidence_test.adoption_timeline` |

The bucket is in stage **in** and is named **evidence_test** (Keboola adds the `c-`
prefix). Keep the table names exactly as above: the pages query them by name.

## Upload in the Keboola UI

1. **Storage → Create bucket**: stage `in`, name `evidence_test`.
2. Open the bucket, **Create table → CSV file**, pick `ai_readiness.csv`, and name
   the table `ai_readiness`. No primary key is needed.
3. Repeat with `adoption_timeline.csv` → `adoption_timeline`.

## Upload with kbagent

```bash
kbagent storage upload-table --table-id in.c-evidence_test.ai_readiness --file sample/ai_readiness.csv
kbagent storage upload-table --table-id in.c-evidence_test.adoption_timeline --file sample/adoption_timeline.csv
```

`upload-table` creates the bucket and the tables if they don't exist (all columns as text).

## Columns

All columns arrive as text (untyped tables). The pages cast them in SQL, so you
don't need to define column types. If you do, the casts still work.

**`ai_readiness`**: one row per industry and survey year (8 industries × 2024, 2025).

| Column | Meaning |
| --- | --- |
| `industry` | Industry name |
| `tokenizability` | How much of the work can be expressed as tokens (0–10) |
| `testability` | How easily AI output can be checked (0–10) |
| `accountability` | How much the work needs a responsible human (0–10) |
| `ai_readiness_score` | Overall readiness score (0–100) |
| `employees_surveyed` | Survey sample size |
| `year` | Survey year |

**`adoption_timeline`**: one row per month (2024-01 to 2025-03).

| Column | Meaning |
| --- | --- |
| `month` | Month as `YYYY-MM` |
| `ai_tools_adopted` | Number of AI tools in use |
| `automation_rate_pct` | Share of automated processes (%) |
| `cost_savings_k` | Monthly cost savings ($K) |
| `client_satisfaction` | Client satisfaction (0–10) |

## How the pages address the tables

| Backend | In SQL |
| --- | --- |
| BigQuery | `` `in_c_evidence_test`.`ai_readiness` `` (dataset = bucket ID with `.` and `-` replaced by `_`) |
| Snowflake | `"in.c-evidence_test"."ai_readiness"` (quote the schema, table and lowercase column names) |
