# AI Adaptation Triad — Detailed Analysis

```sql all_data
select * from keboola.ai_readiness
```

```sql year_comparison
select
  a.industry,
  a.ai_readiness_score as score_2024,
  b.ai_readiness_score as score_2025,
  b.ai_readiness_score - a.ai_readiness_score as yoy_change,
  round((b.ai_readiness_score - a.ai_readiness_score) * 100.0 / a.ai_readiness_score, 1) as yoy_pct
from keboola.ai_readiness a
join keboola.ai_readiness b on a.industry = b.industry
where a.year = 2024 and b.year = 2025
order by yoy_change desc
```

## Year-over-Year Readiness Change

<BarChart
  data={year_comparison}
  x=industry
  y=yoy_change
  swapXY=true
  sort=true
  title="AI Readiness Score Change (2024 → 2025)"
  colorPalette={['#10b981']}
/>

<DataTable data={year_comparison} rows=all>
  <Column id=industry title="Industry" />
  <Column id=score_2024 title="2024 Score" />
  <Column id=score_2025 title="2025 Score" />
  <Column id=yoy_change title="Change" />
  <Column id=yoy_pct title="Change %" fmt="0.0'%'" />
</DataTable>

## Tokenizability vs Testability (2025)

```sql scatter_data
select * from keboola.ai_readiness where year = 2025
```

<ScatterPlot
  data={scatter_data}
  x=tokenizability
  y=testability
  size=ai_readiness_score
  tooltipTitle=industry
  xAxisTitle="Tokenizability"
  yAxisTitle="Testability"
  colorPalette={['#2563eb']}
/>

> Industries in the **upper-right** quadrant have both high tokenizability and testability — making them most susceptible to near-term AI disruption.

---

[← Back to Dashboard](/)
