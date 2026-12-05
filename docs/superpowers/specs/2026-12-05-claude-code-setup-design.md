# Claude Code 一键安装支持设计文档

日期：2026-12-05

项目路径：`D:\programming\Open Source-programming\codex-or-claude-setup-scripts`

状态：文件夹整理已执行，待评审

## 1. 背景与目标

现有项目是 Codex  CLI 的一键配置脚本集合。现在需要在不影响 Codex 脚本的前提下，增加 Claude Code 的一键安装命令，使最终用户仍只需执行一条 `irm ... | iex` 或 `curl ... | bash` 命令，安装器自动完成 Claude Code 配置，无需手工编辑 `~/.claude/settings.json`。

本次范围只处理 CLI 安装脚本。GUI 程序及其内嵌脚本不动。

## 2. 范围

### 2.1 支持目标

- Codex 现有脚本保留原文件名与逻辑，只移动到新子目录，避免 CLI 脚本全部平铺在根目录。
- 新增 Claude Code 安装脚本，覆盖现有 Provider 中已有官方 Claude Code / Anthropic 兼容接口的平台。
- 新增自定义 Anthropic 兼容 Provider 的 Claude Code 配置。
- xAI 与 Meta Model API 暂不支持 Claude Code；保留其 Codex 脚本，不生成 Claude 脚本。
- 模型列表在实现时从对应平台的现有 Codex 脚本中复制：Linux 读取 `Linux/.../MODELS_LIST`，Windows 读取 `Windows/.../ModelCatalog`。Claude 脚本运行时不依赖 Codex 脚本文件，也不采用官方文档中的示例模型。

### 2.2 不支持内容

- 不修改 GUI 代码、GUI 资源、GUI 内嵌脚本。
- 不改动现有 Codex 脚本的安装逻辑。
- 不删除当前工作区中已有的未提交修改。
- 不把 xAI / Meta 的 OpenAI 兼容接口伪装成 Claude Code 可用接口。

## 3. Provider 接入资料

以下 Base URL 与密钥环境变量来自各平台官方 Claude Code / Anthropic 兼容文档。模型列表一律以现有脚本中的列表为准。

| Provider ID | Claude Base URL | 密钥环境变量 | 模型列表来源 |
| --- | --- | --- | --- |
| `deepseek` | `https://api.deepseek.com/anthropic` | `DEEPSEEK_API_KEY` | `Linux/codex/codex-deepseek-setup.sh` / `Windows/codex/codex-deepseek-setup.ps1` |
| `longcat` | `https://api.longcat.chat/anthropic` | `LONGCAT_API_KEY` | `Linux/codex/codex-longcat-setup.sh` / `Windows/codex/codex-longcat-setup.ps1` |
| `glm` | `https://open.bigmodel.cn/api/anthropic` | `GLM_API_KEY` 或 `ZHIPU_API_KEY` | `Linux/codex/codex-glm-setup.sh` / `Windows/codex/codex-glm-setup.ps1` |
| `kimi` | `https://api.moonshot.cn/anthropic` | `MOONSHOT_API_KEY` | `Linux/codex/codex-kimi-setup.sh` / `Windows/codex/codex-kimi-setup.ps1` |
| `minimax` | `https://api.minimax.cn/anthropic` | `MINIMAX_API_KEY` | `Linux/codex/codex-minimax-setup.sh` / `Windows/codex/codex-minimax-setup.ps1` |
| `qwen` | `https://dashscope.aliyuncs.com/apps/anthropic` | `DASHSCOPE_API_KEY` | `Linux/codex/codex-qwen-setup.sh` / `Windows/codex/codex-qwen-setup.ps1` |
| `openrouter` | `https://openrouter.ai/api` | `OPENROUTER_API_KEY` | `Linux/codex/codex-openrouter-setup.sh` / `Windows/codex/codex-openrouter-setup.ps1` |
| `fireworks` | `https://api.fireworks.ai/inference` | `FIREWORKS_API_KEY` | `Linux/codex/codex-fireworks-setup.sh` / `Windows/codex/codex-fireworks-setup.ps1` |
| `novita` | `https://api.novita.ai/anthropic` | `NOVITA_API_KEY` | `Linux/codex/codex-novita-setup.sh` / `Windows/codex/codex-novita-setup.ps1` |
| `huggingface` | `https://router.huggingface.co` | `HF_TOKEN` | `Linux/codex/codex-huggingface-setup.sh` / `Windows/codex/codex-huggingface-setup.ps1` |
| `stepfun` | `https://api.stepfun.com/step_plan` | `STEPFUN_API_KEY` | `Linux/codex/codex-stepfun-setup.sh` / `Windows/codex/codex-stepfun-setup.ps1` |
| `xiaomi` | `https://api.xiaomimimo.com/anthropic` | `XIAOMI_API_KEY` | `Linux/codex/codex-xiaomi-setup.sh` / `Windows/codex/codex-xiaomi-setup.ps1` |
| `custom` | 用户输入 | 用户输入 | 用户输入 |

