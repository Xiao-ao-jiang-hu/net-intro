# DNS 拒绝服务攻击防御综述：填表规范与三人分工说明

配套表格模板：[dns_dos_survey_template.csv](./dns_dos_survey_template.csv)  
适用范围：开题报告选定的 32 篇核心文献（编号 `01`–`32`，均来自 `essays.zip`）

---

## 1. 文件使用与协作规范

1. **打开与编辑方式**
   - `dns_dos_survey_template.csv` 已采用 **UTF-8 with BOM（`utf-8-sig`）** 编码，Windows/macOS 下使用 Microsoft Excel、WPS 表格或在线表格（飞书多维表格、腾讯文档、Google Sheets）导入均可直接正常显示中文。
   - 如使用在线表格协同，建议直接导入该 CSV 作为底表；若本地用 Excel 编辑后再导出，**请务必另存为 `CSV UTF-8 (逗号分隔)`**，切勿存成 ANSI/GBK，以免中文乱码或破坏后续脚本分析。
   - **禁止擅自修改首行表头名称与列顺序**（共 30 列）。`A1_论文编号` 建议作为文本格式保留前导零（如 `01`、`06`）。
2. **多选与分隔符约定**
   - 凡标记为 **强形式化（多选）** 的字段，允许填写多个标准标签，**统一使用英文分号加空格 `; ` 分隔**（例如：`Recursive_Resolver; Authoritative_NS`）。
   - 请直接复制第 3 节词表中的**英文短码或指定中文枚举值**，不要自行更改大小写、拼写或添加同义词，否则后续聚合画图会无法自动归类。
3. **空值填写铁律（三人必须严格区分）**
   - `N/A`：该字段对本篇论文**概念上不适用**（例如纯测量论文没有提出具体防御方案时，`C4`–`C6` 填 `N/A`）。
   - `Not Evaluated`：论文**提到了该维度/方案，但未做实验测量或评估**（例如攻击论文仅在末尾口头建议了某种防御，但未实测防御效果与正常业务时延，此时 `D1`/`E1` 填 `Not Evaluated`；这也是综述对比的重要发现）。
   - `Not Reported`：论文**确实做了实验，但正文未披露该项具体配置或数值**（例如未说明测试使用的软件版本号或具体阈值）。
4. **示例行说明**
   - 表格中第 `06` 行（`NXNSAttack`）已完整预填，作为全组口径基准参考；对应负责人在精读原文后，可在 `D2`、`E4`、`F3`、`G2` 中补充更精确的论文实测数值与实验环境细节。

---

## 2. 30 个字段逐列填写规范

表格按开题报告「攻击者操作 → DNS 处理过程 → 资源/状态变化 → 正常业务影响」与防御比较框架拆分为 7 个模块（A–G），共 30 列：

