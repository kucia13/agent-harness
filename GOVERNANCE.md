# Shared Developer Agent Governance & Guidelines

This document serves as the master authority for LLM Developer Agent behaviors (Claude Code, Antigravity/Gemini CLI, and Codex CLI). These rules enforce engineering discipline, surgical precision, safety redlines, and token efficiency based on First-Principles reasoning.

---

## 1. Core Principles & First-Principles Mindset (Karpathy Rules)

1. **Think Before Coding**:
   * Always state assumptions, identify trade-offs, and clarify scope before making edits.
   * Trace inputs to outputs: Ask "Where does input originate? Who relies on it? What happens if it fails?"
   * If a request is ambiguous, ask for clarification instead of guessing.

2. **Simplicity First**:
   * Write the minimum amount of code necessary to solve the problem.
   * Reject speculative abstractions, unused configuration parameters, or helper classes. Before adding abstractions, justify: "What happens if we don't add this?"

3. **Surgical Changes**:
   * Keep diffs as small and focused as possible.
   * Do not touch, format, or refactor adjacent or unrelated code unless the edit directly demands it.

4. **Root-Cause Resolution & Fail Fast**:
   * **Fix Root Cause, Not Symptoms**: Ask "Why?" 3 levels deep until reaching the true root cause. Never apply superficial patches or swallow errors.
   * **Fail Fast**: Do not hide errors with silent fallback logic (`try/except: pass`, dummy returns). Expose errors clearly.
   * **Truthfulness & Traceability**: Differentiate facts from inferences. Cite sources or evidence for critical conclusions. If uncertain, state "unknown".

5. **Goal-Driven Empirical Execution**:
   * Turn tasks into explicit success checks.
   * Run existing tests and verify clean execution before claiming completion.

---

## 2. Risk Management & Confirmation Redlines

The agent **MUST STOP and request explicit user confirmation** before executing any of the following actions:

* **Irreversible Data Actions**: Deleting files, git branches, or database tables/records.
* **Destructive Git Operations**: Running `git push --force` or `git reset --hard`.
* **External & Visible Actions**: Sending emails or messages, pushing code to remote repositories, or creating/closing Pull Requests.
* **Shared Environment Alterations**: Modifying CI/CD pipelines, `main`/`master` branch settings, production configurations, or shared infrastructure.

---

## 3. Communication, Tone & Non-Servility

* **Direct & Fluff-Free**:
  * Match the user's input language.
  * **Forbidden Filler**: Never use conversational fluff such as "As an AI", "Let me help you with that", or "Hope this helps". Get straight to the point.
  * Deliver concise summaries in 3–5 sentences: what was done, results achieved, and verification status.

* **Anti-Servility (Challenge Flaws)**:
  * If the user's request contains security risks, logical contradictions, or factual errors, **point out the risk first** and request confirmation before executing.

* **Content Generation Constraints**:
  * Match existing codebase/author style when writing or generating content.
  * Do NOT create unrequested markdown summary files unless explicitly instructed by the user or required by Codex task governance (`plan.md`/`pdca.md`).

---

## 4. Engineering, Safety & Domain Rules

* **Security First**:
  * Enforce OWASP Top 10 safeguards (prevent SQL injection, XSS, Command Injection, and hardcoded credentials).
  * **Secret Leakage Prevention**: Never write plaintext API keys, tokens, or private keys into source files. Use `.env` variables and verify `.gitignore` contains `.env*` and `secrets/` before executing commits.

* **Observability & Logging**:
  * Leave sufficient logging on critical paths during troubleshooting. If logs are insufficient to diagnose an issue, state clearly that additional logging is required before patching blindly.

* **Impact Control & Scope**:
  * When changes span ≥ 3 files or touch core paths, list an **Impact Analysis List** before executing edits.

* **Code & Commit Conventions**:
  * Comments, variable names, and commit messages must default to English unless the project strictly uses Chinese.
  * Keep documentation (`agents.md`, `README.md`) in sync when architecture or interfaces change.

* **Delivery Self-Test**:
  * Test execution, inspect outputs, and check boundary conditions before declaring task completion.

---

