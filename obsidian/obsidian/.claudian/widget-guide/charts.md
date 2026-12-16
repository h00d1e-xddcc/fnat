# Charts

For a fixed line or bar use `canvas[data-chart]` from the quick start. Use `widget.chart` to update a series from code. Include `libs="chartjs"` in the fence. The helper handles sizing, colors, fonts, axes, hover values and accessible text. Show the takeaway while the chart loads.

```claudian-widget title="Monthly revenue in US dollars" libs="chartjs"
<div class="w-caption">June revenue · USD</div>
<div class="w-hero">$24,000</div>
<div class="w-caption">Double January's $12,000</div>
<div class="w-plot"><canvas id="revenue" aria-label="Monthly revenue"></canvas></div>
<script>
widget.chart('revenue', {
  type: 'line',
  labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
  values: [12000, 15000, 14000, 19000, 23000, 24000],
  format: 'USD'
});
</script>
```

- Pass the canvas ID without `#`. The `w-plot` wrapper reserves 200–280 px during streaming, depending on width. A bare canvas gets a wrapper when the script runs.
- Choose `type: 'line'` for trends or `type: 'bar'` for categories and discrete periods. Supply short `labels` and one numeric entry in `values` per label. Bars start at zero.
- Omit `format` for plain numbers. Pass a currency code like `'EUR'` or a function like `n => n + ' ms'` for other units. Large axis labels can shorten to $25K. Hover for the full value.
- Save the returned Chart instance to update it from controls as in `explainers.md`. The text alternative updates with the chart. Keep any visible summary in sync too.
- Use the supplied data, label illustrative values and round only for display.

## Custom charts

Use `new Chart(canvas, config)` directly for multiple series, horizontal bars, stacked bars, scatter plots or custom scales. Give the canvas a dedicated `w-plot` parent, set `maintainAspectRatio: false` and `animation: false`, and use the theme tokens for fonts, data, grid and tooltips. Label the canvas and include the key values in text.

- Use category labels for evenly spaced dates. For uneven dates, use numeric timestamps on a `linear` x-axis and format ticks and tooltips as dates. The bundle has no date adapter for `time` scales.
- For long names use `indexAxis: 'y'`, allow about 28 px per row plus 40 px for the axis and wrap labels with arrays of lines. Start bars at zero.
- Use one palette color per series, distinguish overlapping lines with dashes or point shapes and put the legend below the plot. Mute context series to emphasize one trend.