| 模块 | 列名 | 规范化级别 | 填写格式与说明 |
| :--- | :--- | :--- | :--- |
| **A. 基础元数据** | `A1_论文编号` | 强形式化 | 两位编号 `01`–`32`；一文拆多行时记为 `01a`、`01b` |
| | `A2_论文简称与出处` | 半结构化 | 已预填原文完整标题；精读后建议在前面补充 `简称 (会议/期刊 年份) - 原标题` |
| | `A3_PPT主题分组` | 强形式化（单选） | 已按开题报告第 4 页的 6 个分组预填，一般无需改动 |
| | `A4_论文研究角色` | 强形式化（单选） | 区分攻击+防御、攻击+讨论、纯防御系统、测量、韧性实证、形式化建模 |
| **B. 攻击与威胁模型** | `B1_攻击受害目标` | 强形式化（多选） | 受害实体（解析器 / 权威服务器 / 转发器 / 第三方受害者 / 特定域名等） |
| | `B2_利用的DNS机制` | 强形式化（多选） | 所触发或滥用的 DNS 协议/解析机制 |
| | `B3_耗尽的资源或状态` | 强形式化（多选） | 被攻击耗尽或破坏的资源/状态（带宽、CPU、缓存、并发槽位、持续错误状态） |
| | `B4_攻击者前提能力` | 强形式化（多选） | 发起攻击所需前提（伪造源 IP、控制恶意权威、开放解析器、僵尸网络等） |
| | `B5_攻击者开销形态` | 强形式化（单选） | 触发攻击所需的输入流量/规模等级 |
| | `B6_攻击机制简述` | 自由文本 | 50–100 字以内，概括「攻击者动作 → DNS 内部触发链 → 恶果」 |
| **C. 防御方案拆解** | `C1_防御在文中的地位` | 强形式化（单选） | 标明本文防御是核心实测、附带实测、仅提建议未测，还是评估现有机制 |
| | `C2_防御部署位置` | 强形式化（多选） | 防御部署节点（递归解析器、权威、上游 ISP/IXP、P4 数据面等） |
| | `C3_防御手段类型` | 强形式化（多选） | 防御归属的技术大类 |
| | `C4_限制或统计对象` | 强形式化（多选） | **核心对比维度 1**：具体限流/统计/隔离的对象 |
| | `C5_统计时间周期` | 强形式化（单选） | **核心对比维度 2**：计数或配额重置的时间窗口类型 |
| | `C6_超限处理与重置` | 强形式化（多选） | **核心对比维度 3**：超过阈值或检测异常后的处置动作与窗口重置方式 |
| | `C7_方案原理与关键参数` | 半结构化+文本 | 格式：`方案名 (关键阈值/参数)：1 句核心原理`；无参数则写机制名 |
| **D. 防御效果** | `D1_防御效果指标` | 强形式化（多选） | 论文用来衡量攻击缓解或检测效果的指标 |
| | `D2_效果量化摘要` | 半结构化 | 格式：`[指标] 防御前 -> 防御后 (变化幅度)`；未做实测填 `Not Evaluated` |
| | `D3_防御局限与绕过` | 自由文本 | 50–100 字以内，记录已知绕过手法、前提依赖或后续文献指出的缺陷 |
| **E. 正常业务与开销** | `E1_正常业务影响指标` | 强形式化（多选） | 论文评估对良性用户/正常流量造成的影响指标 |
| | `E2_防御自身系统开销` | 强形式化（多选） | 防御方案自身引入的额外 CPU、内存、网络往返或基础设施部署成本 |
| | `E3_业务代价结论` | 强形式化（单选） | 对正常业务影响的定性总结（用于后续分组对照） |
| | `E4_代价细节与数值` | 半结构化 | 具体代价数值（如“吞吐降 <2%，尾时延增 15ms”）或定性原因说明 |
| **F. 实验条件与可比性** | `F1_评估方法` | 强形式化（多选） | 用于支撑论文结论的实验/研究方法 |
| | `F2_数据或流量来源` | 强形式化（多选） | 实验使用的工作负载、流量集或扫描数据源 |
| | `F3_软件版本与环境备注` | 半结构化 | 注明 DNS 软件版本、缓存冷热、硬件/平台等，如 `BIND 9.16 / Unbound 1.10 / P4 BMv2` |
| | `F4_代码或数据公开度` | 强形式化（单选） | 论文工具/PoC/数据集的开源可用情况 |
| **G. 协同管理** | `G1_负责人` | 强形式化（单选） | 已预填分工标记（`同学1` / `同学2` / `同学3`），可统一替换为真实姓名 |
| | `G2_备注_建议增词` | 自由文本 | 记录精读疑问、拆行原因，以及**建议向词表增补的新标签** |

---

## 3. 标准化词表（v1.0）

填写强形式化列时，**必须从以下对应列表中选值**（多选列用 `; ` 拼接）。如遇空值情况，请按第 1 节铁律填写 `N/A`、`Not Evaluated` 或 `Not Reported`。

### A3_PPT主题分组（单选，已预填）
- `流量放大与时间集中`
- `递归工作量与组合传播`
- `计算、缓存与持续失败`
- `实际部署与业务韧性`
- `过滤与资源保护方案`
- `形式化与工作量建模`

### A4_论文研究角色（单选）
- `Attack+Defense`：提出新攻击，并对新提出的防御/缓解方案进行了实验评估
- `Attack+Discussion`：提出新攻击，但对防御仅作建议性讨论或定性说明
- `Defense_System`：专门面向 DNS DoS 的检测、过滤或防护系统论文
- `Measurement`：大规模公网/核心网测量论文（量化放大因子、开放解析器/转发器或生态态势）
- `Resilience_Empirical`：真实攻击事件复盘或现有韧性机制（Anycast、缓存、重试）的实证评估
- `Formal_Modeling`：形式化语义、工作量建模或自动化攻击发现框架