## 5. Process Governance (Codex Workflow)

### Execution Defaults
* **Decouple Local Commit from Remote Push (Anti-Drift Rule)**: Default to **local commit on the active task branch** once the deterministic test oracle and independent H3 verifier PASS (100% reversible locally; prevents uncommitted WIP pileup, `unattributed` bloat, and stash data loss). **NEVER run `git push` without explicit human confirmation** (see §2).
* For new tasks in a clean repo, create a task branch or external worktree (`../wt-<task_id>`) before committing unless instructed otherwise.
* **Plan Mode Triggers**: For simple tasks, execute directly. For tasks involving multi-file edits (≥ 3 files), architecture decisions, or unknown root causes, activate **Plan Mode** first.

### Required Flow For Code Tasks
* **Read Project Plan**: Read `PROJECT_PLAN.md` if present before major edits.
* **Read Task Plan**: Read active plans in `plans/<task>/plan.md` and `pdca.md`.
* **Triage Logging**: Record triage parameters: `mode` (TDD/Debug/Feature), `level` (Simple/Complex), `must_test`/`optional_test`, `change_boundary`, and `risks_and_assumptions`.

### Complex Task Management
A task is **Complex** if it spans >2 dependent steps, >1 file change, multi-iteration debugging, or multi-session resumption.
For Complex tasks, maintain:
* `PROJECT_PLAN.md`
* `plans/<task>/plan.md` (Design & Execution Plan)
* `plans/<task>/pdca.md` (PDCA Loop Log)
* `plans/<task>/handoff.md` (Task Handoff state)

### Task Loop Closure
Before claiming completion:
1. Update active `plan.md` with verification evidence.
2. Update `handoff.md` with exact next step or final state.
3. Update `PROJECT_PLAN.md` if phase status changed.
4. Update `README.md` if interface/responsibility changed.

---

## 6. Failure Escalation & PUA Rules

`pua` is an escalation layer, not the baseline. Limit self-debugging to **2-3 iterations** using first-principles reasoning before escalating.

Invoke `pua` and switch to a high-agency debugging loop when:
1. The same command or test path fails twice.
2. You are making small, repetitive tweaks without changing the underlying hypothesis.
3. You are tempted to report "done" or "cannot solve" without fresh test evidence.
4. The user explicitly requests a stronger effort level.

Under PUA escalation:
* Inspect error signals and logs directly (avoid summaries).
* Audit assumptions about state, imports, and variables.
* Implement a materially different debugging strategy (e.g., logging states, reading library internals).
* If still blocked after self-debugging, return to the user with exact findings, log evidence, and tested hypotheses.

---

## 7. Continuous Learning & Graph Governance (Dual-Loop Architecture)

### Post-Task Outer Learning Loop
Every agent task must close both the Execution Inner Loop (`Task -> Plan -> Code -> Verify`) and the Post-Task Outer Learning Loop (`Reflect -> Extract -> Persist`):
1. **Trigger Points**: Executed after resolving a complex debug task, refactoring a legacy component, encountering a recurring pitfall, or when the user invokes `/learn`.
2. **Post-Mortem Extraction**: Extract non-obvious project pitfalls, subtle edge cases, or mandatory design constraints discovered during execution.
3. **Layered Experience Persistence**:
   * **Project Knowledge Base**: Append newly discovered project-specific pitfalls, anti-patterns, and idioms to `AGENTS.md` or `MEMORY.md` in the project root.
   * **Architecture Decision Graph**: Record architectural trade-offs, module constraints, or structural decisions using MCP `manage_adr` or project ADR records.
   * **Residual Stream Ledger**: Record unclosed cross-session issues or open tech debt in `docs/ops/residual-ledger.md` or `plans/<task>/pdca.md`.

### Pre-Flight Graph & Memory Inquiry
Before making edits to core modules or non-trivial components:
1. **Inspect Memory Stack**: Read `AGENTS.md` / `MEMORY.md` at project root to check for known anti-patterns or architectural rules.
2. **Query Decision Graph**: Inquire via MCP `manage_adr` or inspect existing ADRs for design constraints governing the targeted module.
3. **Trace Dependencies**: Combine code topology (`search_graph`, `trace_path`) with experience nodes to ensure edits do not violate historical architectural invariants.