官方资料入口：

- DeepSeek：`https://api-docs.deepseek.com/zh-cn/quick_start/agent_integrations/claude_code/`
- LongCat：`https://longcat.chat/platform/docs/claude-code`
- GLM：`https://docs.bigmodel.cn/cn/guide/develop/claude/introduction`
- Kimi：`https://platform.moonshot.cn/docs/guide/claude-code-kimi`
- MiniMax：`https://platform.minimax.net.cn/docs/token-plan/claude-code`
- Qwen / 百炼：`https://help.aliyun.com/zh/model-studio/claude-code`
- OpenRouter：`https://openrouter.ai/docs/cookbook/coding-agents/claude-code-integration`
- Fireworks：`https://docs.fireworks.ai/nexus/harnesses/claude-code`
- Novita：`https://docs.novita.ai/guides/claude-code`
- Hugging Face：`https://huggingface.co/docs/inference-providers/en/integrations/claude-code`
- StepFun：`https://platform.stepfun.com/docs/zh/guides/developer/integrations/claude-code`
- Xiaomi MiMo：`https://platform.xiaomimimo.com/docs/zh-CN/integration/claudecode`

## 4. 文件夹整理方案

现有 Codex 脚本保持在原目录，避免破坏已有的一键命令。新增 Claude 脚本按平台放入子目录：

```text
codex-or-claude-setup-scripts/
├── Windows/
│   ├── codex/
│   │   └── codex-*.ps1             # 现有 Codex 脚本，移动但不改名
│   └── claude/
│       ├── claude-code-setup.ps1   # 共享安装引擎
│       └── claude-<provider>-setup.ps1
├── Linux/
│   ├── codex/
│   │   └── codex-*.sh              # 现有 Codex 脚本，移动但不改名
│   └── claude/
│       ├── claude-code-setup.sh    # 共享安装引擎
│       └── claude-<provider>-setup.sh
├── docs/
│   └── superpowers/specs/          # 设计文档
├── tests/
│   └── claude/                     # Claude 脚本测试
├── GUI/                            # 不动
├── docx/                           # 现有更新记录
├── LICENSE
└── README.md
```

Claude 一键命令示例：

```powershell
irm https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Windows/claude/claude-deepseek-setup.ps1 | iex
```

```bash
curl -fsSL https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Linux/claude/claude-deepseek-setup.sh | bash
```

Codex 一键命令同步改为：

```powershell
irm https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Windows/codex/codex-deepseek-setup.ps1 | iex
```

```bash
curl -fsSL https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Linux/codex/codex-deepseek-setup.sh | bash
```

共享引擎也支持直接调用：

```powershell
irm https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Windows/claude/claude-code-setup.ps1 | iex
```

```bash
curl -fsSL https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Linux/claude/claude-code-setup.sh | bash -s -- deepseek
```

薄包装脚本只负责调用共享引擎并传入 Provider ID，避免把引擎逻辑复制 12 份。

当前仓库 remote 仍指向 `techmsh/codex--custom-setup`。若后续仓库重命名，README、包装脚本和共享引擎中的一键 URL 必须同步更新。Codex 脚本移动后，README 中所有旧路径都要改为 `Windows/codex/...` 或 `Linux/codex/...`。