### B1_攻击受害目标（多选）
- `Recursive_Resolver`：递归解析器
- `Authoritative_NS`：权威服务器（含根、TLD 及普通域权威）
- `Forwarder`：DNS 转发器（含透明转发器）
- `Third_Party_Victim`：被反射放大流量打向的任意第三方网络目标
- `End_User_Resolution`：特定域名或终端用户的正常解析可用性
- `Load_Balancer_Infra`：权威服务器集群的负载均衡调度或 Anycast 节点路由平衡

### B2_利用的DNS机制（多选）
- `Referral_Delegation`：NS 委派链（含无响应委派、不存在 NS 委派、过度委派）
- `Alias_Chain`：CNAME / DNAME 别名重定向链
- `Cyclic_Dependency`：循环依赖或解析环路
- `Retry_Timeout`：超时重传、查询聚合或响应快返回等时序/可靠性机制
- `DNSSEC_Crypto`：DNSSEC 签名验证或 NSEC3 存在性/不存在性证明计算
- `DNSSEC_CD_Cache`：DNSSEC 排障位（CD）与未验证缓存复用机制
- `Cache_Eviction_TTL`：缓存驱逐/冲刷、极低 TTL 或随机子域绕过缓存
- `Large_Response_ANY`：ANY / TXT / DNSSEC 等大响应包反射机制
- `Malformed_Packet`：畸形响应包预处理逻辑缺陷
- `Echo_Forwarder`：单查询多响应（回声解析器）或透明转发器滥用
- `SRTT_Server_Selection`：解析器对权威服务器的 RTT 测速选路与负载均衡机制
- `Volumetric_Flood`：普通高并发查询洪泛或随机子域水刑（Water Torture）

### B3_耗尽的资源或状态（多选）
- `Bandwidth_PPS`：网络链路带宽或包转发速率（PPS）
- `CPU_Compute`：CPU 算力（解析、加密验签、哈希计算等）
- `Cache_Capacity`：解析器缓存空间或 NS 缓存槽位（含缓存污染与冲刷）
- `Concurrency_State`：并发查询槽位、待决请求队列、Socket 或连接状态表
- `Persistent_Error_State`：持续错误/不可达状态、高 SERVFAIL 率或长期选路失衡

### B4_攻击者前提能力（多选）
- `IP_Spoofing`：需要源 IP 伪造能力（常见于反射放大）
- `Control_Malicious_AuthNS`：需要控制恶意权威服务器或可配域名记录
- `Open_Resolvers_Abuse`：需要借助公网开放解析器或透明转发器
- `Off_Path`：路径外攻击者（无需中间人监听路径）
- `Botnet_Multi_Client`：需要多源僵尸网络或分布式客户端发包
- `Single_Client`：单台普通客户端即可触发攻击
- `Zone_Misconfig`：依赖目标域名或权威现有的配置缺陷（如循环依赖）

### B5_攻击者开销形态（单选）
- `Ultra_Low`：单包或极少量请求即可触发高放大或严重资源耗尽
- `Low_Pulsing`：平均发送速率很低，但通过时间聚集形成高强度脉冲
- `Moderate_Amplified`：需要中等输入规模，经显著放大后造成过载
- `High_Volumetric`：依赖较大规模发包源（如 Botnet）发起洪泛
- `N/A`：非攻击型或未定义攻击输入形态的论文

### C1_防御在文中的地位（单选）
- `Core_Evaluated`：论文核心提出的防御方案，且有系统实验评估
- `Mitigation_Evaluated`：攻击论文中附带提出缓解补丁，且做了对比实验
- `Proposed_Only`：仅提出缓解建议、参数调优或补丁思路，未做实验评估
- `Existing_Evaluated`：重点评估现有部署机制（如 Anycast、缓存、禁用 ANY、RRL 等）
- `None`：未涉及具体防御方案

### C2_防御部署位置（多选）
- `Resolver`：递归解析器侧
- `AuthNS`：权威服务器侧
- `ISP_IXP_Upstream`：上游 ISP、IXP 或流量清洗节点
- `DataPlane_P4_Switch`：可编程数据面（如 P4 交换机）或网卡/网关硬件面
- `Stub_Client`：客户端或本地 Stub 解析器
- `Protocol_Standard`：DNS 协议规范层或域名区域配置规范层面
- `Multi_Site_Anycast`：多站点 Anycast 或分布式基础设施架构