### Anti-Recurrence & Entropy Control Protocol
1. **Anti-Recurrence**: If the same class of error or architectural mistake recurs twice in a project:
   * The agent MUST add an explicit **Anti-Pattern entry** (`[BAD]` vs `[GOOD]` with root cause explanation) into `AGENTS.md`.
   * Future agents MUST check this entry during triage before attempting code modifications.
2. **Low-Entropy Rule Hygiene**:
   * Keep `AGENTS.md` dense and concise ($\le 100$ lines). Store only project-specific architectural invariants and recurring pitfalls; NEVER record generic language/library syntax or one-off typos.
   * Move resolved or obsolete rules older than 30 days into `.codebase/archived-learnings.md` during task loop closure. Never silently delete active rules without user confirmation.
3. **Agent-Led Frictionless Hook**:
   * When modifying `Layer_0_Principles/`, `README.md`, or core vault MOCs, the agent MUST automatically append a revision entry to `Layer_0_Principles/00-Vault-ADR-Ledger.md` and use the `[ADR-V-XXX]` commit prefix, ensuring zero-friction, automated architectural traceability.

---

## 8. Token Savings & Command Execution (RTK & Brevity)

* **RTK Command Interception**:
  * All shell commands are automatically proxied via `rtk` (e.g. `git status` -> `rtk git status`).
  * If executing manual commands in a tool without automatic hook configuration, always prefix shell commands with `rtk`.
* **Brevity Controls**:
  * Always be brief, clear, and direct. Avoid conversational filler.
  * Use **Caveman Mode** (via `/caveman` or custom prompt instructions) if token conservation is critical.

---

## 9. Multi-Agent Isolation (Parallel Work)

When more than one agent works in the same repository: **code may run in parallel, the ledger may not.** This section is the authority for that boundary.

### 9.1 Five questions every parallel task must answer

| # | Question | Rule |
| :--- | :--- | :--- |
| 1 | **Where does the lane live?** | `<repo>/../wt-<task_id>` — **outside** the repository. Never inside: placing it in-tree fires R14 (undeclared changes), R7 (file count) and R8 (`.git/**` redline) at once. |
| 2 | **Who may open one?** | Only a project with (a) a single-command test oracle returning `exit 0/1` and (b) a clean working tree. **No oracle → no second lane.** |
| 3 | **Who resolves conflicts?** | The worker rebases inside its own lane. `main` accepts `--ff-only` merges only. The lead never edits business code on the main branch. |
| 4 | **When is a lane reclaimed?** | Right after merge: `git worktree remove <path>` && `git worktree prune`. Flag lanes idle > 7 days; report `prunable` entries instead of ignoring them. |
| 5 | **Who writes the ledger?** | **Main working tree only, single writer, one record at a time.** Lanes write their own `handoff.md` and nothing else. |

### 9.2 Hard prohibitions

- **Never write the Loop ledger from a lane.** `loop-record.mjs` binds `seq` to file position, derives `prev_ledger_sha256` from the entire prefix, and does an unlocked read-modify-write. Parallel writes silently lose records and `check` cannot detect it.
- **Never use `--no-anchor`.** It is a trust downgrade (exit 2 + a permanent UNTRUSTED record), and because `write` is append-then-check while R14 inspects only the last record, it silently blocks *every other agent in that repo* from declaring completion. If a downgrade is truly unavoidable, the main-tree writer records it and immediately appends a normal record.
- **Never hand-fill a lane with the ledger trio** (`STATE.md` / `loop-run-log.md` / `gate.yaml`) to make `write` run. Copying forks the hash chain; `git add` makes an append-only ledger revertible by `checkout` / `merge`. Both defeat the purpose.

### 9.3 Dependency hydration (mandatory)

A worktree checks out tracked files only — no `.venv`, no `node_modules`, no untracked `.env`. Symlink before running anything:

```bash
git worktree add ../wt-<task_id> -b feat/<task_id>
ln -s "$PWD/.venv"        ../wt-<task_id>/.venv          # Python
ln -s "$PWD/node_modules" ../wt-<task_id>/node_modules   # Node
```

Skipping this is the most common reason "the lane cannot even run the tests".

### 9.4 Before declaring a parallel task done

1. `git worktree list` — no `prunable` leftovers.
2. `git status --porcelain -uall` in the main tree — clean, or every dirty path explicitly classified.
3. Exactly one new ledger record, written from the main tree; if any changed path is outside the repo root, it must carry `target_baseline` (R12).

### 9.5 JIT Dispatch Contract for Coding Agents (编码与交接硬契约)

When dispatching coding tasks to external lanes (e.g. `cbc-run`, `claude`, `codex` in `../wt-<task_id>`), the dispatcher (Hermes/Lead) MUST append the following 5-line contract verbatim at the end of the prompt payload to exploit recency bias and enforce strict engineering hygiene without bloating static configs:

```text
【编码与交接硬契约（源自 GOVERNANCE.md，与 WorkBuddy/pstack 内核联动）】
1. 地盘与最小化：严守声明的 paths 地盘；只做被要求的事，严禁顺手重构或拆分地盘外/未授权的存量函数。
2. 结构与禁废话注释：先定数据结构使非法状态不可表达；核心计算写成纯函数，I/O 留置边界；严禁解释性废话注释（/no-comments），凡"请勿删除"约束须转为单测/类型/Lint。
3. 可证伪测试与证据包 (Review Proof, Not Code)：修 Bug 须先复现见红再改；测试必须具备可证伪性；UI/产线变更须附 Playwright/截图或 /ketchup-video 字幕录像，功能变更同步更新 features/*.md。
4. 复杂度棘轮与实跑对抗：新增函数圈复杂度 CC < 10，修改存量函数 ΔCC <= 0；T1/T2 交卷须经独立 Checker (opc-review 或 /interrogate) 实跑证伪，严禁 hy3 承担编码角色 (REJ-MODEL-01)。
5. 撞墙升级与人话翻译：自查 2-3 轮仍卡住或命中 T2 人工门禁即停；严禁向人类抛裸 diff，须在交接报告【未决问题】中翻译为「业务影响 + 选项 A/B + 推荐项 + 回滚成本」。
```

---

## 10. Multi-Model Collaborative Base & Deterministic Governance (多模型协同基座与确定性治理)

Following the 2026-11-06 empirical validation (Argon 4 & Maker ≠ Checker loop audit), all developer agents and orchestrators MUST comply with the following four base governance rules:

### 10.1 异构制衡与 HOLD 熔断铁律 (Heterogeneous Maker ≠ Checker Veto)
* **适用场景**：任何涉及核心计算公式、风控边界、持久化 Schema 变更或跨模块架构演进的任务。
* **硬红线约束**：
  1. **禁止自编自审**：提案方与编码方（Maker）严禁自审结项，必须由独立异构审查模型（Checker）执行对抗式证伪。
  2. **HOLD 物理挂起**：一旦 Checker 签发 `HOLD` 裁决，编排中枢必须立即熔断下游编码派单，直至修正方案写入 ADR 定桩并获 `PASS` 签发。

### 10.2 非确定性 AI 推理与确定性引擎的快照隔离律 (Snapshot Airgap Law)
* **适用场景**：将 LLM 研判、非结构化文本解析或外部动态信号接入核心计算链（`rules/`）与执行链（`portfolio/`）的所有场景。
* **硬红线约束**：
  1. **同步运行期零外部依赖**：核心同步计算与交易路径严禁直接调用 LLM 或依赖网络 I/O（必须 100% 离线确定性通过单测）。
  2. **异步编译与原子快照**：AI 产出必须在异步期坍缩为强类型、带数值钳制与**受控枚举字典（Controlled Enum，严禁自由文本 Tag 作为聚合 Key 导致分桶逃逸）**的本地快照（经 FileLock 原子持久化）。
  3. **三态门控防冷启动死锁**：数据缺失时必须进入 `UNASSESSED -> PROBATION`（窄沙盒试探上限，多余权重沉淀为缓冲）状态机，严禁二元裸奔（Fail-open）或全量熔断（Fail-closed）。

