# AI Transformation Assessment Dashboard

_Powered by Evidence, deployed on Keboola_

{% callout type="info" title="Live from Keboola Storage" %}
Every chart on this page queries the `in.c-evidence_test` bucket through the Keboola Query Service when the page loads.
Change a table in Storage and reload: nothing to rebuild or redeploy.
{% /callout %}

```sql readiness
-- Keboola tables are untyped (text) unless columns are typed, so cast once here.
-- Keboola column names are lowercase and case-sensitive: quote them.
select
  "industry" as "industry",
  "year"::integer as "year",
  -- button_group filters send text ('2025') and an unquoted column name,
  -- so filter on a text copy of the year named in uppercase (SURVEY_YEAR).
  "year"::varchar as survey_year,
  "tokenizability"::float as "tokenizability",
  "testability"::float as "testability",
  "accountability"::float as "accountability",
  "ai_readiness_score"::integer as "ai_readiness_score",
  "employees_surveyed"::integer as "employees_surveyed"
from "in.c-evidence_test"."ai_readiness"
```

```sql adoption
select
  to_date("month", 'YYYY-MM') as "month",
  "ai_tools_adopted"::integer as "ai_tools_adopted",
  "automation_rate_pct"::float as "automation_rate_pct",
  "cost_savings_k"::float as "cost_savings_k",
  "client_satisfaction"::float as "client_satisfaction"
from "in.c-evidence_test"."adoption_timeline"
```

```sql latest_month
select * from {{adoption}}
order by "month" desc
limit 1
```

{% button_group
    id="year"
    title="Survey year"
    data="readiness"
    value_column="SURVEY_YEAR"
    initial_value="2025"
/%}

## Industry AI readiness

{% horizontal_bar_chart
    data="readiness"
    filters=["year"]
    y="industry"
    x="sum(ai_readiness_score)"
    y_sort="desc"
/%}

## AI adaptation triad by industry

The three dimensions of AI susceptibility: **Tokenizability**, **Testability** and **Accountability**.

{% table data="readiness" filters=["year"] %}
    {% dimension value="industry" title="Industry" /%}
    {% measure value="avg(tokenizability)" title="Tokenizability" fmt="num1" /%}
    {% measure value="avg(testability)" title="Testability" fmt="num1" /%}
    {% measure value="avg(accountability)" title="Accountability" fmt="num1" /%}
    {% measure value="sum(ai_readiness_score)" title="Readiness score" fmt="num0" /%}
    {% measure value="sum(employees_surveyed)" title="Surveyed" fmt="num0" /%}
{% /table %}

## Adoption over time

{% big_value data="latest_month" value="max(cost_savings_k)" title="Latest cost savings ($K)" fmt="num0" /%}
{% big_value data="latest_month" value="max(automation_rate_pct)" title="Automation rate (%)" fmt="num0" /%}
{% big_value data="latest_month" value="max(ai_tools_adopted)" title="AI tools adopted" fmt="num0" /%}

{% combo_chart data="adoption" x="month" date_grain="month" y2_fmt="num0" %}
    {% line y="sum(ai_tools_adopted)" /%}
    {% line y="sum(automation_rate_pct)" /%}
    {% line y="sum(cost_savings_k)" axis="y2" /%}
{% /combo_chart %}

---

[View triad details →](/triad)