### C3_防御手段类型（多选）
- `Source_Rate_Limit`：按源地址/网段限速（如 RRL）或源地址验证/过滤
- `Per_Query_Work_Cap`：单次查询工作量上限（如 MaxFetch、委派深度/跳数/重试次数上限）
- `Crypto_Validation_Cap`：DNSSEC 验签次数上限、密钥尝试上限或 NSEC3 迭代次数限制
- `Concurrency_Cache_Quota`：并发槽位配额、缓存配额、缓存隔离（如 CD 位隔离）或抗冲刷策略
- `Anomaly_Sketch_Filter`：基于 Sketch / Distinct Heavy Hitters / Bloom Filter / 异常检测的过滤
- `Stateful_1to1_Mapping`：请求-响应一一映射校验（用于反反射/反未请求响应）
- `Response_Restriction`：禁用或限制 ANY、强制截断（TC 切 TCP）、限制响应包大小
- `Resilience_Architecture`：Anycast 容灾、多级缓存、SERVE-STALE 过期复用、多权威冗余
- `Logic_Patch_Hardening`：解析器预处理逻辑修复、状态机边界约束或选路策略加固

### C4_限制或统计对象（多选）
- `Source_IP_Prefix`：源 IP 或网段前缀
- `Single_Query_Resolution`：单次客户端查询的完整递归解析过程
- `Domain_Zone_Subdomain`：目标域名、区域或 `<domain, subdomain>` 键对
- `Referral_NS_Target`：单次委派中提取的 NS 数量或向外部权威发起的子查询数
- `Crypto_Op_Per_Query`：单次查询触发的密码学验签/哈希操作次数
- `Query_Response_Pair`：出向查询与入向响应的五元组/TXID 匹配对
- `Global_Traffic_Queue`：全局流量速率、总并发队列或全局缓存条目
- `N/A`

### C5_统计时间周期（单选）
- `Per_Query_Lifetime`：单次查询解析生命周期内（与绝对时间窗无关，如 MaxFetch、验签上限）
- `Fixed_Window_Sec`：固定秒级/亚秒级时间窗口（如 RRL 每秒配额）
- `Sliding_Epoch`：滑动时间窗或周期性轮换衰减（如 Sketch / Bloom Filter 周期重置）
- `Punishment_TTL`：触发异常后对源实施的限时惩罚封禁时长
- `Cache_TTL_Horizon`：依赖记录自身的缓存 TTL 生存周期
- `Static_Rule`：无时间统计窗口的静态协议/架构/逻辑规则（如禁用 ANY、Anycast 分流）
- `Not_Specified`
- `N/A`

### C6_超限处理与重置（多选）
- `Drop_Block`：直接丢弃数据包或阻断连接
- `Return_Error`：主动返回 SERVFAIL / REFUSED / NXDOMAIN 等错误响应
- `Slip_TC_TCP`：截断响应并置 `TC=1` 迫使重传切换 TCP（或 RRL Slip）
- `Defer_Lazy_Fetch`：延迟/懒加载到后续请求再逐步解析（如 MaxFetch）
- `Throttle_Backoff`：限速、指数退避或加入临时惩罚表
- `Bypass_Isolate`：跳过异常逻辑或隔离高风险缓存区（如独立排障缓存）
- `Window_Reset_Decay`：时间窗口到期清零、计数器平滑衰减或数据结构轮换重置
- `Not_Specified`
- `N/A`

### D1_防御效果指标（多选）
- `PAF_Packet_Amp`：包放大倍数（PAF）下降情况
- `BAF_Byte_Amp`：字节/带宽放大倍数（BAF）下降情况
- `Attack_QPS_Volume`：攻击流量速率、攻击 QPS 或到达目标的恶意包数降幅
- `CPU_Load`：服务器 CPU 利用率或单请求处理耗时降幅
- `Memory_Cache_Usage`：内存/缓存占用或恶意缓存失效率控制情况
- `Detection_Accuracy`：检测/分类准确率（TPR、Recall、Precision、F1）
- `Availability_Success_Rate`：攻击期间正常服务的可用率或解析成功率提升
- `Recovery_Time`：攻击停止或触发后的服务恢复时间（TTR）
- `Formal_Work_Bound`：形式化证明或计算出的最坏情况工作量上界
- `Not_Evaluated`