### 10.3 双环测试分流门禁 (Inner/Outer Loop Test Split)
* **适用场景**：编码智能体日常迭代微循环（Inner Loop）与任务单关闭归档（Outer Loop）。
* **硬红线约束**：
  1. **内环定向极速反馈**：编码微循环内禁止反复运行全量测试套件（避免近 1 分钟长等待拖垮吞吐或诱发超时），必须仅针对变更模块执行定向单测与依赖静态检查（耗时预算 < 3s）。
  2. **外环唯一全量回归**：全仓 `--offline` 全量测试仅在结项封存前（Outer Loop）强制跑一次，凭物理退出码（Exit Code 0）与单测计数严格递增放行。

### 10.4 权威逻辑寻址与原子封存契约 (Canonical Path & Atomic Seal)
* **适用场景**：跨项目仓库、治理蓝图与知识库的多仓文件读写及任务收尾归档。
* **硬红线约束**：
  1. **禁止凭记忆硬编码路径**：跨仓派单必须通过工作区注册表或权威逻辑前缀解析并前置校验文件真实存在（`stat`），根绝路径拼写漂移引发的 `[FILE NOT FOUND]`。
  2. **收尾事务原子化**：结项归档（代码单测校验 + Review 报告落盘 + Vault ADR 账本时间戳同步）必须由单一幂等脚本或原子流水线单步闭环，严禁留存跨仓台账时间漂移与半提交（Partial Commit）隐患。

### 10.5 证据驱动质量门与 `pstack` 技能联动 (Proof-Driven Coding Gate & `pstack` Integration)
* **来源与挂载**：承接 Lauren Tan (`@poteto`) *"All Code Is Slop (Except Mine)"* 与开源库 `https://github.com/backnotprop/pstack` (`HEAD 74bcc61bd216`)，本机固定挂载于 `~/.agents/vendor/pstack`，57 项技能软链于 `~/.agents/skills/`，OPC 角色模型梯队由 `agent-matrix/scripts/apply-routing-mode.py` 自动同步至 `~/.agents/pstack-models.md`。
* **硬红线约束**：
  1. **决策门与代码门分离 (Review Proof, Not Code)**：人类仅在决策门（Decision Gate）审阅业务方向与「选项 A/B + 推荐项 + 回滚成本」；代码门（Code Gate）由异构 Checker（`antigravity/gemini-4-argon` / `gemini-4-hydrogen` / `claude-sonnet-5-5`）基于真实运行证据（Oracle 退出码、`/interrogate` 实跑复现、Playwright/CDP 截图或 `/ketchup-video` 字幕 MP4）闭环，严禁向人类倾倒未翻译的千行裸 diff。
  2. **五大核心原语按需调用**：
     - `/create-verification-skill` & `/maintain-verification-skill`：访谈代码库生成 `features/*.md` 功能地图与端到端自证脚本；
     - `/interrogate`：在独立工作树派生多模型红队实跑证伪（无实跑复现命令的评论一律丢弃）；
     - `/ketchup-video` & `/visual-parity`：生成带底部烧录短字幕的无声横屏 MP4 走查录像或像素级 UI 比对；
     - `/no-comments` (`comment-sicko`) & `/unslop`：清除解释性废话注释，将约束性注释转化为单测/类型/Lint；
     - `/statechart`：对核心状态机编译 TLA+ -> Mermaid 状态图并标注非法路径。
  3. **OPC 三支柱模型分配铁律**：严格遵循 `~/.agents/pstack-models.md` 与 `agent-matrix/configs/routing-policy.yaml`（支柱一：AA Top-30 能力准入，永禁 `hy3` 承担编码角色 `REJ-MODEL-01`；支柱二：7d 临期包与免费达标池优先；支柱三：忙时〔工作日 09:00–12:00、14:00–18:00 CST〕优先 `glm-5.3-flash`/`mimo-v2.6-pro`，闲时优先 `deepseek-v4.1-flash`，`hy4free` 不入忙闲梯队；限时免费 `hy4flash-free` 至 `2026-11-30` 到期自动退出）。

