# AI Transformation Assessment Dashboard

_Powered by Evidence.dev — deployed on Keboola_

```sql ai_readiness
select * from keboola.ai_readiness
```

```sql latest_year
select * from keboola.ai_readiness where year = 2025
```

```sql adoption
select * from keboola.adoption_timeline
```

## Industry AI Readiness (2025)

<BarChart
  data={latest_year}
  x=industry
  y=ai_readiness_score
  swapXY=true
  sort=true
  colorPalette={['#2563eb', '#3b82f6', '#60a5fa', '#93c5fd', '#bfdbfe', '#dbeafe', '#eff6ff', '#f0f9ff']}
/>

## AI Adaptation Triad — by Industry

The three dimensions of AI susceptibility: **Tokenizability**, **Testability**, and **Accountability**.

<DataTable data={latest_year} rows=all>
  <Column id=industry title="Industry" />
  <Column id=tokenizability title="Tokenizability" fmt="0.0" />
  <Column id=testability title="Testability" fmt="0.0" />
  <Column id=accountability title="Accountability" fmt="0.0" />
  <Column id=ai_readiness_score title="Readiness Score" fmt="0" />
  <Column id=employees_surveyed title="Surveyed" fmt="#,##0" />
</DataTable>

## Adoption Over Time

<LineChart
  data={adoption}
  x=month
  y={['ai_tools_adopted', 'automation_rate_pct']}
  yAxisTitle="Count / %"
  y2=cost_savings_k
  y2AxisTitle="Cost Savings ($K)"
  colorPalette={['#2563eb', '#10b981', '#f59e0b']}
/>

<BigValue
  data={adoption}
  value=cost_savings_k
  title="Latest Cost Savings"
  fmt="$#,##0K"
/>

<BigValue
  data={adoption}
  value=automation_rate_pct
  title="Automation Rate"
  fmt="#0'%'"
/>

<BigValue
  data={adoption}
  value=ai_tools_adopted
  title="AI Tools Adopted"
/>

---

[View Triad Details →](/triad)