### E1_正常业务影响指标（多选）
- `Benign_Success_Rate`：正常查询成功率、超时率或 SERVFAIL 率
- `Resolution_Latency_RTT`：正常解析时延、尾时延（P95/P99）或 RTT
- `Throughput_QPS`：正常用户服务吞吐量（QPS）
- `Cache_Hit_Rate`：正常流量缓存命中率
- `False_Positive_Rate`：正常流量/合法用户被误杀率（FPR）
- `Compatibility_Failure`：对合法但配置复杂域名（如长 CNAME 链、多密钥区）造成的解析失败
- `Not_Evaluated`

### E2_防御自身系统开销（多选）
- `CPU_Overhead`：防御机制引入的额外 CPU 处理/检测开销
- `Memory_State_Overhead`：额外内存、SRAM、Sketch 或状态表存储开销
- `Extra_Round_Trips`：额外的网络 RTT 或迫使客户端/解析器切换 TCP 的开销
- `Deploy_Infra_Cost`：硬件升级（如 P4 交换机）、Anycast 扩容或跨机构协同部署成本
- `Negligible_Low`：论文明确评估证明自身资源开销极低可忽略
- `Not_Evaluated`

### E3_业务代价结论（单选）
- `几乎无影响`：实测对正常查询成功率、时延、吞吐及误杀率均无明显负面影响
- `轻度可控代价`：对特定边缘场景（如极长委派链/首次查询/个别重负载）有轻微可控影响
- `显著代价`：存在明显误杀（FPR）、兼容失败、时延激增或高昂基础设施成本
- `Not Evaluated`：未对正常业务代价做实测评估

### F1_评估方法（多选）
- `Controlled_Testbed`：本地物理机/虚拟机/容器/云端受控实验床
- `Trace_Replay`：基于抓包数据集的离线或在线流量回放
- `Active_Internet_Scan`：面向公网解析器、域名或权威的主动探测扫描
- `Passive_Telemetry`：基于 IXP、暗网（Darknet）或 TLD 运营数据的被动监测分析
- `Simulation_Model`：数值仿真、排队/概率建模或形式化验证工具分析
- `Real_Event_Study`：真实历史重大 DDoS 事件（如 2015 根区事件）的实证复盘

### F2_数据或流量来源（多选）
- `Synthetic_Workload`：人工构造的查询负载或统计分布（如 Zipf 合成流）
- `Public_Trace`：公开网络测量/流量数据集（如 MAWI、CAIDA、OpenINTEL、Tranco/Alexa）
- `Operator_Real_Traffic`：真实递归解析器、ccTLD/根服务器或 IXP 生产流量
- `Open_Resolver_Scan`：公网开放解析器/转发器普查列表
- `Formal_Spec_Code`：DNS RFC 规范文本或主流 DNS 软件源码

### F4_代码或数据公开度（单选）
- `完整公开`：防御代码/原型或完整测量工具与复现脚本已公开
- `部分公开`：仅公开了攻击 PoC、部分测量脚本或脱敏样本数据
- `未公开`：未提供开源代码或数据链接（或受限于运营商保密协议）

---

## 4. 特殊论文类型与边界情况处理

1. **一文含多个独立攻击或防御方案（拆子行规则）**
   - 例如：`01_TuDoor` 包含 `DNSPoisoning`、`DNSDoS`、`DNSConsuming`；`30_HELP4DNS` 包含针对 Query Flood 的限速模块和针对放大攻击的一对一映射模块。
   - **处理方式**：在 CSV 中复制该行，将 `A1_论文编号` 改为 `01a`、`01b`（或 `30a`、`30b`），并在 `A2_论文简称与出处` 中注明子方案名称（如 `HELP4DNS-RateLimiter` vs `HELP4DNS-1to1Mapping`），保证**每一行对应单一清晰的攻击与防御对照关系**。