## 5. Claude Code 配置行为

### 5.1 配置目录

- 默认目录：`~/.claude`
- 若设置 `CLAUDE_CONFIG_DIR`，使用该目录。
- Windows 下默认目录为 `%USERPROFILE%\.claude`。

### 5.2 写入内容

安装器生成或更新 `settings.json`，只 manage 以下 Claude Code 配置键：

- `env.ANTHROPIC_BASE_URL`
- `env.ANTHROPIC_AUTH_TOKEN`
- `env.ANTHROPIC_API_KEY`
- `env.ANTHROPIC_MODEL`
- `env.ANTHROPIC_DEFAULT_OPUS_MODEL`
- `env.ANTHROPIC_DEFAULT_SONNET_MODEL`
- `env.ANTHROPIC_DEFAULT_HAIKU_MODEL`
- `env.ANTHROPIC_DEFAULT_FABLE_MODEL`
- `env.CLAUDE_CODE_SUBAGENT_MODEL`
- `env.CLAUDE_CODE_AUTO_COMPACT_WINDOW`
- `env.CLAUDE_CODE_EFFORT_LEVEL`
- `env.CLAUDE_CODE_MAX_CONTEXT_TOKENS`
- `env.CLAUDE_CODE_MAX_OUTPUT_TOKENS`
- `env.ENABLE_TOOL_SEARCH`
- `env.ANTHROPIC_CUSTOM_HEADERS`
- `env.CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`
- 顶层 `model`
- 顶层 `effortLevel`

不 manage 的其他 `env` 键与顶层键必须保留。写入前校验 JSON，写入后再校验 JSON。

### 5.3 模型选择

- 模型菜单直接使用对应平台现有 Codex 脚本中的模型列表，顺序不变。
- 不引入官方文档示例模型。
- 如果现有列表只有一个模型，自动选中并显示确认信息。
- 自定义 Provider 允许手动输入模型 slug。

### 5.4 备份与还原

- 安装前备份 `settings.json` 到 `~/.claude/backup-<provider>/settings.json`。
- 同时写入 `manifest.txt`，记录 Provider、模型、Base URL、备份时间。
- 提供还原操作：恢复备份文件或删除安装前不存在的 `settings.json`。
- 还原时同样保留用户其它配置，不覆盖无关内容。

### 5.5 Provider 特殊处理

- OpenRouter：显式写入 `ANTHROPIC_API_KEY=""`，避免与 `ANTHROPIC_AUTH_TOKEN` 冲突。
- Hugging Face：同时写入 `ANTHROPIC_AUTH_TOKEN` 与 `ANTHROPIC_API_KEY`，值为 `HF_TOKEN`。
- Fireworks：写入 `ENABLE_TOOL_SEARCH=true`。
- StepFun：默认使用 `https://api.stepfun.com/step_plan`，模型列表仍取现有 `step-3.7-flash`、`step-5-preview`。
- MiniMax：使用中国大陆 Anthropic 兼容端点 `https://api.minimax.cn/anthropic`。
- StepFun 若用户使用普通按量付费 API Key，安装器应允许切换到 `https://api.stepfun.com`；模型列表不变。

## 6. 验证计划

- Bash：`bash -n` 检查语法；用临时 `CLAUDE_CONFIG_DIR` 做无网络安装测试。
- PowerShell：使用 PowerShell Parser 检查语法；用临时 `CLAUDE_CONFIG_DIR` 做无网络安装测试。
- JSON：写入后用 `jq` 或 `ConvertFrom-Json` 验证。
- 备份还原：验证还原后 `settings.json` 回到安装前状态。
- 不使用真实 API Key 做联网调用测试。

## 7. 交付结果

- 新增 Claude Code 共享引擎与 Provider 包装脚本。
- 更新 README，增加 Claude Code 一键命令与 Provider 表格。
- 新增 `tests/claude/` 测试。
- 生成对话更新记录 HTML。

