// Shared palette, three-line academic table, and callout helpers for main.typ and figures.typ

#let navy = rgb("#1b365d")
#let slate = rgb("#4a607a")
#let accent = rgb("#2b6cb0")
#let warn = rgb("#b83b2b")
#let softbg = rgb("#f4f7fa")
#let bordergray = rgb("#cbd5e1")
#let textgray = rgb("#334155")

// Insight callout box
#let takeaway(title: "主要结论", body) = {
  block(
    width: 100%,
    fill: softbg,
    stroke: (left: 2.5pt + navy),
    inset: (left: 10pt, right: 10pt, top: 8pt, bottom: 8pt),
    above: 8pt,
    below: 8pt,
    breakable: false,
  )[
    #set par(first-line-indent: 0pt, leading: 0.72em, justify: true)
    #set text(size: 9.4pt, fill: rgb("#1e293b"))
    #text(font: ("Linux Libertine O", "Noto Sans CJK SC"), weight: "bold", fill: navy)[#title：]
    #body
  ]
}

// Clean academic three-line table wrapper with repeating header support
#let booktabs-table(
  columns: auto,
  align: left,
  font-size: 8.2pt,
  cell-inset: (x: 5pt, y: 4pt),
  ..args,
) = {
  let pos = args.pos()
  let col-count = if type(columns) == array { columns.len() } else { 1 }
  let hdr-cells = pos.slice(0, calc.min(col-count, pos.len()))
  let body-cells = if pos.len() > col-count { pos.slice(col-count) } else { () }

  set text(size: font-size, font: ("Linux Libertine O", "Noto Sans CJK SC"))
  set par(first-line-indent: 0pt, leading: 0.56em, justify: false)
  table(
    columns: columns,
    align: align,
    inset: cell-inset,
    stroke: (x, y) => (
      top: if y == 0 { 1.1pt + navy } else if y == 1 { 0.6pt + slate } else { none },
      bottom: 0.9pt + navy,
    ),
    fill: (x, y) => if y == 0 { rgb("#edf2f7") } else if calc.odd(y) { rgb("#fafbfd") } else { none },
    table.header(..hdr-cells),
    ..body-cells,
  )
}
