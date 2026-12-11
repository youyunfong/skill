---
name: issue-loop
description: GitHub issue 联动闭环（仓库仍在 GitLab 时自动走 glab 等价命令）。任务卡缺 issue 编号时弹窗询问是否在远端仓库建 issue（gh 创建）；任务收工时自动把"改了什么/证据/没跑什么"评论回写 issue。
---

# GitHub Issue 联动

任务卡的 issue 从哪来、改完往哪去。与 youyunfong 主流程配合：主流程里一个需求一个 issue，在定需求的时候建或追加；本 skill 负责建和回写。

## 前置检查

- 仓库是 Git 仓库且有远端：`git remote -v`。不是 Git 仓库或无远端 → 不建 issue，任务卡 issue 栏写"无远端"，跳过本 skill。
- 按远端 host 选工具（`git remote get-url origin` 看域名）：
  - **GitHub**（github.com 或 GitHub Enterprise）：用 `gh`。未安装 → 告诉用户安装（`winget install GitHub.cli` / `brew install gh`，或 https://cli.github.com）；未登录 → 告诉用户 `gh auth login`（Enterprise 加 `--hostname <host>`），本次先跳过，不阻塞开发。
  - **旧 GitLab 仓库**：用 `glab`，命令见文末「GitLab 兼容」一节。

## 建 issue（何时弹窗）

**只有一种情况弹窗**：要写任务卡了，但用户没给 issue 编号，且任务卡里也没有（同一个需求的后续每一圈并入同一个 issue，只有不同的需求才新建，先问是不是并入已有 issue）。

弹窗选项（AskUserQuestion）：

1. **新建 issue**（默认推荐）— 按下面的标题和正文要求建，返回编号写进任务卡
2. **并入已有 issue** — 用户给编号
3. **本次不建** — 纯本地实验/草稿，任务卡标记"无 issue（用户确认）"

**不弹窗的情况**：用户已给编号；会话里同一任务卡已问过；纯咨询/设计讨论不动代码。

新建命令（标题一句话说清改什么；正文写背景、这次的范围、不做什么、验收标准；在仓库目录内 `--repo` 可省略，gh 按远端推断）：

```bash
gh issue create --repo <owner/repo> --title "<类型>: <一句话>" --body "<背景/范围/不做什么/验收标准>"
```

创建成功后：把 issue 编号和链接写进任务卡顶部，再开始改代码。

## 收工回评论（自动，不再询问）

任务卡带 issue 编号且改动完成（验证门禁通过，或明确失败告终）时，**必须**把结果评论回 issue，评论完才算任务完成。这是铁律，不是可选项。

评论格式（从 worker 压缩报告或主会话改动摘要提炼）：

```md
## 完成情况
- 改了什么：<文件列表 + 一句话>

## 证据
- 验证命令与输出摘要：<命令 + 关键输出行>

## 未覆盖 / 遗留
- 没跑什么：<如实写，没有写"无">
- 范围外发现：<编号列出，没有写"无">
```

回写命令：

```bash
gh issue comment <issue编号> --repo <owner/repo> --body "<上述内容>"
```

失败处理：评论失败（网络/权限）→ 重试一次；仍失败 → 告知用户手动回写，不静默吞掉。

## GitLab 兼容（旧仓库还没迁移时）

远端不在 GitHub 的仓库照常走本流程，命令一一对应：

| 用途 | gh（GitHub） | glab（GitLab） |
|---|---|---|
| 登录检查 | `gh auth status` | `glab auth status` |
| 登录 | `gh auth login` | `glab auth login --hostname <host>` |
| 建 issue | `gh issue create --title ... --body ...` | `glab issue create --title ... --description ...` |
| 回评论 | `gh issue comment <编号> --body ...` | `glab issue note <编号> --message ...` |

## 边界

- 只评论，不改 issue 状态（关闭/打标签由用户决定，除非用户明说）。
- 一个 issue 多次任务 → 多条评论，按时间追加，不编辑旧评论。
- 敏感信息（密钥、内部 IP）不进 issue 评论。
- commit / PR 描述里带 `Closes #<编号>` 之类的由 youyunfong 主流程决定，本 skill 只管评论。
