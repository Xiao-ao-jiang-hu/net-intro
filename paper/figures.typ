#import "@preview/cetz:0.3.4"
#import "helpers.typ": navy, slate, accent, warn, softbg, bordergray, textgray

// Figure 1: End-to-end DNS DoS attack path & defense deployment locations (32 papers / 46 records)
#let fig-architecture() = {
  scale(x: 89%, y: 89%, reflow: true, cetz.canvas(length: 1cm, {
    import cetz.draw: *

    let node(pos, w, h, title, sub, fillcol: softbg, stroke-col: navy) = {
      rect(
        (pos.at(0) - w/2, pos.at(1) - h/2),
        (pos.at(0) + w/2, pos.at(1) + h/2),
        radius: 0.12,
        fill: fillcol,
        stroke: 0.8pt + stroke-col,
      )
      content(
        (pos.at(0), pos.at(1)),
        box(width: (w - 0.18) * 1cm, align(center)[
          #set par(leading: 0.35em, spacing: 0.25em, first-line-indent: 0pt)
          #text(size: 7.2pt, weight: "bold", fill: stroke-col, font: ("Linux Libertine O", "Noto Sans CJK SC"))[#title]
          #linebreak()
          #v(1.5pt)
          #text(size: 5.8pt, fill: textgray, font: ("Linux Libertine O", "Noto Sans CJK SC"))[#sub]
        ]),
      )
    }

    // Background band for Upstream / Data Plane
    rect((0.0, 2.70), (17.6, 4.15), radius: 0.12, fill: rgb("#f8fafc"), stroke: (dash: "dashed", paint: bordergray, thickness: 0.7pt))
    content((8.8, 3.88), text(size: 6.7pt, weight: "bold", fill: slate, font: ("Linux Libertine O", "Noto Sans CJK SC"))[网络侧与可编程数据面防线（ISP/IXP 上游 11 条 · P4 数据面 2 条 · Anycast 多站点 5 条）])

    node((4.3, 3.20), 6.2, 0.78, [ISP / IXP 上游过滤], [AnomalyFilter · dwsHH/HDDH · DAmpADF], fillcol: rgb("#eef5fb"), stroke-col: accent)
    node((13.3, 3.20), 6.2, 0.78, [P4 数据面与 Anycast 架构], [HELP4DNS · Root Anycast · 韧性冗余], fillcol: rgb("#eef5fb"), stroke-col: accent)

    // Main resolution path nodes
    node((1.55, 1.35), 3.1, 1.35, [攻击者 / 客户端], [单机 14 篇 · 僵尸网络 10 篇 \ IP 伪造 14 篇 · 恶意权威 17 篇], fillcol: rgb("#fff5f5"), stroke-col: warn)
    node((5.75, 1.35), 3.3, 1.35, [透明转发器 / 开放解析], [转发器受害 4 篇 \ 开放解析滥用 15 篇], fillcol: softbg, stroke-col: slate)
    node((10.35, 1.35), 3.7, 1.35, [递归解析器（主要部署位置）], [受害 15 篇 · 部署 25 篇 (37 条) \ NXNS / KeyTrap / RUC / rProfiler], fillcol: rgb("#e6eff8"), stroke-col: navy)
    node((15.45, 1.35), 4.1, 1.35, [权威服务器 / 恶意权威], [受害 16 篇 · 部署 16 篇 (17 条) \ 委派 / 别名 / DNSSEC / 负载均衡], fillcol: softbg, stroke-col: navy)

    // Arrows between main nodes
    line((3.10, 1.52), (4.10, 1.52), mark: (end: ">", scale: 0.65), stroke: 0.9pt + warn)
    content((3.60, 1.72), text(size: 5.5pt, fill: warn)[查询/伪造])
    line((7.40, 1.52), (8.50, 1.52), mark: (end: ">", scale: 0.65), stroke: 0.9pt + navy)
    content((7.95, 1.72), text(size: 5.5pt, fill: navy)[递归转发])
    line((12.20, 1.52), (13.40, 1.52), mark: (end: ">", scale: 0.65), stroke: 0.9pt + navy)
    content((12.80, 1.72), text(size: 5.5pt, fill: navy)[迭代/委派])

    // Return / reflection paths
    line((13.40, 1.12), (12.20, 1.12), mark: (end: ">", scale: 0.65), stroke: (paint: warn, dash: "densely-dotted", thickness: 0.8pt))
    content((12.80, 0.88), text(size: 5.3pt, fill: warn)[大响应/畸形])
    line((8.50, 1.12), (7.40, 1.12), mark: (end: ">", scale: 0.65), stroke: (paint: warn, dash: "densely-dotted", thickness: 0.8pt))
    line((4.10, 1.12), (3.10, 1.12), mark: (end: ">", scale: 0.65), stroke: (paint: warn, dash: "densely-dotted", thickness: 0.8pt))
    content((3.60, 0.88), text(size: 5.3pt, fill: warn)[反射 (12 篇)])

    // Vertical connections to upper defenses
    line((4.3, 2.81), (5.2, 2.04), mark: (end: ">", scale: 0.6), stroke: (paint: accent, dash: "dashed", thickness: 0.7pt))
    line((10.35, 2.70), (10.35, 2.04), mark: (end: ">", scale: 0.6), stroke: (paint: accent, dash: "dashed", thickness: 0.7pt))
    line((14.4, 2.81), (15.1, 2.04), mark: (end: ">", scale: 0.6), stroke: (paint: accent, dash: "dashed", thickness: 0.7pt))

    // Bottom 4-stage analytical chain
    rect((0.0, -0.75), (17.6, 0.35), radius: 0.1, fill: rgb("#f1f5f9"), stroke: 0.6pt + bordergray)
    let stage(x, t1, t2, col: navy) = {
      content((x, -0.20), box(width: 3.9cm, align(center)[
        #set par(leading: 0.35em, first-line-indent: 0pt)
        #text(size: 6.4pt, weight: "bold", fill: col, font: ("Linux Libertine O", "Noto Sans CJK SC"))[#t1]
        #linebreak()
        #text(size: 5.8pt, fill: textgray, font: ("Linux Libertine O", "Noto Sans CJK SC"))[#t2]
      ]))
    }
    stage(2.1, [① 攻击操作与前提], [极低开销 (11 篇) · 伪造 · 恶意权威])
    stage(6.5, [② 利用的 DNS 机制], [委派 · 缓存 · 重传 · ANY · DNSSEC])
    stage(11.1, [③ 资源与状态变化], [带宽(26) · CPU(15) · 并发(11) · 错态(7)])
    stage(15.5, [④ 正常业务影响], [73.9% 记录未实测正常业务代价], col: warn)

    line((4.15, -0.20), (4.45, -0.20), mark: (end: ">", scale: 0.55), stroke: 0.8pt + slate)
    line((8.60, -0.20), (8.90, -0.20), mark: (end: ">", scale: 0.55), stroke: 0.8pt + slate)
    line((13.20, -0.20), (13.50, -0.20), mark: (end: ">", scale: 0.55), stroke: 0.8pt + slate)
  }))
}