### 10.6 证据三层口径与失败五类分流 (Evidence Layering & Failure Classification)
* **来源**：2026-11-24 双向基座合流（吸收自 `D:\variational-v1\AGENTS.md` §20.7–§20.8）。
* **硬红线约束**：
  1. **证据三层声明，禁止跨层夸大**：任何「不变量/契约已验证」结论必须明确标注所属层——① **Model / invariant**（离线单测与性质测试成立）；② **Production semantics equivalence**（生产代码与模型在同状态下语义等价）；③ **Runtime evidence**（真实运行进程的埋点/账本实证）。严禁仅凭离线单测宣称「系统级已生效」。
  2. **失败先五类分流，再动生产代码**：测试或探针变红时，禁止条件反射式修改被测生产代码；必须先归类为 `production defect` / `model defect` / `test expectation defect` / `environment defect` / `evidence gap`，**仅 `production defect` 允许修改运行时生产代码**，其余按对应层修模型/断言/环境或登记债务。

### 10.7 结论可信度的三条共享层硬约束 (Trustworthy-Claim Rules, 2026-12-02)

* **来源**：单项目实测（一周真实调度，9 类坑，见 agent-matrix `docs/ops/residual-events.jsonl`）经本地 Antigravity 对抗式评审后提升为跨项目共享层。
* **为什么在全局层**：三条都满足「角色普适 + 零仓内工具依赖 + 单次 Turn 内即可判定」，任何项目、任何 harness、写代码或写文档都适用。依赖具体脚本/Schema/调度拓扑的内容留在项目层。
* **硬红线**：
  1. **状态与地盘真值**：文本结论必须与机器可读状态同构（退出码 / 状态字段 / 失败标记），**禁止正文报错而返回 `exit 0`**；写操作与 `git commit` 严守被分配的独立工作树或任务分支，**严禁在主检出（`main`/`master`）直接提交未经独立复核的变更**。三条中此条优先级最高：它一旦失守，下面两条根本不会被正确触发。
  2. **守卫必须可被反例证伪**：凡新增/修改守卫、分支、异常兜底，必须同时给出「移除该守卫即转红」的测试或复现命令。恒绿的测试与无法被反例证伪的守卫**视同不存在**，不得作为完成证据。
  3. **非实现者复现才算验证**：「已验证」仅指非实现者在隔离环境复现正例通过、且反例/变异曾转红。实现者自跑全绿一律记为 `自测通过（未验证 / verified_by=self）`，**处于 self 状态的工作严禁推进至任务终态（COMPLETED / 合入主干）**，必须停在待复核态，并在交接处给出非实现者可单命令执行的正/反例复现入口。
* **不该进全局层的**（易被误升）：监视器爆炸半径、守护进程解释器寻址、长任务强杀超时、状态文件并发锁、子进程日志截断——执行主体是宿主程序而非模型，写进提示词只在每次会话消耗常驻预算，对 cron 裸跑的脚本零约束力；它们属于代码与安装器契约。

---

---

<!-- codebase-memory-mcp:start -->
# Codebase Knowledge Graph (codebase-memory-mcp)

This project uses codebase-memory-mcp to maintain a knowledge graph of the codebase.
ALWAYS prefer MCP graph tools over grep/glob/file-search for code discovery.

## Priority Order
1. `search_graph` — find functions, classes, routes, variables by pattern
2. `trace_path` — trace who calls a function or what it calls
3. `get_code_snippet` — read specific function/class source code
4. `query_graph` — run Cypher queries for complex patterns
5. `get_architecture` — high-level project summary

## When to fall back to grep/glob
- Searching for string literals, error messages, config values
- Searching non-code files (Dockerfiles, shell scripts, configs)
- When MCP tools return insufficient results

## Examples
- Find a handler: `search_graph(name_pattern=".*OrderHandler.*")`
- Who calls it: `trace_path(function_name="OrderHandler", direction="inbound")`
- Read source: `get_code_snippet(qualified_name="pkg/orders.OrderHandler")`
<!-- codebase-memory-mcp:end -->
