#import "@preview/touying:0.6.3": *
#import themes.university: *
#import "@preview/cetz:0.4.1"

// --- Academic palette (aligned with paper/helpers.typ) ---
#let navy = rgb("#1b365d")
#let slate = rgb("#4a607a")
#let accent = rgb("#2b6cb0")
#let warn = rgb("#b83b2b")
#let ok = rgb("#2f855a")
#let softbg = rgb("#f4f7fa")
#let bordergray = rgb("#cbd5e1")
#let textgray = rgb("#475569")
#let darktext = rgb("#1e293b")

#let sans-font = ("Helvetica Neue", "PingFang SC", "Hiragino Sans GB")
#let mono-font = ("DejaVu Sans Mono", "PingFang SC")

// --- Clean slide wrapper: preserves native university header/footer size ---
#let pslide(title, section: none, body) = {
  let hdr = text(size: 0.82em)[#title]
  let hdr-r = if section != none { text(size: 0.72em)[#section] } else { none }
  let cfg = if section != none {
    config-store(header: hdr, header-right: hdr-r)
  } else {
    config-store(header: hdr)
  }
  slide(config: cfg)[
    #set text(size: 14.5pt)
    #set par(leading: 0.62em)
    #set list(marker: text(fill: navy)[▪], indent: 0pt, body-indent: 6pt, spacing: 0.55em)
    #set enum(indent: 0pt, body-indent: 6pt, spacing: 0.55em)
    #body
  ]
}

// --- Minimalist typographic helpers (no heavy card boxes) ---
#let subhead(title, col: navy) = {
  block(below: 7pt, sticky: true)[
    #text(size: 1.02em, weight: "bold", fill: col)[#title]
    #v(-4pt)
    #line(length: 100%, stroke: 0.9pt + col.lighten(55%))
  ]
}

#let takeaway-bar(body, col: navy) = {
  block(
    width: 100%,
    fill: softbg,
    stroke: (left: 2.5pt + col),
    inset: (x: 10pt, y: 6.5pt),
  )[
    #set text(size: 0.90em)
    #body
  ]
}

#let kpi(num, label, col: navy) = {
  block(
    width: 100%,
    stroke: (top: 2pt + col),
    inset: (top: 6pt, bottom: 2pt),
  )[
    #text(size: 1.55em, weight: "bold", fill: col)[#num]
    #v(1pt)
    #text(size: 0.78em, fill: textgray)[#label]
  ]
}

#let tag(label, col: navy) = {
  box(
    fill: col.lighten(90%),
    radius: 2.5pt,
    inset: (x: 4.5pt, y: 1.5pt),
    baseline: 12%,
  )[#text(size: 0.78em, weight: "bold", fill: col)[#label]]
}

#let slide-table(columns: auto, align: left, font-size: 10.8pt, cell-inset: (x: 5pt, y: 4pt), ..args) = {
  let pos = args.pos()
  let col-count = if type(columns) == array { columns.len() } else { 1 }
  let hdr-cells = pos.slice(0, calc.min(col-count, pos.len()))
  let body-cells = if pos.len() > col-count { pos.slice(col-count) } else { () }

  set text(size: font-size)
  set par(leading: 0.45em)
  table(
    columns: columns,
    align: align,
    inset: cell-inset,
    stroke: (x, y) => (
      top: if y == 0 { 1.2pt + navy } else if y == 1 { 0.65pt + slate } else { none },
      bottom: 0.9pt + navy,
    ),
    fill: (x, y) => if y == 0 { rgb("#eef3f9") } else if calc.odd(y) { rgb("#fafbfd") } else { white },
    table.header(..hdr-cells),
    ..body-cells,
  )
}