// Figure 2 (used as 图 3 in paper): Mechanism evolution & bypass paths
#let fig-evolution() = {
  scale(x: 89%, y: 89%, reflow: true, cetz.canvas(length: 1cm, {
    import cetz.draw: *

    let boxnode(x, y, w, h, title, desc, col: navy, bg: softbg) = {
      rect((x - w/2, y - h/2), (x + w/2, y + h/2), radius: 0.1, fill: bg, stroke: 0.8pt + col)
      content((x, y), box(width: (w - 0.16) * 1cm, align(center)[
        #set par(leading: 0.33em, first-line-indent: 0pt)
        #text(size: 6.3pt, weight: "bold", fill: col, font: ("Linux Libertine O", "Noto Sans CJK SC"))[#title]
        #linebreak()
        #v(1pt)
        #text(size: 5.4pt, fill: textgray, font: ("Linux Libertine O", "Noto Sans CJK SC"))[#desc]
      ]))
    }

    // Path A
    content((0.1, 3.85), anchor: "west", text(size: 6.9pt, weight: "bold", fill: navy)[路径 A：递归工作量限制与后续绕过])
    boxnode(1.45, 3.05, 2.8, 0.92, [DNS Unchained (2018)], [CNAME 深度链 (8.51×)], col: slate)
    boxnode(5.05, 3.05, 3.3, 0.92, [NXNSAttack (2020)], [不存在 NS 委派 (1621×) \ 引入 MaxFetch 与 No_Fetch], col: navy, bg: rgb("#e6eff8"))
    boxnode(9.20, 3.05, 3.3, 0.92, [NRDelegation (2023)], [重启时清除 No_Fetch \ CPU 放大 5600×], col: warn, bg: rgb("#fff5f5"))
    boxnode(13.10, 3.05, 3.1, 0.92, [CacheFlush (2024)], [绕过追踪上限写缓存 \ 1500 条记录冲刷], col: warn, bg: rgb("#fff5f5"))
    boxnode(16.40, 3.05, 2.4, 0.92, [CAMP / DaLens], [多机制组合 \ 最高 4733× MAF], col: warn, bg: rgb("#fff5f5"))

    line((2.85, 3.05), (3.40, 3.05), mark: (end: ">", scale: 0.6), stroke: 0.8pt + slate)
    line((6.70, 3.05), (7.55, 3.05), mark: (end: ">", scale: 0.6), stroke: 0.9pt + warn)
    content((7.12, 3.32), text(size: 5.1pt, fill: warn, weight: "bold")[标志被清])
    line((10.85, 3.05), (11.55, 3.05), mark: (end: ">", scale: 0.6), stroke: 0.8pt + warn)
    line((14.65, 3.05), (15.20, 3.05), mark: (end: ">", scale: 0.6), stroke: 0.8pt + warn)

    // Path B
    content((0.1, 2.05), anchor: "west", text(size: 6.9pt, weight: "bold", fill: navy)[路径 B：DNSSEC 容错机制与复杂度攻击])
    boxnode(2.00, 1.22, 3.9, 0.95, [DNSSEC 生态测量 (2014)], [RFC 4035 容错原则 \ 大响应 · 穷举验签 · CD=1], col: slate)
    boxnode(6.85, 1.22, 4.1, 0.95, [KeyTrap & NSEC3 (2024)], [碰撞密钥与高迭代哈希 \ 单核阻塞 16h (约 200 万×)], col: warn, bg: rgb("#fff5f5"))
    boxnode(11.95, 1.22, 4.1, 0.95, [RUC 排障缓存复用 (2025)], [滥用 CD=1 未验证缓存 \ 持续 SERVFAIL 超 24h], col: warn, bg: rgb("#fff5f5"))
    boxnode(15.95, 1.22, 3.1, 0.95, [rProfiler / FormalDNS], [形式化语义与工作量建模 \ 预算与缓存协同约束], col: accent, bg: rgb("#eef5fb"))

    line((3.95, 1.22), (4.80, 1.22), mark: (end: ">", scale: 0.6), stroke: 0.9pt + warn)
    line((8.90, 1.22), (9.90, 1.22), mark: (end: ">", scale: 0.6), stroke: 0.8pt + warn)
    line((14.00, 1.22), (14.40, 1.22), mark: (end: ">", scale: 0.6), stroke: 0.8pt + accent)

    // Path C
    content((0.1, 0.22), anchor: "west", text(size: 6.9pt, weight: "bold", fill: navy)[路径 C：重传、聚合与选路机制的滥用])
    boxnode(2.15, -0.58, 4.2, 0.92, [正常重试与缓存韧性 (2018)], [重试使负载均值 8.2× / 单探针峰值 53.5× \ 30% 客户端缓存失效], col: slate)
    boxnode(7.15, -0.58, 4.3, 0.92, [TsuNAME & TsuKing (2021–23)], [循环委派与忽略 RD=0 \ 跨解析器放大 3702×], col: warn, bg: rgb("#fff5f5"))
    boxnode(12.05, -0.58, 4.1, 0.92, [Disablance & TuDoor (2023–24)], [静默拉高 SRTT / 畸形包中断 \ BIND 单包导流 5730 查询], col: warn, bg: rgb("#fff5f5"))
    boxnode(16.00, -0.58, 3.0, 0.92, [DNSBomb (2024)], [超时聚合与快返回 \ 脉冲放大 20000×], col: warn, bg: rgb("#fff5f5"))

    line((4.25, -0.58), (5.00, -0.58), mark: (end: ">", scale: 0.6), stroke: 0.8pt + warn)
    line((9.30, -0.58), (10.00, -0.58), mark: (end: ">", scale: 0.6), stroke: 0.8pt + warn)
    line((14.10, -0.58), (14.50, -0.58), mark: (end: ">", scale: 0.6), stroke: 0.8pt + warn)
  }))
}

