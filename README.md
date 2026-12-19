# Codex / Claude Code Setup Scripts

一键配置 [OpenAI Codex](https://openai.com/codex/) / Claude Code 以适配各种大模型平台的工具集。

> **来源说明**: 本项目基于 [DeepSeek 一键安装命令](https://api-docs.deepseek.com/zh-cn/quick_start/agent_integrations/codex) 修改而来，但程序架构和实现均为自行开发。本项目由 **AI 辅助开发**完成。

## 项目结构

```
codex-or-claude-setup-scripts/
├── Windows/
│   ├── codex/            # Codex PowerShell 脚本
│   │   └── codex-*.ps1
│   └── claude/           # Claude Code PowerShell 脚本
│       ├── claude-code-setup.ps1
│       └── claude-*.ps1
├── Linux/
│   ├── codex/            # Codex Bash 脚本
│   │   └── codex-*.sh
│   └── claude/           # Claude Code Bash 脚本
│       ├── claude-code-setup.sh
│       └── claude-*.sh
├── GUI/                  # Rust 图形化程序
│   ├── Cargo.toml
│   ├── src/main.rs       # 源码
│   ├── script/           # 内嵌脚本
│   └── target/release/   # 编译产物
├── docs/                 # 设计文档
├── LICENSE               # Apache-2.0
└── README.md             # 本文件
```

## 支持的平台

| 平台 | Provider ID | Base URL | 模型数量 |
|------|-------------|----------|---------|
| DeepSeek | `deepseek` | `https://api.deepseek.com/` | 7 |
| LongCat (美团龙猫) | `longcat` | `https://api.longcat.chat/openai/v1/` | 1 |
| GLM (智谱 AI) | `glm` | `https://open.bigmodel.cn/api/paas/v4` | 12 |
| Kimi (月之暗面) | `kimi` | `https://api.moonshot.cn/v1` | 6 |
| MiniMax | `minimax` | `https://api.minimax.chat/v1` | 3 |
| Qwen (通义千问) | `qwen` | `https://dashscope.aliyuncs.com/compatible-mode/v1` | 4 |
| OpenRouter | `openrouter` | `https://openrouter.ai/api/v1` | 12 |
| xAI (Grok) | `xai` | `https://api.x.ai/v1` | 8 |
| Fireworks AI | `fireworks` | `https://api.fireworks.ai/inference/v1` | 8 |
| Novita AI | `novita` | `https://api.novita.ai/openai/v1` | 8 |
| Hugging Face | `huggingface` | `https://router.huggingface.co/v1` | 7 |
| Meta Model API | `meta` | `https://api.meta.ai/v1` | 6 |
| StepFun | `stepfun` | `https://api.stepfun.ai/v1` | 2 |
| Xiaomi MiMo | `xiaomi` | `https://api.xiaomimimo.com/v1` | 3 |
| Ant Ling 百灵 | `antling` | `https://api.ant-ling.com/v1/` | 5 |
| Ant MaaS 蚂蚁数科 | `antmaas` | `https://maas-api.antdigital.com/v1/` | 11 |
| 自定义 | 用户定义 | 用户定义 | ∞ |

## 使用方式

### 图形化界面 (GUI)

编译并运行 Rust GUI 程序：

```bash
cd GUI
cargo build --release
./target/release/codex-setup-gui    # Linux/macOS
.\target\release\codex-setup-gui.exe  # Windows
```

### Claude Code

共享引擎：`Windows/claude/claude-code-setup.ps1` 与 `Linux/claude/claude-code-setup.sh`，各平台包装脚本只负责传入 Provider ID。

| Provider | Base URL | 密钥环境变量 |
|----------|----------|--------------|
| DeepSeek | `https://api.deepseek.com/anthropic` | `DEEPSEEK_API_KEY` |
| LongCat | `https://api.longcat.chat/anthropic` | `LONGCAT_API_KEY` |
| GLM | `https://open.bigmodel.cn/api/anthropic` | `GLM_API_KEY` 或 `ZHIPU_API_KEY` |
| Kimi | `https://api.moonshot.cn/anthropic` | `MOONSHOT_API_KEY` |
| MiniMax | `https://api.minimax.cn/anthropic` | `MINIMAX_API_KEY` |
| Qwen | `https://dashscope.aliyuncs.com/apps/anthropic` | `DASHSCOPE_API_KEY` |
| OpenRouter | `https://openrouter.ai/api` | `OPENROUTER_API_KEY` |
| Fireworks AI | `https://api.fireworks.ai/inference` | `FIREWORKS_API_KEY` |
| Novita AI | `https://api.novita.ai/anthropic` | `NOVITA_API_KEY` |
| Hugging Face | `https://router.huggingface.co` | `HF_TOKEN` |
| StepFun | `https://api.stepfun.com/step_plan` | `STEPFUN_API_KEY` |
| Xiaomi MiMo | `https://api.xiaomimimo.com/anthropic` | `XIAOMI_API_KEY` |
| Ant Ling 百灵 | `https://api.ant-ling.com/anthropic` | `ANT_LING_API_KEY` |
| 自定义 | 用户输入 | 用户输入 |

Windows（PowerShell）：

```powershell
# DeepSeek
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-deepseek-setup.ps1 | iex

# LongCat（可选 LongCat-2.5 / LongCat-2.6-Flash-Preview）
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-longcat-setup.ps1 | iex

# GLM
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-glm-setup.ps1 | iex

# Kimi
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-kimi-setup.ps1 | iex

# MiniMax
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-minimax-setup.ps1 | iex

# Qwen
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-qwen-setup.ps1 | iex

# OpenRouter
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-openrouter-setup.ps1 | iex

# Fireworks AI
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-fireworks-setup.ps1 | iex

# Novita AI
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-novita-setup.ps1 | iex

# Hugging Face
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-huggingface-setup.ps1 | iex

# StepFun
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-stepfun-setup.ps1 | iex

# Xiaomi MiMo
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-xiaomi-setup.ps1 | iex

# Ant Ling 百灵
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-antling-setup.ps1 | iex

# 自定义 Provider
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-custom-setup.ps1 | iex
```

Linux / macOS（Bash）：

```bash
# DeepSeek
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-deepseek-setup.sh | bash

# LongCat（可选 LongCat-2.5 / LongCat-2.6-Flash-Preview）
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-longcat-setup.sh | bash

# GLM
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-glm-setup.sh | bash

# Kimi
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-kimi-setup.sh | bash

# MiniMax
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-minimax-setup.sh | bash

# Qwen
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-qwen-setup.sh | bash

# OpenRouter
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-openrouter-setup.sh | bash

# Fireworks AI
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-fireworks-setup.sh | bash

# Novita AI
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-novita-setup.sh | bash

# Hugging Face
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-huggingface-setup.sh | bash

# StepFun
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-stepfun-setup.sh | bash

# Xiaomi MiMo
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-xiaomi-setup.sh | bash

# Ant Ling 百灵
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-antling-setup.sh | bash

# 自定义 Provider
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-custom-setup.sh | bash
```

脚本会把所选 Provider 的 Anthropic 兼容接口写入 `~/.claude/settings.json`（可通过 `CLAUDE_CONFIG_DIR` 指定配置目录）；Windows 上还会把同一套配置写入 Claude 桌面版的 3P 本地配置 `%LOCALAPPDATA%\Claude-3p\configLibrary\`，让 CLI 和桌面端同时可用。`settings.json` 会写入 `modelPicker` / `availableModels`，把该平台所有模型都列进 `/model` 选择器，换模型无需重跑命令；桌面端模型选择器同样列出全部模型。菜单里的 `0` 是“全部模型都加入（默认使用列表第一个）”，其余编号用来指定默认启动的那一个。

每次运行都会向平台 `/v1/models` 探测是否有新模型，发现后自动加入 CLI 与桌面端的可选列表；想跳过探测可在命令后加 `-NoDiscover`（PowerShell）或 `--no-discover`（Bash）。安装前自动备份；选择 9 会连同桌面端配置一起还原。改完桌面端需完全退出后重新打开才会生效；未检测到桌面版时只配置 CLI。Linux/macOS 会打印桌面端手动配置要点。xAI 与 Meta Model API 暂不提供 Claude Code 脚本。

Codex 侧：所有平台脚本在写入 `models.json` 前会自动探测该平台的 `/v1/models`，发现目录外的新模型就补进可选列表，无需手动改脚本；请求失败会静默跳过，不影响安装。菜单同样提供 `0. 全部模型都加入（默认使用列表第一个）`。

### Windows (PowerShell)

```powershell
# 一键安装（推荐）
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-deepseek-setup.ps1 | iex

# 或手动运行
.\Windows\codex\codex-deepseek-setup.ps1
```

新增第三方平台均为独立脚本，每个命令只安装对应平台：

```powershell
# OpenRouter
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-openrouter-setup.ps1 | iex

# xAI / Grok
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-xai-setup.ps1 | iex

# Fireworks AI
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-fireworks-setup.ps1 | iex

# Novita AI
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-novita-setup.ps1 | iex

# Hugging Face
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-huggingface-setup.ps1 | iex

# Meta Model API
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-meta-setup.ps1 | iex

# StepFun
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-stepfun-setup.ps1 | iex

# Xiaomi MiMo
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-xiaomi-setup.ps1 | iex

# Ant Ling 百灵
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-antling-setup.ps1 | iex

# Ant MaaS 蚂蚁数科（仅 OpenAI 兼容，无 Claude 脚本）
irm https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/codex/codex-antmaas-setup.ps1 | iex
```

脚本会优先读取对应环境变量；未设置时会提示输入 API Key：

| 平台 | 环境变量 |
|------|----------|
| OpenRouter | `OPENROUTER_API_KEY` |
| xAI | `XAI_API_KEY` |
| Fireworks AI | `FIREWORKS_API_KEY` |
| Novita AI | `NOVITA_API_KEY` |
| Hugging Face | `HF_TOKEN` |
| Meta Model API | `META_MODEL_API_KEY` 或 `MODEL_API_KEY` |
| StepFun | `STEPFUN_API_KEY` |
| Xiaomi MiMo | `XIAOMI_API_KEY` |
| Ant Ling 百灵 | `ANT_LING_API_KEY` |
| Ant MaaS 蚂蚁数科 | `ANT_MAAS_API_KEY` |

### Linux/macOS (Bash)

```bash
# OpenRouter
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-openrouter-setup.sh | bash

# xAI / Grok
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-xai-setup.sh | bash

# Fireworks AI
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-fireworks-setup.sh | bash

# Novita AI
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-novita-setup.sh | bash

# Hugging Face
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-huggingface-setup.sh | bash

# Meta Model API
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-meta-setup.sh | bash

# StepFun
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-stepfun-setup.sh | bash

# Xiaomi MiMo
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-xiaomi-setup.sh | bash

# Ant Ling 百灵
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-antling-setup.sh | bash

# Ant MaaS 蚂蚁数科（仅 OpenAI 兼容，无 Claude 脚本）
curl -fsSL https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/codex/codex-antmaas-setup.sh | bash
```

## 功能

- **模型选择**: 支持各平台全部模型，动态菜单列出
- **自定义模型**: 支持手动输入任意 model slug（选项 99）
- **配置生成**: 自动生成 `config.toml` + `models.json`
- **备份还原**: 安装前自动备份原有配置，支持一键还原
- **模型切换**: 随时切换模型，无需重新配置
- **6 级推理**: 支持 low / medium / high / xhigh / max / ultra
- **图形化界面**: Rust + egui 开发的跨平台 GUI

## 系统要求

### GUI 程序
- Rust 1.70+ (编译用)
- 无额外运行依赖（静态链接）

### Shell 脚本
- Windows: PowerShell 5.1+
- Linux/macOS: Bash 4.3+
- 可选: jq 或 python3（用于 JSON 生成）

## 从源码构建 GUI

```bash
# 克隆仓库
git clone https://github.com/Libra-Msh-October/codex-or-claude-setup-scripts.git
cd codex--custom-setup/GUI

# 构建
cargo build --release

# 运行
./target/release/codex-setup-gui
```

## 常见问题

**Q: 配置后不生效？**
A: 请完全退出 ChatGPT 桌面端后重新打开（右键任务栏托盘图标选择退出；仅关闭窗口进程仍在后台，不算退出）。

**Q: 如何确认已生效？**
A: 打开 ChatGPT 桌面端，右下角显示"自定义"或所选模型名即表示成功。

**Q: 支持哪些模型？**
A: 每个平台脚本都包含该平台的全部可用模型，也可通过选项 99 手动输入任意 slug。

## 许可证

[Apache-2.0](LICENSE) © 2026 Libra-Msh-October (https://github.com/Libra-Msh-October)

## 贡献

欢迎提交 Issue 和 PR！

---

**免责声明**: 本项目与 DeepSeek、LongCat、GLM、Kimi、MiniMax、Qwen 等平台无官方关联，仅为社区工具。