// --- Vector diagrams (adapted from paper/figures.typ) ---
#let fig-arch-slide() = {
  cetz.canvas(length: 1.40cm, {
    import cetz.draw: *

    let node(pos, w, h, title, sub, fillcol: softbg, stroke-col: navy) = {
      rect(
        (pos.at(0) - w/2, pos.at(1) - h/2),
        (pos.at(0) + w/2, pos.at(1) + h/2),
        radius: 0.12,
        fill: fillcol,
        stroke: 1.0pt + stroke-col,
      )
      content(
        (pos.at(0), pos.at(1)),
        box(width: (w - 0.14) * 1.40cm, align(center + horizon)[
          #set par(leading: 0.34em, spacing: 0pt)
          #stack(
            dir: ttb,
            spacing: 3pt,
            text(size: 10.4pt, weight: "bold", fill: stroke-col)[#title],
            text(size: 8.4pt, fill: textgray)[#sub],
          )
        ]),
      )
    }

    // Upper band: Upstream / Data Plane
    rect((0.0, 2.75), (17.6, 4.32), radius: 0.12, fill: rgb("#f8fafc"), stroke: (dash: "dashed", paint: bordergray, thickness: 0.85pt))
    content((8.8, 4.04), text(size: 9.8pt, weight: "bold", fill: slate)[网络侧部署（ISP/IXP 上游 11 条 · P4 数据面 2 条 · Anycast 多站点 5 条）])

    node((4.3, 3.30), 6.4, 0.84, [ISP / IXP 上游过滤], [AnomalyFilter · dwsHH/HDDH · DAmpADF], fillcol: rgb("#eef5fb"), stroke-col: accent)
    node((13.3, 3.30), 6.4, 0.84, [P4 过滤与 Anycast 分流], [HELP4DNS · Anycast vs. DDoS], fillcol: rgb("#eef5fb"), stroke-col: accent)

    // Main resolution path nodes
    node((1.55, 1.35), 3.1, 1.42, [攻击者 / 客户端], [单机 14 篇 · 僵尸网络 10 篇 \ IP 伪造 14 篇 · 恶意权威 17 篇], fillcol: rgb("#fff5f5"), stroke-col: warn)
    node((5.85, 1.35), 3.1, 1.42, [透明转发器 / 开放解析器], [转发器受害 4 篇 \ 滥用开放解析器 15 篇], fillcol: softbg, stroke-col: slate)
    node((10.40, 1.35), 3.6, 1.42, [递归解析器], [受害 15 篇 · 部署 25 篇 (37 条) \ NXNS / KeyTrap / RUC / rProfiler], fillcol: rgb("#e6eff8"), stroke-col: navy)
    node((15.55, 1.35), 4.0, 1.42, [权威服务器 / 恶意权威], [受害 16 篇 · 部署 16 篇 (17 条) \ 委派 / 别名 / DNSSEC / 选路], fillcol: softbg, stroke-col: navy)

    // Forward arrows
    line((3.10, 1.56), (4.30, 1.56), mark: (end: ">", scale: 0.7), stroke: 1.05pt + warn)
    content((3.70, 1.82), text(size: 7.8pt, weight: "bold", fill: warn)[发送查询])
    line((7.40, 1.56), (8.60, 1.56), mark: (end: ">", scale: 0.7), stroke: 1.05pt + navy)
    content((8.00, 1.82), text(size: 7.8pt, weight: "bold", fill: navy)[递归转发])
    line((12.20, 1.56), (13.55, 1.56), mark: (end: ">", scale: 0.7), stroke: 1.05pt + navy)
    content((12.88, 1.82), text(size: 7.8pt, weight: "bold", fill: navy)[迭代/委派])

    // Return paths
    line((13.55, 1.08), (12.20, 1.08), mark: (end: ">", scale: 0.7), stroke: (paint: warn, dash: "densely-dotted", thickness: 0.95pt))
    content((12.88, 0.80), text(size: 7.4pt, fill: warn)[大包或畸形包])
    line((8.60, 1.08), (7.40, 1.08), mark: (end: ">", scale: 0.7), stroke: (paint: warn, dash: "densely-dotted", thickness: 0.95pt))
    line((4.30, 1.08), (3.10, 1.08), mark: (end: ">", scale: 0.7), stroke: (paint: warn, dash: "densely-dotted", thickness: 0.95pt))
    content((3.70, 0.80), text(size: 7.4pt, fill: warn)[反射 (12 篇)])

    // Vertical connections
    line((4.3, 2.88), (5.2, 2.06), mark: (end: ">", scale: 0.6), stroke: (paint: accent, dash: "dashed", thickness: 0.85pt))
    line((10.40, 2.75), (10.40, 2.06), mark: (end: ">", scale: 0.6), stroke: (paint: accent, dash: "dashed", thickness: 0.85pt))
    line((14.4, 2.88), (15.1, 2.06), mark: (end: ">", scale: 0.6), stroke: (paint: accent, dash: "dashed", thickness: 0.85pt))

    // Bottom 4-stage chain
    rect((0.0, -0.92), (17.6, 0.28), radius: 0.10, fill: rgb("#f1f5f9"), stroke: 0.75pt + bordergray)
    let stage(x, t1, t2, col: navy) = {
      content((x, -0.32), box(width: 5.3cm, align(center + horizon)[
        #stack(
          dir: ttb,
          spacing: 3pt,
          text(size: 9.5pt, weight: "bold", fill: col)[#t1],
          text(size: 8.2pt, fill: textgray)[#t2],
        )
      ]))
    }
    stage(2.15, [① 攻击条件], [极低开销 (11 篇) · 伪造源 IP · 恶意权威])
    stage(6.55, [② 利用了哪些 DNS 机制], [委派 · 缓存 · 重传 · ANY · DNSSEC])
    stage(11.10, [③ 受影响的资源或状态（篇）], [带宽/包速 26 · CPU 15 · 队列 11 · 错误 7])
    stage(15.45, [④ 对正常查询的影响], [73.9% 的记录未评估防御代价], col: warn)

    line((4.18, -0.32), (4.48, -0.32), mark: (end: ">", scale: 0.6), stroke: 0.95pt + slate)
    line((8.65, -0.32), (8.95, -0.32), mark: (end: ">", scale: 0.6), stroke: 0.95pt + slate)
    line((13.20, -0.32), (13.50, -0.32), mark: (end: ">", scale: 0.6), stroke: 0.95pt + slate)
  })
}

#let fig-matrix-slide() = {
  cetz.canvas(length: 0.94cm, {
    import cetz.draw: *

    let cols = ("单次查询", "固定秒窗", "滑动/惩罚", "缓存 TTL", "静态规则", "其他/未明")
    let rows = (
      ("单查或少量包 (16)", (9, 0, 0, 4, 2, 1)),
      ("低速脉冲 (5)", (2, 0, 0, 0, 1, 2)),
      ("中等输入 (14)", (4, 1, 2, 0, 2, 5)),
      ("高并发洪泛 (6)", (0, 1, 2, 1, 2, 0)),
      ("无特定攻击 (5)", (3, 0, 0, 0, 2, 0)),
    )

    let x0 = 3.0
    let cw = 1.62
    let rh = 0.78
    let y0 = 3.6

    for (j, cname) in cols.enumerate() {
      content((x0 + j * cw + cw/2, y0 + 0.36), text(size: 8.6pt, weight: "bold", fill: navy)[#cname])
    }

    for (i, r) in rows.enumerate() {
      let y = y0 - i * rh
      let (rname, vals) = r
      content((x0 - 0.16, y - rh/2), anchor: "east", text(size: 9.0pt, weight: "bold", fill: textgray)[#rname])
      for (j, v) in vals.enumerate() {
        let cx = x0 + j * cw
        let bg = if v == 0 { rgb("#f8fafc") } else if v >= 8 { navy } else if v >= 3 { rgb("#4f81bd") } else { rgb("#dbeafe") }
        let fg = if v >= 3 { white } else if v == 0 { rgb("#cbd5e1") } else { navy }
        rect((cx + 0.05, y - rh + 0.05), (cx + cw - 0.05, y - 0.05), radius: 0.07, fill: bg, stroke: 0.45pt + bordergray)
        content((cx + cw/2, y - rh/2), text(size: 10.4pt, weight: if v > 0 { "bold" } else { "regular" }, fill: fg)[#v])
      }
    }
  })
}

#let fig-blindspot-slide() = {
  cetz.canvas(length: 1.00cm, {
    import cetz.draw: *

    content((6.0, 6.05), text(size: 10.6pt, weight: "bold", fill: navy)[(a) 各类研究对正常业务代价的评估（46 条记录）])

    let cats = (
      ("核心方案实测 (7)", 1, 4, 0, 2),
      ("附带缓解实测 (12)", 2, 2, 0, 8),
      ("现有机制评估 (13)", 0, 2, 1, 10),
      ("仅提出建议 (14)", 0, 0, 0, 14),
    )
    let scale-x = 0.54
    let x0 = 3.85
    let c-ok = ok
    let c-mild = rgb("#3182ce")
    let c-high = warn
    let c-none = rgb("#cbd5e1")

    for (idx, item) in cats.enumerate() {
      let y = 5.32 - idx * 0.66
      let (label, n1, n2, n3, n4) = item
      content((x0 - 0.18, y), anchor: "east", text(size: 9.0pt, fill: textgray)[#label])
      let cx = x0
      if n1 > 0 {
        rect((cx, y - 0.20), (cx + n1 * scale-x, y + 0.20), fill: c-ok, stroke: none)
        content((cx + n1 * scale-x / 2, y), text(size: 8.6pt, fill: white, weight: "bold")[#n1])
        cx += n1 * scale-x
      }
      if n2 > 0 {
        rect((cx, y - 0.20), (cx + n2 * scale-x, y + 0.20), fill: c-mild, stroke: none)
        content((cx + n2 * scale-x / 2, y), text(size: 8.6pt, fill: white, weight: "bold")[#n2])
        cx += n2 * scale-x
      }
      if n3 > 0 {
        rect((cx, y - 0.20), (cx + n3 * scale-x, y + 0.20), fill: c-high, stroke: none)
        content((cx + n3 * scale-x / 2, y), text(size: 8.6pt, fill: white, weight: "bold")[#n3])
        cx += n3 * scale-x
      }
      if n4 > 0 {
        rect((cx, y - 0.20), (cx + n4 * scale-x, y + 0.20), fill: c-none, stroke: 0.45pt + slate)
        content((cx + n4 * scale-x / 2, y), text(size: 8.6pt, fill: navy, weight: "bold")[#n4])
      }
    }

    let ly = 2.68
    rect((0.3, ly - 0.12), (0.64, ly + 0.12), fill: c-ok, stroke: none)
    content((0.74, ly), anchor: "west", text(size: 8.2pt, fill: textgray)[几乎无影响 (3)])
    rect((3.10, ly - 0.12), (3.44, ly + 0.12), fill: c-mild, stroke: none)
    content((3.54, ly), anchor: "west", text(size: 8.2pt, fill: textgray)[轻度可控 (8)])
    rect((5.70, ly - 0.12), (6.04, ly + 0.12), fill: c-high, stroke: none)
    content((6.14, ly), anchor: "west", text(size: 8.2pt, fill: textgray)[显著代价 (1)])
    rect((8.15, ly - 0.12), (8.49, ly + 0.12), fill: c-none, stroke: 0.45pt + slate)
    content((8.59, ly), anchor: "west", text(size: 8.2pt, weight: "bold", fill: warn)[未评估 (34/46, 73.9%)])

    line((0.2, 2.28), (12.2, 2.28), stroke: (paint: bordergray, dash: "dashed", thickness: 0.75pt))

    content((6.0, 1.84), text(size: 10.4pt, weight: "bold", fill: navy)[(b) 代码与实验数据公开情况（32 篇论文）])
    let ox = 0.8
    let oscale = 0.34
    rect((ox, 0.92), (ox + 18 * oscale, 1.44), fill: rgb("#64748b"), stroke: none)
    content((ox + 9 * oscale, 1.18), text(size: 9.0pt, fill: white, weight: "bold")[未公开 18 篇 (56.3%)])
    rect((ox + 18 * oscale, 0.92), (ox + 29 * oscale, 1.44), fill: accent, stroke: none)
    content((ox + 23.5 * oscale, 1.18), text(size: 9.0pt, fill: white, weight: "bold")[部分公开 11 篇 (34.4%)])
    rect((ox + 29 * oscale, 0.92), (ox + 32 * oscale, 1.44), fill: c-ok, stroke: none)
    content((ox + 30.5 * oscale, 0.58), text(size: 8.3pt, fill: c-ok, weight: "bold")[完整公开 3 篇 (9.4%)])
  })
}

#let fig-evol-slide() = {
  cetz.canvas(length: 1.38cm, {
    import cetz.draw: *

    let boxnode(x, y, w, h, title, desc, col: navy, bg: softbg) = {
      rect((x - w/2, y - h/2), (x + w/2, y + h/2), radius: 0.10, fill: bg, stroke: 0.9pt + col)
      content((x, y), box(width: (w - 0.12) * 1.38cm, align(center + horizon)[
        #set par(leading: 0.30em, spacing: 0pt)
        #stack(
          dir: ttb,
          spacing: 2.5pt,
          text(size: 8.5pt, weight: "bold", fill: col)[#title],
          text(size: 7.4pt, fill: textgray)[#desc],
        )
      ]))
    }

    content((0.05, 3.38), anchor: "west", text(size: 9.2pt, weight: "bold", fill: navy)[A · 递归查询如何增加解析器的工作量])
    boxnode(1.45, 2.68, 2.8, 0.86, [DNS Unchained ('18)], [长 CNAME 链 (PAF 均值 8.51×)], col: slate)
    boxnode(5.05, 2.68, 3.3, 0.86, [NXNSAttack ('20)], [虚假 NS，PAF 最高 1,621× \ MaxFetch 与 No_Fetch], col: navy, bg: rgb("#e6eff8"))
    boxnode(9.20, 2.68, 3.3, 0.86, [NRDelegation ('23)], [委派重启清除 No_Fetch \ CPU 放大 5,600×], col: warn, bg: rgb("#fff5f5"))
    boxnode(13.10, 2.68, 3.1, 0.86, [CacheFlush ('24)], [写入 1,500 条委派记录 \ 挤占正缓存], col: warn, bg: rgb("#fff5f5"))
    boxnode(16.40, 2.68, 2.4, 0.86, [CAMP / DaLens], [多种机制叠加 \ CAMP 最高 4,733× MAF], col: warn, bg: rgb("#fff5f5"))

    line((2.85, 2.68), (3.40, 2.68), mark: (end: ">", scale: 0.6), stroke: 0.95pt + slate)
    line((6.70, 2.68), (7.55, 2.68), mark: (end: ">", scale: 0.6), stroke: 1.0pt + warn)
    content((7.12, 2.94), text(size: 7.4pt, fill: warn, weight: "bold")[重启])
    line((10.85, 2.68), (11.55, 2.68), mark: (end: ">", scale: 0.6), stroke: 0.95pt + warn)
    line((14.65, 2.68), (15.20, 2.68), mark: (end: ">", scale: 0.6), stroke: 0.95pt + warn)

    content((0.05, 1.88), anchor: "west", text(size: 9.2pt, weight: "bold", fill: navy)[B · DNSSEC 验证开销与缓存复用])
    boxnode(2.05, 1.18, 4.0, 0.86, [DNSSEC Amp. ('14)], [签名增大响应报文 \ 放大反射流量], col: slate)
    boxnode(6.90, 1.18, 4.1, 0.86, [KeyTrap / NSEC3-Encloser ('24)], [密钥碰撞与哈希迭代 \ KeyTrap 最长约 16 h，CPU 约 200 万倍], col: warn, bg: rgb("#fff5f5"))
    boxnode(11.95, 1.18, 4.0, 0.86, [RUC ('25)], [复用 CD=1 的未验证记录 \ SERVFAIL 持续超过 24 h], col: warn, bg: rgb("#fff5f5"))
    boxnode(15.95, 1.18, 3.1, 0.86, [rProfiler / Formal DNS], [估算最坏工作量 \ 评估子查询上限], col: accent, bg: rgb("#eef5fb"))

    line((4.05, 1.18), (4.85, 1.18), mark: (end: ">", scale: 0.6), stroke: 0.95pt + warn)
    line((8.95, 1.18), (9.95, 1.18), mark: (end: ">", scale: 0.6), stroke: 0.95pt + warn)
    line((13.95, 1.18), (14.40, 1.18), mark: (end: ">", scale: 0.6), stroke: 0.95pt + accent)

    content((0.05, 0.38), anchor: "west", text(size: 9.2pt, weight: "bold", fill: navy)[C · 重试、查询聚合与选路如何影响流量])
    boxnode(2.15, -0.32, 4.2, 0.86, [When Dike Breaks ('18)], [权威平均负载 8.2×，单探针峰值 53.5× \ 平时约 30% 的客户端未受益于缓存], col: slate)
    boxnode(7.15, -0.32, 4.2, 0.86, [TsuNAME & TsuKing ('21–23)], [循环委派与忽略 RD=0 \ TsuKing 链式放大 3,702×], col: warn, bg: rgb("#fff5f5"))
    boxnode(12.05, -0.32, 4.0, 0.86, [Disablance & TuDoor ('23–24)], [静默抬高 SRTT，畸形包中断解析 \ Disablance 单包平均转移 5,730 次查询], col: warn, bg: rgb("#fff5f5"))
    boxnode(16.00, -0.32, 3.0, 0.86, [DNSBomb ('24)], [查询聚合后集中应答 \ 脉冲带宽放大 > 20,000×], col: warn, bg: rgb("#fff5f5"))

    line((4.25, -0.32), (5.05, -0.32), mark: (end: ">", scale: 0.6), stroke: 0.95pt + warn)
    line((9.25, -0.32), (10.05, -0.32), mark: (end: ">", scale: 0.6), stroke: 0.95pt + warn)
    line((14.05, -0.32), (14.50, -0.32), mark: (end: ">", scale: 0.6), stroke: 0.95pt + warn)
  })
}

// --- Theme Setup (native university header + footer proportions) ---
#show: university-theme.with(
  aspect-ratio: "16-9",
  progress-bar: true,
  config-info(
    title: [DNS 拒绝服务攻击防御方案综述 \ 与效果-代价对比],
    short-title: [DNS DoS 防御方案综述与效果-代价对比],
    subtitle: [《网络空间安全基础与前沿》课程结题汇报],
    author: [王思图 · 谢语桐 · 王溢],
    authors: ([王思图], [谢语桐], [王溢]),
    institution: [网络空间安全基础与前沿 · 课程结题项目（SoK）],
    date: [2026 年 12 月],
  ),
  config-colors(
    primary: navy,
    secondary: accent,
    tertiary: slate,
    neutral-lightest: white,
    neutral-darkest: darktext,
  ),
  config-page(
    margin: (top: 2.05cm, bottom: 1.15cm, x: 1.35cm),
  ),
  config-common(
    new-section-slide-fn: none,
  ),
  config-methods(
    init: (self: none, body) => {
      set text(font: sans-font, size: 22pt, fill: darktext, lang: "zh", region: "cn")
      set par(leading: 0.58em)
      show raw: set text(font: mono-font, size: 0.88em, fill: navy)
      body
    },
  ),
)

// ============================================================
// Slide 1: Title Slide
// ============================================================
#title-slide()

// ============================================================
// Slide 2: Background & Threat Evolution
// ============================================================
#pslide([DNS DoS 攻击如何消耗带宽和算力（2014–2026）], section: [选题背景与问题])[
  #grid(
    columns: (1.22fr, 1pt, 0.88fr),
    column-gutter: 16pt,
    [
      #subhead("2014–2018 · 借开放解析器放大流量", col: slate)
      - 伪造受害者的源 IP，让开放解析器把 `ANY` 或 DNSSEC 的大响应发给受害者
      - 常用防御有响应限速（RRL）、限制 `ANY`（RFC 8482）和上游流量清洗

      #v(14pt)
      #subhead("2018–2026 · 利用解析过程放大开销", col: warn)
      - 委派与别名链可放大包数（`NXNSAttack` 最高 1,621×）、CPU 开销（`NRDelegation` 5,600×）和消息数（`CAMP` 最高 4,733×）
      - `KeyTrap` 使 CPU 开销放大约 200 万倍，单核最长阻塞约 16 h。`RUC` 可使 `SERVFAIL` 持续超过 24 h
      - `DNSBomb` 的脉冲带宽放大超过 20,000 倍。`Disablance` 用一个包让 BIND 9 平均把 5,730 次查询转向目标权威
    ],
    line(start: (0pt, 0pt), end: (0pt, 10.2cm), stroke: 0.6pt + bordergray),
    [
      #subhead("为什么限速还不够？", col: navy)
      1. 委派、重传和验签都是正常操作。只看报文格式，很难识别滥用
      2. 单个响应就可能占满一个 CPU 核，此时流量还没达到告警阈值
      3. BIND、Unbound 和 Knot 处理超限请求的方式不同，同一限制可能产生相反效果

      #v(18pt)
      #grid(
        columns: (1fr, 1fr),
        column-gutter: 14pt,
        kpi("32 篇", "2014–2026 年代表文献", col: navy),
        kpi("46 条", "独立攻防对照记录", col: accent),
      )
    ],
  )
]

// ============================================================
// Slide 3: Limitations & RQ1-RQ3
// ============================================================
#pslide([怎样判断 DNS 防御是否有效？], section: [选题背景与问题])[
  #subhead("读论文时遇到的三个问题", col: warn)
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 18pt,
    [
      *① 补丁只限制一个环节* \
      #text(size: 0.90em, fill: textgray)[限制了出站查询次数，解析器仍可能反复扫描缓存。]
    ],
    [
      *② 实验结果难以直接比较* \
      #text(size: 0.90em, fill: textgray)[有的论文数包，有的统计字节、消息或 CPU 指令，测试环境也不同。]
    ],
    [
      *③ 正常查询会受影响吗？* \
      #text(size: 0.90em, fill: textgray)[很多论文测了攻击流量降幅，却没测平时的 P99 时延和兼容性。]
    ],
  )

  #v(18pt)
  #subhead("这次系统综述（SoK）要回答什么？", col: navy)
  #v(4pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 18pt,
    [
      #text(size: 1.25em, weight: "bold", fill: navy)[RQ1] #h(4pt) *防御覆盖了哪些环节？*
      #v(4pt)
      #text(size: 0.92em)[防御部署在哪里？限制什么、统计多久、超限后怎么处理？哪些攻击还防不住？]
    ],
    [
      #text(size: 1.25em, weight: "bold", fill: accent)[RQ2] #h(4pt) *效果有多大？*
      #v(4pt)
      #text(size: 0.92em)[在相近的实验条件下，限额补丁和网络过滤能减轻多少负载？冗余部署能让多少用户继续解析域名？]
    ],
    [
      #text(size: 1.25em, weight: "bold", fill: warn)[RQ3] #h(4pt) *代价和局限是什么？*
      #v(4pt)
      #text(size: 0.92em)[论文有没有测正常查询的时延、误杀率和系统开销？局部补丁为什么会被绕过？]
    ],
  )
]

// ============================================================
// Slide 4: Challenges & SoK Methodology
// ============================================================
#pslide([32 篇论文如何整理成 46 条记录], section: [难点与研究方法])[
  #grid(
    columns: (0.95fr, 1pt, 1.15fr),
    column-gutter: 16pt,
    [
      #subhead("哪些结果不能直接比？", col: warn)
      - `DNSBomb` 消耗第三方带宽，`CAMP` 增加递归查询。`AnomalyFilter` 防的是直接发往权威服务器的洪泛
      - 包、字节和消息的放大倍数（PAF、BAF、MAF）含义不同，也不能用来推算 CPU 开销或误杀率
      - 部分运营商流量、IXP 遥测数据和漏洞验证脚本无法公开，实验难以复现
      - `DNSBomb` 实验将每个地址的待决请求上限设为 100 条。脉冲带宽放大倍数（BAF）在 Unbound 上下降 *79.3%*，在 BIND 9 上反而升至 *200%*
    ],
    line(start: (0pt, 0pt), end: (0pt, 10.2cm), stroke: 0.6pt + bordergray),
    [
      #subhead("我们怎么整理和比较", col: navy)
      1. *每条记录只对应一类攻击和一项防御* \
         用 *30 个字段* 记录文献信息、攻击、防御、效果、业务代价和实验条件。32 篇中有 8 篇分成多条，共 *46 条*
      2. *按实验条件分成 4 组* \
         威胁模型、软件环境和指标一致时才比数值，其他情况只比较机制。分开标记“不适用”“没测”和“测了但没写明”
      3. *逐项核对防御设置* \
         记录部署位置（`C2`）、限制对象（`C4`）、统计周期（`C5`）和超限处置（`C6`）。另用 `E1–E4` 记录正常业务代价
    ],
  )
]

// ============================================================
// Slide 5: Attack Chain & Deployment Architecture
// ============================================================
#pslide([DNS 查询路径与防御部署位置], section: [难点与研究方法])[
  #v(2pt)
  #align(center)[#fig-arch-slide()]
  #v(10pt)
  #takeaway-bar[
    *递归解析器* 是最常见的防御部署位置，涉及 25 篇论文（*37 条记录*）。16 篇论文涉及权威服务器，11 篇涉及上游 ISP/IXP。同一篇论文可涉及多个位置。
  ]
]

// ============================================================
// Slide 6: 4-Tier Threats & B5 x C5 Matrix
// ============================================================
#pslide([攻击只需发一个包，按秒限速能拦住吗？], section: [难点与研究方法])[
  #grid(
    columns: (0.94fr, 1.16fr),
    column-gutter: 16pt,
    [
      #subhead("按攻击者的开销分类", col: navy)
      #v(2pt)
      #tag("① 单次查询或少量报文", col: warn) *16 条 / 11 篇* \
      #text(size: 0.88em, fill: textgray)[单机借助恶意权威或配置缺陷触发高开销，如 `NXNS`、`NRDelegation`、`CAMP` 和 `KeyTrap`]
      #v(8pt)
      #tag("② 低速脉冲", col: accent) *5 条 / 2 篇* \
      #text(size: 0.88em, fill: textgray)[`DNSBomb` 的脉冲带宽放大超过 20,000×。`Recurrent Pulsing` 的峰值达攻击者平均发送速率的 14 倍]
      #v(8pt)
      #tag("③ 中等输入放大与缓存冲刷", col: navy) *14 条 / 11 篇* \
      #text(size: 0.88em, fill: textgray)[包括反射放大（`Amp. Hell`、`ANYway`、`Forward to Hell`）、`CacheFlush` 和 `NSEC3-Encloser`]
      #v(8pt)
      #tag("④ 高并发洪泛", col: slate) *6 条 / 6 篇* \
      #text(size: 0.88em, fill: textgray)[Mirai 洪泛峰值达 3,343 Mpps。根服务器遭洪泛时，部分观测点丢包率达 95%]
    ],
    [
      #subhead("攻击开销（B5）与防御统计周期（C5） · 46 条", col: navy)
      #v(2pt)
      #align(center)[#fig-matrix-slide()]
      #v(10pt)
      #takeaway-bar[
        第一行的 16 条记录中，*9 条* 按单次查询计数，*4 条* 按缓存 TTL 处理，*没有一条* 采用固定秒窗、滑动窗或惩罚期。
      ]
    ],
  )
]

// ============================================================
// Slide 7: Blind Spots & 4 Defense Categories
// ============================================================
#pslide([46 条记录中，34 条未评估防御对正常查询的影响], section: [定量评估与发现])[
  #grid(
    columns: (1.20fr, 0.90fr),
    column-gutter: 16pt,
    [
      #align(center)[#fig-blindspot-slide()]
      #v(6pt)
      #grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 12pt,
        kpi("73.9%", "未测业务代价 (34/46)", col: warn),
        kpi("62.5%", "有实验但未测代价 (20/32)", col: accent),
        kpi("56.3%", "代码和数据未公开 (18/32)", col: slate),
      )
    ],
    [
      #subhead("论文中的四类防御", col: navy)
      - *限制一次查询的工作量* \
        #text(size: 0.88em, fill: textgray)[`MaxFetch(1)` 先查 1 个缺少 IP 的 NS，其余按需查。`ConsiderOnlyK` 只查前 20 个 NS。`CacheFlush` 限制 CNAME 链长为 8 跳]
      - *限制验签和哈希次数，隔离缓存* \
        #text(size: 0.88em, fill: textgray)[`KeyTrap` 补丁限制同标签密钥（≤4 个）、失败验签（≤16 次）和 `ANY` 验签（≤8 次）。NSEC3 迭代上限从 150 降到 50 次。`RUC` 建议隔离未验证记录]
      - *时间窗限速与数据面过滤* \
        #text(size: 0.88em, fill: textgray)[`AnomalyFilter` 用小时级白名单。`DAmpADF` 和 `HELP4DNS` 匹配请求与响应，后者用 20 μs 窗口和 P4 令牌桶]
      - *减小响应，增加备用节点* \
        #text(size: 0.88em, fill: textgray)[限制 `ANY`（RFC 8482），用多级缓存和 `Serve-Stale` 应对短时故障，跨自治系统部署 Anycast]
    ],
  )
]

// ============================================================
// Slide 8: Same-Condition Quantitative Comparison (1)
// ============================================================
#pslide([防御效果与代价（一）递归器补丁和网络过滤], section: [定量评估与发现])[
  #text(size: 0.92em, weight: "bold", fill: navy)[A 组 · 递归解析器受控实验（BIND 9 / Unbound / Knot / PowerDNS）]
  #v(3pt)
  #slide-table(
    columns: (1.08fr, 1.02fr, 1.48fr, 1.42fr),
    font-size: 10.6pt,
    [*方案*], [*测试环境*], [*攻击期间的表现*], [*业务影响与局限*],
    [`NXNS` MaxFetch($k=1$)], [BIND 9.12.3 + Resperf], [SLD 变体 PAF $75times -> 3times$（$-96.0%$）\ 吞吐量 $932 -> 3390$ QPS], [正常流量总包数降约 $13%$，P99 略降],
    [`NRDel.` ConsiderOnlyK ($k=20$)], [BIND 9.16.6 + Valgrind], [指令数 $3415"M" -> 9.5"M"$（$-99.7%$）], [吞吐恢复到基线的 $83%"–"93%$，未测常态开销],
    [`CacheFlush` CNAME$<= 8$], [BIND 9.18 / Unbound 1.19], [正常查询吞吐量平均提升 $333.7%$], [Top 1M 误杀率 $0%$，仍需解析大包],
    [`KeyTrap` Akamai 补丁], [Unbound 1.19 / CacheServe], [攻击速率 $>10$~req/s 时，正常查询丢包率 $100% -> 0%$], [Unbound 满载时单次开销仍约为正常查询的 $8$ 倍，补丁与 RFC 4035 冲突],
    [`NSEC3` 150 次上限], [BIND / Unbound / Knot], [单核满载所需速率 $4.5 -> 80"–"140$ QPS], [150 QPS 下 Unbound 正常查询丢包率 $34.66%$],
  )

  #v(10pt)
  #text(size: 0.92em, weight: "bold", fill: accent)[C 组 · 网络过滤原型]
  #v(3pt)
  #slide-table(
    columns: (1.08fr, 1.02fr, 1.48fr, 1.42fr),
    font-size: 10.6pt,
    [*方案*], [*数据/平台*], [*过滤效果*], [*误杀率与部署限制*],
    [`AnomalyFilter` ('23)], [欧洲 ccTLD NetFlow], [Mirai 峰值 $3343$ Mpps \ 过滤后单站点 $<= 100$~kpps（$-99.99%$）], [误杀率 $1.2%"–"5.7%$（72 h 末最差 $23%$）],
    [`DAmpADF` ('24)], [MAWI / Zipf 内存回放], [MAWI 过滤率 $>95%$，内存 $10"–"15$ KiB], [$12.66"–"16.01$ Mpps，需双向路径对称],
    [`HELP4DNS` ('25)], [P4 `bmv2`（$<= 20$K QPS）], [20K QPS 降至 $102"–"5000$ QPS，测试中拦截了全部攻击分片], [双 UBF 占 6.25 MB，Tbps 级精度为估算值],
  )
]

// ============================================================
// Slide 9: Same-Condition Quantitative Comparison (2)
// ============================================================
#pslide([防御效果与代价（二）公网扫描与故障观测], section: [定量评估与发现])[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 16pt,
    [
      #subhead("B 组 · 开放解析器与域名扫描", col: navy)
      #slide-table(
        columns: (0.90fr, 1.50fr),
        font-size: 11.2pt,
        cell-inset: (x: 5pt, y: 6pt),
        [*文献*], [*扫描结果与离线估算*],
        [`Matter of Degree`], [按放大能力排序，移除前 *25%* 的开放解析器，预计累计放大潜力下降 *82%*],
        [`ANYway`], [禁用 `ANY` 后，已知攻击域平均应答字节数降 *57%*，全网原 `ANY` 前 100 名降 *69%*。按次优记录类型重排全网后，新前 100 名仅降 *6%*],
        [`DaLens`], [2025 年扫描中，90% 的实测解析器组合 MAF $<100times$，最高接近 $1000times$。近 *50%* 仍获取 $>10$ 条 NS],
        [`Forward to Hell`], [透明转发器保留伪造的源 IP。仅经其可达的屏蔽解析器中，约 *33%* 缺少有效限速；Anycast 限速仅本地生效],
      )
    ],
    [
      #subhead("D 组 · 权威服务器故障与网络冗余", col: accent)
      #slide-table(
        columns: (0.90fr, 1.50fr),
        font-size: 11.2pt,
        cell-inset: (x: 5pt, y: 6pt),
        [*文献*], [*可用率、时延与负载*],
        [`When Dike Breaks`], [权威宕机后，缓存有效期内有 *35%–70%* 的客户端能解析，过期后仅 *0.2%–3%*。90% 丢包时，重试使权威平均负载增至 *8.2×*，单探针峰值达 *53.5×*],
        [`Anycast vs. DDoS`], [站点数与最差可用率正相关（$R^2=0.87$）\ 攻击过载时（含邻近站点切换流量），K-AMS 中位 RTT \ *30~ms → 1–2~s*],
        [`DNS Infra Impact`], [1% 的事件导致解析失败（失败域名中 *99%* 为单播、*81%* 为单 AS；此类攻击中 *49%* 针对 53 端口）],
        [`DNS Robustness`], [2018 年 4 月，*80.6%* 的二级域最多配 2 台权威服务器。约 *28%* 的二级域冗余不足，只按 `/24` 估算会低估约 *17 个百分点*],
      )
    ],
  )
]

// ============================================================
// Slide 10: Key Findings (1) - Paradox & Patch Failures
// ============================================================
#pslide([限制了查询次数，解析器为什么还会过载？], section: [定量评估与发现])[
  #takeaway-bar[
    *发现 1 · 容错也有成本*　丢包后重试、依次尝试多把匹配密钥，都有助于解析成功，也可能让一次查询耗尽算力。
  ]

  #v(6pt)
  #align(center)[#fig-evol-slide()]
  #v(8pt)

  #text(size: 0.94em, weight: "bold", fill: warn)[发现 2 · 局部补丁为什么会失效]
  #v(4pt)
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 14pt,
    [#text(size: 0.88em)[*① 重启时限制失效*　BIND 9 重启委派时清除 `No_Fetch`，同一查询会反复扫描 NS 列表。]],
    [#text(size: 0.88em)[*② 开销转到其他环节*　`CacheFlush` 挤占正缓存。`KeyTrap` 早期补丁只限失败验签次数，`HashTrap` 仍能绕过。]],
    [#text(size: 0.88em)[*③ 改用其他记录*　禁用 `ANY` 后按次优记录重排全网，新前 100 名的平均应答字节数仅降 6%。]],
  )
]

// ============================================================
// Slide 11: Key Findings (2) & Recommendations
// ============================================================
#pslide([部署防御时的风险与建议], section: [定量评估与发现])[
  #grid(
    columns: (1.02fr, 1pt, 0.98fr),
    column-gutter: 16pt,
    [
      #subhead("从实验到部署", col: navy)
      - *发现 3 · 超限后的处理会影响后续查询* \
        #text(size: 0.88em, fill: textgray)[静默丢包可能触发重试，错误缓存太久又会延长中断。微秒级过滤易受分片乱序影响，小时级白名单易漏掉短脉冲。`AnomalyFilter` 冻结名单后，误杀率最高达 23%。]
      - *发现 4 · 受害方未必能升级设备* \
        #text(size: 0.88em, fill: textgray)[*37/46 条* 涉及解析器改动。`TsuKing` 发现，在指纹可识别的易受攻击节点中，79.9% 运行 MikroTik RouterOS。IXP 发现的反射事件中，约 *96%* 未被蜜罐观测到。]
      - *发现 5 · 很难在其他软件上复核效果* \
        #text(size: 0.88em, fill: textgray)[*73.9%* 的记录没评估正常业务代价，*56.3%* 的论文未公开代码与数据。同一限制在不同软件上可能效果相反。]
    ],
    line(start: (0pt, 0pt), end: (0pt, 10.2cm), stroke: 0.6pt + bordergray),
    [
      #subhead("我们的建议", col: ok)
      1. *一次查询共用一份预算* \
         #text(size: 0.88em, fill: textgray)[委派重启或别名重写时保留累计开销。单独缓存 `CD=1` 的未验证记录（TTL $<= 300$ s，参考 RFC 9520）。建议修订 RFC 4035，明确验签上限，NSEC3 按 RFC 9276 采用零迭代、空盐值。]
      2. *优先处理高放大开放解析器* \
         #text(size: 0.88em, fill: textgray)[从放大能力最高的 25% 入手。结合小时级白名单和微秒级请求响应匹配。跨 AS 部署 Anycast，核查末跳路由，避免 DNS 和 Web 共用单播 IP。]
      3. *用同一批流量测试多款解析器* \
         #text(size: 0.88em, fill: textgray)[在容器中回放正常流量，记录吞吐量、P99 时延、兼容失败率、误杀率和防御开销。连同攻击期间的结果一起报告，公开测试脚本。]
    ],
  )
]

// ============================================================
// Slide 12: Team Contribution & Workload
// ============================================================
#pslide([小组分工与数据核对], section: [团队分工与总结])[
  #takeaway-bar[
    我们用 2 篇论文统一了 30 个字段的填法，再分头阅读。合并 46 条记录后，又做了两轮事实核查。
  ]

  #v(10pt)
  #slide-table(
    columns: (0.68fr, 0.72fr, 1.32fr, 1.88fr),
    align: (center, center, left, left),
    font-size: 11.4pt,
    cell-inset: (x: 6pt, y: 6.5pt),
    [*成员*], [*文献 / 记录*], [*精读专题*], [*负责的工作*],
    [*王思图*], [10 篇 / *19 条*], [计算、缓存与持续失败 (6) \ 过滤与资源保护方案 (4)], [设计 CSV 表，统计数据，绘制 4 幅图。撰写复杂度攻击、过滤方案、五项发现和内核建议，负责统稿。],
    [*谢语桐*], [11 篇 / *16 条*], [流量放大与时间集中 (9) \ 形式化与工作量建模 (2)], [梳理反射、脉冲攻击和形式化模型，核查 B 组扫描数据，订正文献记录并核对图表和文字（`245bec6`）。],
    [*王溢*], [11 篇 / *11 条*], [递归工作量与组合传播 (6) \ 实际部署与业务韧性 (5)], [梳理递归工作量和基础设施韧性研究，对照 A、D 组结果，核查文献数据，修订 CSV 并校对全文（`06fcff4`）。],
  )

  #v(14pt)
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    column-gutter: 16pt,
    kpi("32 篇", "精读文献", col: navy),
    kpi("46 条", "标准化对照记录", col: accent),
    kpi("4 图 · 3 表", "矢量图与对照表", col: ok),
    kpi("3 轮", "交叉核验与修订", col: slate),
  )
]

// ============================================================
// Slide 13: Summary & Q&A
// ============================================================
#pslide([结论与答疑], section: [团队分工与总结])[
  #v(14pt)
  #grid(
    columns: (1.25fr, 0.85fr),
    column-gutter: 24pt,
    [
      #subhead("怎样判断一项防御能否部署？", col: navy)
      #v(4pt)
      1. 我们把 32 篇文献整理成 46 条记录，每条含 30 个字段。比较防御效果前，先核对威胁模型、软件环境和指标。
      #v(8pt)
      2. *73.9% 的记录* 没评估正常业务代价，*56.3% 的论文* 未公开代码与数据。仅凭攻击流量降幅，很难判断用户会不会受影响。
      #v(8pt)
      3. 一次查询的开销要累计到解析结束，重试时不能清零。网络侧可结合长短时间窗过滤。公开评测应同时报告 *攻击期间和平时* 的表现。
    ],
    [
      #block(
        width: 100%,
        height: 74%,
        fill: navy,
        radius: 6pt,
        inset: 18pt,
      )[
        #align(center + horizon)[
          #text(size: 1.85em, weight: "bold", fill: white)[谢谢大家]
          #v(8pt)
          #text(size: 1.05em, fill: rgb("#cbd5e1"))[欢迎老师和同学提问]
          #v(14pt)
          #line(length: 55%, stroke: 0.8pt + rgb("#64748b"))
          #v(10pt)
          #text(size: 1.05em, fill: white, weight: "bold")[Q & A]
          #v(6pt)
          #text(size: 0.85em, fill: rgb("#cbd5e1"))[王思图 · 谢语桐 · 王溢]
        ]
      ]
    ],
  )
]