// Figure 3: Two-panel quantitative figure (C1 x E3 evaluation blind spot + Open artifacts)
#let fig-blindspot() = {
  scale(x: 91%, y: 91%, reflow: true, cetz.canvas(length: 1cm, {
    import cetz.draw: *

    content((4.5, 3.65), text(size: 7.3pt, weight: "bold", fill: navy)[(a) 防御评估地位 × 正常业务代价结论分布（46 条记录）])

    let cats = (
      ("核心方案实测 (7)", 1, 4, 0, 2),
      ("附带缓解实测 (12)", 2, 2, 0, 8),
      ("现有机制评估 (13)", 0, 2, 1, 10),
      ("仅提建议未测 (14)", 0, 0, 0, 14),
    )
    let scale-x = 0.34
    let x0 = 3.25
    let c-ok = rgb("#2f855a")
    let c-mild = rgb("#3182ce")
    let c-high = rgb("#c53030")
    let c-none = rgb("#cbd5e1")

    for (idx, item) in cats.enumerate() {
      let y = 2.85 - idx * 0.72
      let (label, n1, n2, n3, n4) = item
      content((x0 - 0.15, y), anchor: "east", text(size: 6.2pt, fill: textgray)[#label])
      let cx = x0
      if n1 > 0 {
        rect((cx, y - 0.20), (cx + n1 * scale-x, y + 0.20), fill: c-ok, stroke: none)
        content((cx + n1 * scale-x / 2, y), text(size: 5.8pt, fill: white, weight: "bold")[#n1])
        cx += n1 * scale-x
      }
      if n2 > 0 {
        rect((cx, y - 0.20), (cx + n2 * scale-x, y + 0.20), fill: c-mild, stroke: none)
        content((cx + n2 * scale-x / 2, y), text(size: 5.8pt, fill: white, weight: "bold")[#n2])
        cx += n2 * scale-x
      }
      if n3 > 0 {
        rect((cx, y - 0.20), (cx + n3 * scale-x, y + 0.20), fill: c-high, stroke: none)
        content((cx + n3 * scale-x / 2, y), text(size: 5.8pt, fill: white, weight: "bold")[#n3])
        cx += n3 * scale-x
      }
      if n4 > 0 {
        rect((cx, y - 0.20), (cx + n4 * scale-x, y + 0.20), fill: c-none, stroke: 0.4pt + slate)
        content((cx + n4 * scale-x / 2, y), text(size: 5.8pt, fill: navy, weight: "bold")[#n4])
      }
    }

    let ly = 0.05
    rect((0.2, ly - 0.11), (0.48, ly + 0.11), fill: c-ok, stroke: none)
    content((0.56, ly), anchor: "west", text(size: 5.7pt, fill: textgray)[几乎无影响 (3)])
    rect((2.35, ly - 0.11), (2.63, ly + 0.11), fill: c-mild, stroke: none)
    content((2.71, ly), anchor: "west", text(size: 5.7pt, fill: textgray)[轻度可控代价 (8)])
    rect((4.70, ly - 0.11), (4.98, ly + 0.11), fill: c-high, stroke: none)
    content((5.06, ly), anchor: "west", text(size: 5.7pt, fill: textgray)[显著代价 (1)])
    rect((6.55, ly - 0.11), (6.83, ly + 0.11), fill: c-none, stroke: 0.4pt + slate)
    content((6.91, ly), anchor: "west", text(size: 5.7pt, fill: textgray)[未评估 (34/46, 73.9%)])

    line((9.55, -0.2), (9.55, 3.8), stroke: (paint: bordergray, dash: "dashed", thickness: 0.7pt))

    content((13.5, 3.65), text(size: 7.3pt, weight: "bold", fill: navy)[(b) 评估缺失率与代码/数据公开度])

    let gaps = (
      ("业务代价结论缺失 (E3)", 73.9, "34/46 条"),
      ("正常业务指标缺失 (E1)", 71.7, "33/46 条"),
      ("防御自身开销缺失 (E2)", 69.6, "32/46 条"),
      ("防御效果指标缺失 (D1)", 32.6, "15/46 条"),
    )
    let gx0 = 12.75
    let gscale = 0.039
    for (idx, g) in gaps.enumerate() {
      let y = 2.95 - idx * 0.52
      let (lbl, pct, raw) = g
      content((gx0 - 0.12, y), anchor: "east", text(size: 6.0pt, fill: textgray)[#lbl])
      rect((gx0, y - 0.14), (gx0 + 100 * gscale, y + 0.14), fill: rgb("#eef2f6"), stroke: none)
      rect((gx0, y - 0.14), (gx0 + pct * gscale, y + 0.14), fill: warn, stroke: none)
      content((gx0 + pct * gscale + 0.10, y), anchor: "west", text(size: 5.7pt, fill: warn, weight: "bold")[#pct% (#raw)])
    }

    content((13.5, 0.85), text(size: 6.5pt, weight: "bold", fill: navy)[32 篇文献代码/数据公开度])
    let ox = 10.35
    let oscale = 0.21
    rect((ox, 0.20), (ox + 18 * oscale, 0.56), fill: rgb("#94a3b8"), stroke: none)
    content((ox + 9 * oscale, 0.38), text(size: 5.9pt, fill: white, weight: "bold")[未公开 18 篇 (56.3%)])
    rect((ox + 18 * oscale, 0.20), (ox + 29 * oscale, 0.56), fill: accent, stroke: none)
    content((ox + 23.5 * oscale, 0.38), text(size: 5.9pt, fill: white, weight: "bold")[部分 11 (34.4%)])
    rect((ox + 29 * oscale, 0.20), (ox + 32 * oscale, 0.56), fill: c-ok, stroke: none)
    content((ox + 30.5 * oscale, 0.00), text(size: 5.6pt, fill: c-ok, weight: "bold")[完整 3 篇 (9.4%)])
  }))
}

// Figure 4: Attacker Cost (B5) x Time Window (C5) Matrix across 46 rows
#let fig-matrix() = {
  cetz.canvas(length: 1cm, {
    import cetz.draw: *

    let cols = ("单查生命期", "固定秒窗", "滑动/惩罚窗", "缓存 TTL", "静态规则", "不适用/未明")
    let rows = (
      ("极低单查 (16 条)", (9, 0, 0, 4, 2, 1)),
      ("低速脉冲 (5 条)", (2, 0, 0, 0, 1, 2)),
      ("中等放大 (14 条)", (4, 1, 2, 0, 2, 5)),
      ("高并发洪泛 (6 条)", (0, 1, 2, 1, 2, 0)),
      ("无特定攻击 (5 条)", (3, 0, 0, 0, 2, 0)),
    )

    let x0 = 3.8
    let cw = 1.65
    let rh = 0.54
    let y0 = 2.6

    for (j, cname) in cols.enumerate() {
      content((x0 + j * cw + cw/2, y0 + 0.32), text(size: 6.1pt, weight: "bold", fill: navy)[#cname])
    }

    for (i, r) in rows.enumerate() {
      let y = y0 - i * rh
      let (rname, vals) = r
      content((x0 - 0.15, y - rh/2), anchor: "east", text(size: 6.1pt, fill: textgray)[#rname])
      for (j, v) in vals.enumerate() {
        let cx = x0 + j * cw
        let bg = if v == 0 { rgb("#f8fafc") } else if v >= 8 { rgb("#1b365d") } else if v >= 3 { rgb("#6390c8") } else { rgb("#dbeafe") }
        let fg = if v >= 3 { white } else if v == 0 { rgb("#cbd5e1") } else { navy }
        rect((cx + 0.04, y - rh + 0.04), (cx + cw - 0.04, y - 0.04), fill: bg, stroke: 0.4pt + bordergray)
        content((cx + cw/2, y - rh/2), text(size: 6.7pt, weight: if v > 0 { "bold" } else { "regular" }, fill: fg)[#v])
      }
    }
  })
}
