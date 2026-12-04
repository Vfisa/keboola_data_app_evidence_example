# AI Transformation Assessment

_Evidence on Keboola: queried live from Keboola Storage through the Query Service._

```sql readiness
-- Keboola tables are untyped (text) by default, so cast once here.
select
  industry,
  cast(year as int64) as year,
  cast(tokenizability as float64) as tokenizability,
  cast(testability as float64) as testability,
  cast(accountability as float64) as accountability,
  cast(ai_readiness_score as int64) as ai_readiness_score,
  cast(employees_surveyed as int64) as employees_surveyed
from `in_c_evidence_test`.`ai_readiness`
```

```sql adoption
select
  parse_date('%Y-%m', month) as month,
  cast(ai_tools_adopted as int64) as ai_tools_adopted,
  cast(automation_rate_pct as float64) as automation_rate_pct,
  cast(cost_savings_k as float64) as cost_savings_k,
  cast(client_satisfaction as float64) as client_satisfaction
from `in_c_evidence_test`.`adoption_timeline`
```

```sql latest_year
select * from {{readiness}} where year = 2025
```

{% big_value data="adoption" value="max(cost_savings_k)" title="Cost savings ($K)" fmt="num0" /%}
{% big_value data="adoption" value="max(automation_rate_pct)" title="Automation rate (%)" fmt="num0" /%}
{% big_value data="adoption" value="max(ai_tools_adopted)" title="AI tools adopted" fmt="num0" /%}

## Industry AI readiness (2025)

{% horizontal_bar_chart data="latest_year" y="industry" x="sum(ai_readiness_score)" /%}

## AI adaptation triad by industry

{% table data="latest_year" %}
    {% dimension value="industry" /%}
    {% measure value="avg(tokenizability)" fmt="num1" /%}
    {% measure value="avg(testability)" fmt="num1" /%}
    {% measure value="avg(accountability)" fmt="num1" /%}
    {% measure value="sum(ai_readiness_score)" fmt="num0" /%}
    {% measure value="sum(employees_surveyed)" fmt="num0" /%}
{% /table %}

## Adoption over time

{% line_chart data="adoption" x="month" y="sum(automation_rate_pct)" /%}

{% bar_chart data="adoption" x="month" y="sum(cost_savings_k)" /%}

[Year-over-year details →](/triad)
