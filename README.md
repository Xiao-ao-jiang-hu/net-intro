# DNS 拒绝服务攻击防御方案综述与效果-代价对比

本项目为《网络空间安全基础与前沿》课程综述项目。围绕 2014–2026 年间 32 篇 DNS 拒绝服务（DoS）攻防代表性文献，项目构建了包含 30 个字段的标准化分析框架（归并为 46 条对照记录），并在可比条件下对各类防御方案的效果与正常业务代价开展定量对比。

## 目录结构

```text
.
├── paper/                          # 综述论文 Typst 源码与编译输出
│   ├── main.typ                    # 论文主文档（基于 @preview/rubber-article:0.5.2）
│   ├── figures.typ                 # 矢量图表源码（CeTZ）
│   ├── helpers.typ                 # 三线表、结论框与配色辅助定义
│   ├── refs.bib                    # 32 篇核心文献及关键 RFC 的 BibTeX 引用
│   └── main.pdf                    # 编译生成的最终综述 PDF
├── data/                           # 标准化分析数据与大纲
│   ├── dns_dos_survey_final.csv    # 汇总校验后的总表（32 篇 / 46 条 / 30 字段）
│   ├── dns_dos_survey_guide.md     # 表格字段规范与词表说明
│   ├── paper_outline.md            # 综述报告详细提纲
│   └── raw/                        # 成员精读原始分表
│       ├── dns_dos_survey_1.csv
│       ├── dns_dos_survey_wangyi.csv
│       └── dns_dos_survey_template.csv
└── materials/                      # 课程文档与原始文献资料（essays.zip 已由 .gitignore 忽略）
    ├── assignment.pptx
    └── report.pptx
```

## 编译论文

需要本地安装 Typst（本项目验证版本为 `0.14.2`）：

```bash
typst compile paper/main.typ paper/main.pdf
```
