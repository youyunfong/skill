# skill

Agent skills 仓库：存放供 AI coding agent（ZCode / Claude Code 等）使用的 skill。

## 仓库结构

```
skill/
├── README.md
├── self-made/    # 我自己编写的 skill
└── collected/    # 从网络上收集的第三方 skill
```

每个 skill 一个目录，目录内以 `SKILL.md` 为入口（含 frontmatter 的 name / description）。

## 来源索引

| skill | 分类 | 来源 |
|---|---|---|
| dev-onboarding | self-made | 本机编写（~/.zcode/skills/dev-onboarding） |
| youyunfong | self-made | 本机编写（~/.zcode/skills/youyunfong）；开发闭环主流程入口（接手→实现→自验→业务验收） |
| issue-loop | self-made | 本机编写（~/.zcode/skills/issue-loop）；GitHub issue 联动，兼容旧 GitLab 仓库 |
| model-worker-router | self-made | 本机编写（~/.zcode/skills/model-worker-router）；按模型派 worker 子 agent |
| brainstorming | collected | Matt Pocock 的 engineering skills 技能包 |

### youyunfong 依赖

- 头脑风暴环节用 `collected/brainstorming`
- GUI 自验走查依赖 ZCode 官方 browser-use 插件的 `web-gui-tester`（不在本仓库）
- `issue-loop` 需要 `gh` 已登录；旧 GitLab 仓库用 `glab`

## 约定

- 自己写的放 `self-made/`，收集来的放 `collected/`，来源或作者在 skill 目录里的说明或 frontmatter 中注明。
- 收集的 skill 使用前先读一遍内容，确认没有破坏性指令再用。
- skill 的编写规范参考：https://code.claude.com/docs/en/skills
