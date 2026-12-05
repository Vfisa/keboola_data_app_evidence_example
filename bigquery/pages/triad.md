# AI Adaptation Triad: Detailed Analysis

```sql readiness
select
  industry,
  cast(year as int64) as year,
  -- button_group filters send text ('2025'), so filter on a text copy of the year.
  cast(year as string) as survey_year,
  cast(tokenizability as float64) as tokenizability,
  cast(testability as float64) as testability,
  cast(ai_readiness_score as int64) as ai_readiness_score
from `in_c_evidence_test`.`ai_readiness`
```

```sql year_comparison
select
  a.industry,
  a.ai_readiness_score as score_2024,
  b.ai_readiness_score as score_2025,
  b.ai_readiness_score - a.ai_readiness_score as yoy_change,
  round((b.ai_readiness_score - a.ai_readiness_score) * 100.0 / a.ai_readiness_score, 1) as yoy_pct
from {{readiness}} a
join {{readiness}} b on a.industry = b.industry
where a.year = 2024 and b.year = 2025
```

## Year-over-year readiness change

{% horizontal_bar_chart
    data="year_comparison"
    title="AI readiness score change (2024 → 2025)"
    y="industry"
    x="sum(yoy_change)"
    y_sort="desc"
/%}

{% table data="year_comparison" %}
    {% dimension value="industry" title="Industry" /%}
    {% measure value="sum(score_2024)" title="2024 score" fmt="num0" /%}
    {% measure value="sum(score_2025)" title="2025 score" fmt="num0" /%}
    {% measure value="sum(yoy_change)" title="Change" fmt="num0" /%}
    {% measure value="sum(yoy_pct)" title="Change %" fmt="num1" /%}
{% /table %}

## Tokenizability vs testability

{% button_group
    id="year"
    title="Survey year"
    data="readiness"
    value_column="survey_year"
    initial_value="2025"
/%}

{% bubble_chart
    data="readiness"
    filters=["year"]
    x="avg(tokenizability)"
    y="avg(testability)"
    size="sum(ai_readiness_score)"
    point_title="industry"
/%}

{% callout type="info" %}
Industries in the **upper-right** have both high tokenizability and high testability, which makes them the most susceptible to near-term AI disruption.
{% /callout %}

---

[← Back to dashboard](/)
