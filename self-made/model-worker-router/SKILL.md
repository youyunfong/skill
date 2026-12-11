---
name: model-worker-router
description: 按模型派活给 worker 子 agent。用户点名模型（"用 kimi 干"/"派 deepseek"）、要求派子 AI/弹窗选模型、或要求扫描/列出可用模型 worker 时使用。扫描 ~/.zcode/agents/ 下的 *-worker.md，精确或模糊匹配模型名；模型有 API 但缺 worker 文件时按标准模板补建（模型: 档位对照表内置），并提示重启生效；无匹配时弹窗让用户选。
---

# 模型 Worker 路由

把"用某个模型执行开发任务"路由到对应的 worker 子 agent。worker 是绑定单一模型的 agent 定义文件（`~/.zcode/agents/<name>-worker.md`），本 skill 负责选对 worker、写好任务卡、必要时补建缺失的 worker。

## 派活总规则（先读这个）

用户没说要用子 AI 时，**不要派**——任务由主会话直接做（youyunfong 主流程）。只有以下三种情况进入路由：

| 用户说了什么 | 路由行为 |
|---|---|
| 明确点名模型（"用 deepseek 干"/"派 glm-flash"） | 直接匹配对应 worker 派发，不弹窗 |
| 只说派子 AI，没说哪个（"让子 AI 干"/"派个 worker"） | AskUserQuestion 弹窗列出 worker 池（模型名 + 定位标签）让用户选 |
| 模型名匹配不到任何 worker | 先 curl 服务商 /v1/models 确认模型是否存在 → 存在则按第 3 步补建 → 不存在则弹窗（换模型/放弃） |

## 执行流程

### 第 1 步：确定目标模型

按用户输入判断：

- **点名了模型**（如"用 kimi"、"派 glm-flash"、"MiniMax 跑一下"）→ 进入第 2 步匹配
- **说派子 AI 但没点名** → 弹窗列出现有 worker（含各自模型与定位标签）让用户选，不要猜

### 第 2 步：扫描与匹配 worker

读 `~/.zcode/agents/` 下所有 `*-worker.md` 的 frontmatter（`model:`、`thoughtLevel:`），建映射表。

匹配规则（按序尝试）：

1. **精确匹配**：用户说的模型名 == worker 的模型 ID（忽略大小写、忽略 `-for-coding` 后缀）
2. **子串/前缀匹配**：如"kimi"匹配 `kimi-k3-for-coding`；"deepseek-pro" 匹配 `deepseek-v4-pro-for-coding`
3. **多候选时**：AskUserQuestion 列出候选让用户选
4. **零匹配时**：curl 服务商 `/v1/models`（鉴权信息在 `~/.zcode/v2/provider_config.json`）确认模型是否存在：
   - 存在 → 进入第 3 步补建 worker
   - 不存在 → AskUserQuestion：换模型 / 放弃

### 第 3 步：补建缺失的 worker（仅当模型存在但无 worker 文件）

用标准模板建 `~/.zcode/agents/<模型简称>-worker.md`。**档位必须按下表选**（ZCode 内置规则，非法档位会拒绝启动）：

| 模型（正则） | 合法 thoughtLevel |
|---|---|
| `deepseek-v4[.-]1-flash` / `deepseek-v4-flash` / `deepseek-v4-pro` / `deepseek-flash` | disabled, low, high, max |
| `glm-5.3`（含 flash） | low, high, max |
| `kimi-k3` / `k3` | low, high, max |
| `kimi-k2.7` | enabled |
| `qwen3.8-max/flash` | low, medium, xhigh |
| `MiniMax-*` 及其他未列出模型 | enabled（走兜底规则 disabled/enabled） |

新建后**必须告诉用户：重启 ZCode 后 worker 才会加载**，本轮先用最接近的现有 worker 顶替或等待重启。

### 第 4 步：写任务卡并派发

用 Agent 工具派发，`subagent_type` = 选定的 worker。任务卡模板：

```
仓库：<绝对路径>（分支/HEAD）
任务：<具体改动范围，逐文件列>
约束：<冻结项、风格要求>
验证：<命令，如 npm test / build>
```

冻结项冲突、验证失败时 worker 会停下回报，主会话据其压缩报告决定下一步。

## 当前已验证 worker 池（2026-11-25 更新）

| worker | 模型 | 档位 | 定位 |
|---|---|---|---|
| deepseek-worker | deepseek-v4.1-flash | high | 通用 |

其余 worker（glm-worker、deepseek-pro-worker、glm-flash-worker、minimax-worker 等）已停用，移到 `~/.zcode/agents-disabled/`；需要时挪回 `~/.zcode/agents/` 重启生效，或按第 3 步补建。

以 `~/.zcode/agents/` 下实际存在的 `*-worker.md` 为准，扫描结果与本表不一致时以扫描为准。

已知服务商侧不可用（通道缺失，勿派）：kimi-k3-for-coding、qwen3.8-max-for-coding、deepseek-v4-flash-for-coding（anthropic 通道超时）。服务商恢复后可重试。