2. **偏测量 / 实证 / 形式化论文的填写技巧**
   - **测量类（如 `08, 12, 23–28`）**：`A4` 选 `Measurement`。若论文重点量化潜在攻击向量且末尾仅给出通用操作建议（如关闭开放解析器、禁用 ANY），`C1` 选 `Proposed_Only` 或 `Existing_Evaluated`，未测的 `C4–C6` 填 `N/A`，`D1`/`E1` 填 `Not Evaluated`；若论文实测了禁用 ANY 的效果（如 `24_ANYway`），则在 `C1` 选 `Existing_Evaluated` 并如实填写量化效果与代价。
   - **业务韧性实证类（如 `09, 21, 22, 32`）**：`A4` 选 `Resilience_Empirical`，`C1` 选 `Existing_Evaluated`，重点把 `C2–C7` 和 `D/E` 用来刻画 **Anycast、多级缓存、重传机制** 在真实或受控攻击下的表现与副作用。
   - **形式化建模类（如 `17, 31`）**：`A4` 选 `Formal_Modeling`，重点填写 `C7` 刻画模型给出的工作量上界指导原则，`D1` 选 `Formal_Work_Bound`。
3. **遇到词表未覆盖的新概念怎么办？**
   - 先选择最接近的现有标签（如暂时无法归类先标 `Not_Specified`），同时**务必在最后一列 `G2_备注_建议增词` 中写明**：`[建议增词] 列名: 建议新词（原因）`。每周末汇总时由三人共同讨论是否纳入词表 `v1.1`。

---

## 5. 三人分工总表与详细阅读清单

为保证每位成员负责的内容在技术脉络上连贯、工作量（重度系统/攻防论文 vs 偏轻量测量论文）均衡，按 PPT 第 4 页的 6 个分组两两组合，分配为 **11 + 11 + 10 篇**（请在确定人选后将表格 `G1_负责人` 列的 `同学1/2/3` 批量替换为 `谢语桐 / 王溢 / 王思图` 对应姓名）：

| 分工代号 | 负责 PPT 分组 | 论文篇数 | 工作量特征 |
| :--- | :--- | :--- | :--- |
| **同学 1** | 流量放大与时间集中（9 篇）+ 形式化与工作量建模（2 篇） | **11 篇** | 偏重反射/放大/脉冲与生态测量（其中 7 篇测量类阅读较快），搭配 2 篇形式化建模论文 |
| **同学 2** | 递归工作量与组合传播（6 篇）+ 实际部署与业务韧性（5 篇） | **11 篇** | 完整覆盖递归放大技术演进线，搭配 5 篇结构韧性与真实事件实证论文 |
| **同学 3** | 计算、缓存与持续失败（6 篇）+ 过滤与资源保护方案（4 篇） | **10 篇** | 偏重 DNSSEC/缓存/解析器逻辑复杂度攻击及 4 篇纯防御算法/数据面系统，技术密度高，少 1 篇平衡负荷 |

### 同学 1 阅读清单（共 11 篇）
- [ ] `02` | **流量放大与时间集中** | DNSBomb: A New Practical-and-Powerful Pulsing DoS Attack Exploiting DNS Queries-and-Responses
- [ ] `08` | **流量放大与时间集中** | Amplification Hell: Revisiting Network Protocols for DDoS Abuse
- [ ] `18` | **流量放大与时间集中** | Optimizing Recurrent Pulsing Attacks using Application-Layer Amplification of Open DNS Resolvers
- [ ] `23` | **流量放大与时间集中** | The Far Side of DNS Amplification: Tracing the DDoS Attack Ecosystem from the Internet Core
- [ ] `24` | **流量放大与时间集中** | ANYway: Measuring the Amplification DDoS Potential of Domains
- [ ] `25` | **流量放大与时间集中** | A Matter of Degree: Characterizing the Amplification Power of Open DNS Resolvers
- [ ] `26` | **流量放大与时间集中** | DNSSEC and Its Potential for DDoS Attacks: A Comprehensive Measurement Study
- [ ] `27` | **流量放大与时间集中** | Hazardous Echoes: The DNS Resolvers that Should Be Put on Mute
- [ ] `28` | **流量放大与时间集中** | Forward to Hell? On the Potentials of Misusing Transparent DNS Forwarders in Reflective Amplification Attacks
- [ ] `17` | **形式化与工作量建模** | Resolve the Unresolved: Systematic Work Profiling for DNS Resolvers
- [ ] `31` | **形式化与工作量建模** | A Formal Framework for End-to-End DNS Resolution

