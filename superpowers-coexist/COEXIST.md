# 与 Superpowers 共存配置清单

目标：在已装 Superpowers（v5.x，obra 原版或 pcvelz 的 Claude Code 扩展版）的前提下，
**只保留 Other-Model 真正补缺口的部分，关掉重叠流程**，避免两套方法论互相打架、重复审查、
膨胀上下文。

## 一、重叠分析（先看清谁覆盖谁）

| Other-Model 部件 | Superpowers 对应 | 结论 |
|---|---|---|
| 核心「证据优于自评」原则 | 整体哲学 *Evidence over claims*；`using-superpowers`；「每个任务前先查相关 skill」 | 哲学重叠，但 **Tier 分级是 SP 没有的** |
| `planning.md`（计划/意图） | `brainstorming` + `writing-plans` | **重叠 → 交给 SP** |
| `parallel-agents.md`（并行协作） | `dispatching-parallel-agents` + `using-git-worktrees` | **重叠 → 交给 SP** |
| `other-model-review`（多视角审查） | `requesting-code-review` + `subagent-driven-development` 两段式审查 | **强重叠 → 交给 SP**；仅高风险时用本套深度清单补充 |
| `other-model-verify`（运行验证） | `verification-before-completion` + `test-driven-development` +（fork）pre-commit 任务门 | **强重叠 → 交给 SP** |
| `risk-rollback.md`（风险/影响面/回滚/Go-No-Go） | —（SP 没有专门的风险回滚 skill） | **缺口 → 保留，这是主要价值** |
| Tier 1/2/3 自分级节流 | —（SP 倾向对所有任务强制完整流程） | **缺口 → 保留** |

一句话：**SP 负责「怎么做」（流程编排、TDD、并行、审查、收尾验证）；Other-Model 共存版只补
两件 SP 缺的事——分级节流 + 风险/回滚/Go-No-Go，外加高风险时的一份多视角深度审查清单。**

## 二、怎么装（共存版）

### 1. 装 Superpowers
```bash
# Claude Code 扩展版（带原生任务管理 / pre-commit 任务门，推荐）
/plugin marketplace add pcvelz/superpowers
/plugin install superpowers-extended-cc@superpowers-extended-cc-marketplace

# 或 obra 原版（跨 Claude Code / Codex / Gemini / Cursor / OpenCode）
/plugin marketplace add obra/superpowers-marketplace
/plugin install superpowers@superpowers-marketplace
```

### 2. 只装 Other-Model 的缺口部分
```bash
cd other-model-skills
bash superpowers-coexist/install-coexist.sh        # 用户级 ~/.claude/skills/
# 项目级： bash superpowers-coexist/install-coexist.sh --project
```
这个脚本只装精简版 `other-model`（分级门 + risk-rollback + 深度审查清单），并**自动删掉**
独立的 `other-model-review` / `other-model-verify`（功能 SP 已覆盖）。

> 不想用脚本就手动：把 `superpowers-coexist/skills/other-model/` 拷到 `~/.claude/skills/`，
> 并删掉 `~/.claude/skills/other-model-review`、`~/.claude/skills/other-model-verify`。

## 三、要关掉/避免的重叠流程

1. **不要再用 `other-model-review` / `other-model-verify` 当独立门禁**。
   它们和 SP 的 `requesting-code-review`、`verification-before-completion` 抢同一个收尾环节，
   会出现「审两遍、验两遍」。共存安装脚本已删除它们。

2. **不要用 `other-model/references/planning.md` 和 `parallel-agents.md` 这条路由**。
   共存版核心 SKILL.md 已把这两阶段指向 SP 的 `brainstorming`/`writing-plans` 和
   `dispatching-parallel-agents`/`using-git-worktrees`，不会再走自己那套。

3. **关掉 Claude Code 的自动 Plan 模式**（SP 官方要求，否则会和它的结构化计划冲突）。
   在 `.claude/settings.json` 加 `{ "permissions": { "deny": ["EnterPlanMode"] } }`。

### 一键写好这些配置（推荐）

不用手动拼 JSON。`config/apply-config.sh` 会**自动探测本机真实钩子路径、备份后幂等合并**进
你已有的 settings（已测：保留原有键、重复运行不重复添加、找不到 SP 钩子时只写 permissions 并降级）：
```bash
bash superpowers-coexist/config/apply-config.sh           # 用户级 ~/.claude/
# 项目级： bash superpowers-coexist/config/apply-config.sh --project
```
它会做两件事：① `settings.json` 里把 `EnterPlanMode` 加入 `permissions.deny`；
② `settings.local.json` 里加上下面第四节的两个 SP 钩子（路径自动解析）。

想手动贴的话，`config/settings.json` 和 `config/settings.local.json` 是两份完整样例
（钩子用的是 pcvelz 扩展版默认路径，若你的 marketplace 目录名不同，用上面的脚本自动解析更稳）。

## 四、可选：开启 Superpowers 的「证据门」钩子（替代 om-verify）

pcvelz 扩展版提供两个可选钩子，正好替代 Other-Model 的验证门。放进
`.claude/settings.local.json`（路径以你本机 marketplace 安装目录为准，下面是默认示例）：

**A. 提交前任务门**（任务未完成时阻止 `git commit`）
```json
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Bash",
        "hooks": [{ "type": "command",
          "command": "bash ~/.claude/plugins/marketplaces/superpowers-extended-cc-marketplace/hooks/examples/pre-commit-check-tasks.sh" }] }
    ]
  }
}
```

**B. 阻止「上下文满了/下次再说」的收尾搪塞**（真实上下文用量 <50% 时拦截）
```json
{
  "hooks": {
    "Stop": [
      { "matcher": "",
        "hooks": [{ "type": "command",
          "command": "bash ~/.claude/plugins/marketplaces/superpowers-extended-cc-marketplace/hooks/examples/stop-deflection-guard.sh" }] }
    ]
  }
}
```
> 两个钩子都 fail-open（出错不阻断），并各有环境变量开关可临时绕过。具体看对应脚本头部说明。
> 装了这两个钩子，就**不需要**再用 Other-Model 的验证门了——SP 这边更硬（直接拦 commit/stop）。

## 五、共存后的实际用法

- **日常小改动（Tier 1）**：让 SP 正常跑；Other-Model 只负责判级，不额外加戏。
- **普通功能（Tier 2）**：SP 全流程（brainstorm → plan → TDD → review → verify）。
  Other-Model 基本不介入。
- **高风险（Tier 3：重构 / 上线 / auth / payment / DB 迁移 / 多 Agent 合并）**：
  SP 跑完审查与验证后，**额外**用 Other-Model 做两件事——
  ① `references/review-checklist.md` 的安全/性能/回归/可测性深度过一遍；
  ② `references/risk-rollback.md` 的失败场景 / 影响面 / 回滚 / Go-No-Go。
  常用提示词：
  > 「这是上线改动，SP 审查已过。再用 om 的 risk-rollback 出失败场景、影响面、回滚方案和 Go/No-Go。」

## 六、不装 Superpowers 时

直接用根目录的独立三件套（`bash install.sh`），它本身已自带分级节流、审查、验证（含
`detect-stack.sh`）和风险回滚，是自洽的。共存版只是为了不和 SP 重复。
