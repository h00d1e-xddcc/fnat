# Claudian widgets

Use a widget when a visual comparison or changing an input helps answer the question. Give the takeaway in the reply. Use Markdown for a few exact values and Mermaid for a simple flow.

Adapt one of these examples directly. Keep a blank line around each top-level fence and give it a short plain-text title without quotes or backticks. The title names the frame for assistive technology. Keep data inline. Network requests fail and interactions stay local.

## Number and chart

```claudian-widget title="Monthly revenue in US dollars" libs="chartjs"
<div data-kpi="June revenue · USD" data-note="Double January's $12,000">$24,000</div>
<canvas data-chart="line" data-labels="Jan,Feb,Mar,Apr,May,Jun" data-values="12000,15000,14000,19000,23000,24000" data-format="USD" aria-label="Monthly revenue"></canvas>
```

- Put the answer first. A `data-kpi` div takes a label, plain text value and optional note. Use it alone or group several in `<div class="w-grid">`.
- Use `line` for trends at even intervals or `bar` for categories. Include `libs="chartjs"` only for charts. Give one raw number per label. Omit `data-format` for plain numbers, give a currency code, or use `data-unit=" ms"` for a suffix. For labels with commas use `data-labels='["1,000","2,000"]'`.
- Markup previews as you write. Charts and scripts run once the fence closes. Label illustrative data and keep units visible.

## Switch views and show a share

```claudian-widget title="Plan pricing"
<div class="w-tabs">
  <section data-tab="Monthly"><div data-kpi="Per month">$12</div></section>
  <section data-tab="Annual">
    <div data-kpi="Per year">$120</div>
    <div data-share="16.67" data-left="Save $24" data-right="Pay $120"></div>
  </section>
</div>
```

Each direct section becomes a view. The first opens by default. A `data-share` div works anywhere. Supply a percentage from 0 to 100 and label both parts, highlighted share first.

## Live calculation

```claudian-widget title="Ten years of compound interest"
<script>
const usd = n => widget.format(Math.round(n), 'USD');
widget.slider({label:'Annual rate', value:5, max:15, step:0.5, unit:'%'}, r => {
  const total = 1000 * (1 + r/100) ** 10;
  return {label:'10-year balance in USD, compounded annually', value:usd(total),
    share:100*(total-1000)/total, left:'Interest '+usd(total-1000), right:'Deposit $1,000'};
});
</script>
```

Call `widget.slider` directly in the inline script where the card should appear. Set `label` and `value`. Defaults are `min:0, max:100, step:1` and no unit. Return a label and value, optionally a note and the three share fields. Check both endpoints. Round only for display.

## Custom HTML

For custom work read `html.md` for built-in classes, theme and sandbox rules. Examples in this folder include `charts.md` for Chart.js and updates, `diagrams.md` for SVG, `explainers.md` for custom controls or `mockups.md` for interface sketches.