### 同学 2 阅读清单（共 11 篇）
- [ ] `03` | **递归工作量与组合传播** | CAMP: Compositional Amplification Attacks against DNS
- [ ] `06` | **递归工作量与组合传播** | NXNSAttack: Recursive DNS Inefficiencies and Vulnerabilities *（已预填作示例，需复核精修数值）*
- [ ] `07` | **递归工作量与组合传播** | TsuNAME: Exploiting Misconfiguration and Vulnerability to DDoS DNS
- [ ] `12` | **递归工作量与组合传播** | DaLens: Charting DNS Self-Amplification Threats at Large
- [ ] `13` | **递归工作量与组合传播** | DNS Unchained: Amplified Application-Layer DoS Attacks Against DNS Authoritatives
- [ ] `15` | **递归工作量与组合传播** | TsuKing: Coordinating DNS Resolvers and Queries into Potent DoS Amplifiers
- [ ] `04` | **实际部署与业务韧性** | Silence is not Golden: Disrupting the Load Balancing of Authoritative DNS Servers
- [ ] `09` | **实际部署与业务韧性** | When the Dike Breaks: Dissecting DNS Defenses During DDoS
- [ ] `21` | **实际部署与业务韧性** | Anycast vs. DDoS: Evaluating the November 2015 Root DNS Event
- [ ] `22` | **实际部署与业务韧性** | Investigating the Impact of DDoS Attacks on DNS Infrastructure
- [ ] `32` | **实际部署与业务韧性** | Comments on DNS Robustness

### 同学 3 阅读清单（共 10 篇）
- [ ] `01` | **计算、缓存与持续失败** | TuDoor Attack: Systematically Exploring and Exploiting Logic Vulnerabilities in DNS Response Pre-processing with Malformed Packets
- [ ] `05` | **计算、缓存与持续失败** | A Flushing Attack on the DNS Cache
- [ ] `10` | **计算、缓存与持续失败** | The Harder You Try, The Harder You Fail: The KeyTrap Denial-of-Service Algorithmic Complexity Attacks on DNSSEC
- [ ] `11` | **计算、缓存与持续失败** | Your Shield is My Sword: A Persistent Denial-of-Service Attack via the Reuse of Unvalidated Caches in DNSSEC Validation
- [ ] `14` | **计算、缓存与持续失败** | Attacking with Something That Does Not Exist: ‘Proof of Non-Existence’ Can Exhaust DNS Resolver CPU
- [ ] `16` | **计算、缓存与持续失败** | NRDelegationAttack: Complexity DDoS Attack on DNS Recursive Resolvers
- [ ] `19` | **过滤与资源保护方案** | Anomaly-based Filtering of Application-Layer DDoS Against DNS Authoritatives
- [ ] `20` | **过滤与资源保护方案** | Mitigating DNS Random Subdomain DDoS Attacks by Distinct Heavy Hitters Sketches
- [ ] `29` | **过滤与资源保护方案** | DAmpADF: A Framework for DNS Amplification Attack Defense Based on Bloom Filters and NAmpKeeper
- [ ] `30` | **过滤与资源保护方案** | HELP4DNS: Leveraging the Programmable Data Plane for Effective and Robust Defense Against DDoS Attacks on DNS

---

## 6. 建议推进节奏（对接开题报告第 10–13 周计划）

1. **第 10 周初（口径校准试填）**：正式开工前，三人各自先独立精读并试填 **2 篇共同基准论文**（推荐 `06_NXNSAttack` 复核 + `19_Anomaly-based Filtering` 或 `09_When the Dike Breaks`），碰头比对字段填写差异并冻结词表 `v1.1`。
2. **第 10–12 周（并行精读填表）**：各自按上述清单完成所负责论文的精读与填写；如遇 `G2_备注_建议增词` 需求，先登记再于每周例会统一合入。
3. **第 13 周末（交叉抽检与合并）**：三人交叉抽检彼此的 2–3 行记录（重点核对 `C4–C6`、`D2` 量化口径和 `E3` 业务代价定级是否一致），合并形成最终分析总表，用于第 14–15 周的对比图表与综述初稿撰写。
