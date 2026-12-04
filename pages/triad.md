# AI Adaptation Triad: year over year

```sql year_comparison
with scores as (
  select industry, cast(year as int64) as year, cast(ai_readiness_score as int64) as score
  from `in_c_evidence_test`.`ai_readiness`
)
select
  a.industry,
  a.score as score_2024,
  b.score as score_2025,
  b.score - a.score as yoy_change,
  round((b.score - a.score) * 100.0 / a.score, 1) as yoy_pct
from scores a
join scores b on a.industry = b.industry
where a.year = 2024 and b.year = 2025
order by yoy_change desc
```

{% horizontal_bar_chart data="year_comparison" y="industry" x="sum(yoy_change)" /%}

{% table data="year_comparison" /%}
