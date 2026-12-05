# Claude Code 一键安装支持 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在现有 Codex 一键脚本之外，新增 Claude Code 一键安装脚本，自动写入 `~/.claude/settings.json`，无需用户手工配置。

**Architecture:** 每个平台一个共享安装引擎，Provider 包装脚本只传入 Provider ID。引擎负责读取现有 Codex 脚本中的模型列表、备份 `settings.json`、合并 `env` 配置、安装与还原。GUI 与现有 Codex 脚本逻辑不改动。

**Tech Stack:** PowerShell 5.1+、Bash 4.3+、JSON、`jq` 或 Python JSON 校验。

**Spec:** `docs/superpowers/specs/2026-12-05-claude-code-setup-design.md`

## Global Constraints

- GUI 目录与 GUI 内嵌脚本不动。
- Codex 脚本已移动到 `Windows/codex/` 与 `Linux/codex/`，不改名、不改逻辑。
- Claude 脚本放在 `Windows/claude/` 与 `Linux/claude/`。
- 模型列表必须从对应平台现有 Codex 脚本复制，不使用官方文档示例模型。
- 不支持 xAI 与 Meta Model API 的 Claude Code 脚本。
- 安装与测试不得使用真实 API Key 联网调用。
- 必须支持 `CLAUDE_CONFIG_DIR`。
- `settings.json` 是严格 JSON；无关键必须保留。

## Review Focus

- `settings.json` 已存在且含无关键时，安装后无关键不能丢失。
- 备份损坏或备份目录不存在时，还原必须明确失败，不能覆盖当前配置。
- OpenRouter 必须写入空 `ANTHROPIC_API_KEY`，避免鉴权冲突。
- Hugging Face 必须同时写入 `ANTHROPIC_AUTH_TOKEN` 与 `ANTHROPIC_API_KEY`。
- 模型列表必须与现有 Codex 脚本一致，不能混入文档示例模型。
- PowerShell 脚本需在 5.1 下可解析；Bash 脚本需在 4.3+ 下可解析。

---

### Task 1: PowerShell Claude 配置读写与备份引擎

**Files:**
- Create: `tests/claude/test-powershell-engine.ps1`
- Create: `Windows/claude/claude-code-setup.ps1`

**Interfaces:**
- Produces:
  - `Get-ClaudeConfigDir`
  - `Get-ClaudeSettingsPath`
  - `Get-ClaudeBackupDir -ProviderId< string>`
  - `Read-ClaudeSettings -Path< string>`
  - `Write-ClaudeSettings -Path< string> -Settings< hashtable>`
  - `Backup-ClaudeSettings -ProviderId< string>`
  - `Restore-ClaudeSettings -ProviderId< string>`

- [ ] **Step 1: Write the failing test**

创建 `tests/claude/test-powershell-engine.ps1`，断言：

- `Write-ClaudeSettings` 写入严格 JSON，并保留已有无关键。
- `Backup-ClaudeSettings` 创建 `backup-<provider>/settings.json` 与 `manifest.txt`。
- `Restore-ClaudeSettings` 能恢复备份；备份不存在时抛出明确错误。

- [ ] **Step 2: Run test to verify it fails**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-powershell-engine.ps1`

预期：失败，因为 `Windows/claude/claude-code-setup.ps1` 尚不存在。

- [ ] **Step 3: Implement engine functions in `Windows/claude/claude-code-setup.ps1`**

实现上述函数。`Get-ClaudeConfigDir` 优先返回 `$env:CLAUDE_CONFIG_DIR`，否则返回 `Join-Path $HOME '.claude'`。`Write-ClaudeSettings` 使用 UTF-8 无 BOM 写入，并在写前写后调用 `ConvertFrom-Json` 校验。

- [ ] **Step 4: Run test to verify it passes**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-powershell-engine.ps1`

预期：输出 `PASS`，退出码 0。

- [ ] **Step 5: Commit**

```bash
git add tests/claude/test-powershell-engine.ps1 Windows/claude/claude-code-setup.ps1
git commit -m "feat: add powershell claude settings engine"
```

---

### Task 2: Bash Claude 配置读写与备份引擎

**Files:**
- Create: `tests/claude/test-bash-engine.sh`
- Create: `Linux/claude/claude-code-setup.sh`

**Interfaces:**
- Produces:
  - `claude_config_dir`
  - `claude_settings_path`
  - `claude_backup_dir <provider_id>`
  - `read_claude_settings <path>`
  - `write_claude_settings <path> <json>`
  - `backup_claude_settings <provider_id>`
  - `restore_claude_settings <provider_id>`

- [ ] **Step 1: Write the failing test**

创建 `tests/claude/test-bash-engine.sh`，断言：

- `bash -n Linux/claude/claude-code-setup.sh` 通过。
- `write_claude_settings` 写入严格 JSON，并保留已有无关键。
- 备份与还原行为与 PowerShell 引擎一致。

- [ ] **Step 2: Run test to verify it fails**

运行：`bash tests/claude/test-bash-engine.sh`

预期：失败，因为引擎函数尚不存在。

- [ ] **Step 3: Implement engine functions in `Linux/claude/claude-code-setup.sh`**

实现上述函数。JSON 校验优先使用 `jq`，无 `jq` 时使用 `python3 -c 'import json,sys; json.load(open(sys.argv[1]))'`。

- [ ] **Step 4: Run test to verify it passes**

运行：`bash tests/claude/test-bash-engine.sh`

预期：输出 `PASS`，退出码 0。

- [ ] **Step 5: Commit**

```bash
git add tests/claude/test-bash-engine.sh Linux/claude/claude-code-setup.sh
git commit -m "feat: add bash claude settings engine"
```

---

### Task 3: PowerShell Provider 配置与安装流程

**Files:**
- Create: `tests/claude/test-powershell-providers.ps1`
- Modify: `Windows/claude/claude-code-setup.ps1`

**Interfaces:**
- Consumes: Task 1 的设置与备份函数。
- Produces:
  - `Get-ClaudeProviderConfig -ProviderId< string>`
  - `Get-ClaudeProviderEnv -ProviderId< string> -Model< string> -ApiKey< string>`
  - `Install-ClaudeProvider -ProviderId< string>`
  - `Invoke-ClaudeMain -ProviderId< string> -Restore< switch>`

- [ ] **Step 1: Write the failing test**

创建 `tests/claude/test-powershell-providers.ps1`，断言：

- `deepseek` 配置包含 `https://api.deepseek.com/anthropic`、`DEEPSEEK_API_KEY` 与现有 `deepseek-chat`、`deepseek-reasoner`、`deepseek-coder`、`deepseek-v3`、`deepseek-r1`、`deepseek-flash`、`deepseek-v4-pro`。
- `openrouter` 配置强制 `ANTHROPIC_API_KEY` 为空字符串。
- `huggingface` 配置同时生成 `ANTHROPIC_AUTH_TOKEN` 与 `ANTHROPIC_API_KEY`。
- `Install-ClaudeProvider -ProviderId deepseek` 在临时 `CLAUDE_CONFIG_DIR` 中生成包含 `env.ANTHROPIC_BASE_URL` 与顶层 `model` 的 `settings.json`。

- [ ] **Step 2: Run test to verify it fails**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-powershell-providers.ps1`

预期：失败，因为 Provider 配置与安装函数尚不存在。

- [ ] **Step 3: Implement Provider 配置与安装流程**

按设计文档第 3 节复制 Provider Base URL、密钥环境变量与现有模型列表。实现 `Get-ClaudeProviderEnv` 生成 env 哈希表，`Install-ClaudeProvider` 调用 Task 1 的备份与写入函数。

- [ ] **Step 4: Run test to verify it passes**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-powershell-providers.ps1`

预期：输出 `PASS`，退出码 0。

- [ ] **Step 5: Commit**

```bash
git add tests/claude/test-powershell-providers.ps1 Windows/claude/claude-code-setup.ps1
git commit -m "feat: add powershell claude provider install"
```

---

### Task 4: Bash Provider 配置与安装流程

**Files:**
- Create: `tests/claude/test-bash-providers.sh`
- Modify: `Linux/claude/claude-code-setup.sh`

**Interfaces:**
- Consumes: Task 2 的设置与备份函数。
- Produces:
  - `get_claude_provider_config <provider_id>`
  - `get_claude_provider_env <provider_id> <model> <api_key>`
  - `install_claude_provider <provider_id>`
  - `claude_setup_main [provider_id]`

- [ ] **Step 1: Write the failing test**

创建 `tests/claude/test-bash-providers.sh`，断言与 Task 3 相同的 Provider 行为，并额外验证 `claude_setup_main` 无参数时进入 Provider 菜单。

- [ ] **Step 2: Run test to verify it fails**

运行：`bash tests/claude/test-bash-providers.sh`

预期：失败，因为 Provider 配置与安装函数尚不存在。

- [ ] **Step 3: Implement Provider 配置与安装流程**

按设计文档第 3 节复制 Provider 数据。Bash  associative array 保存 Base URL、密钥变量名、模型列表与特殊 env；安装流程调用 Task 2 的备份与写入函数。

- [ ] **Step 4: Run test to verify it passes**

运行：`bash tests/claude/test-bash-providers.sh`

预期：输出 `PASS`，退出码 0。

- [ ] **Step 5: Commit**

```bash
git add tests/claude/test-bash-providers.sh Linux/claude/claude-code-setup.sh
git commit -m "feat: add bash claude provider install"
```

---

### Task 5: Provider 包装脚本

**Files:**
- Create: `Windows/claude/claude-<provider>-setup.ps1`（12 个 Provider + custom）
- Create: `Linux/claude/claude-<provider>-setup.sh`（12 个 Provider + custom）
- Create: `tests/claude/test-wrappers.ps1`

**Interfaces:**
- Consumes: `Windows/claude/claude-code-setup.ps1` 与 `Linux/claude/claude-code-setup.sh`。
- Produces: 每个包装脚本只下载或定位共享引擎，并传入对应 Provider ID。

- [ ] **Step 1: Write the failing test**

创建 `tests/claude/test-wrappers.ps1`，断言每个包装文件存在，PowerShell 文件可被 Parser 解析，Bash 文件可被 `bash -n` 解析，且文件名包含 12 个受支持 Provider 与 `custom`。

- [ ] **Step 2: Run test to verify it fails**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-wrappers.ps1`

预期：失败，因为包装脚本尚不存在。

- [ ] **Step 3: Create wrapper scripts**

Windows 包装脚本下载 `Windows/claude/claude-code-setup.ps1` 并以 `[scriptblock]::Create` 调用，传入 `-ProviderId`。Linux 包装脚本下载 `Linux/claude/claude-code-setup.sh`，source 后调用 `claude_setup_main <provider>`。

Windows 模板：

```powershell
$ErrorActionPreference = 'Stop'
$engineUrl = 'https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Windows/claude/claude-code-setup.ps1'
$engine = (Invoke-WebRequest -UseBasicParsing -Uri $engineUrl).Content
& ([scriptblock]::Create($engine)) -ProviderId 'deepseek'
```

Linux 模板：

```bash
#!/usr/bin/env bash
set -euo pipefail
engine_url='https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Linux/claude/claude-code-setup.sh'
source <(curl -fsSL "$engine_url")
claude_setup_main 'deepseek'
```

- [ ] **Step 4: Run test to verify it passes**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-wrappers.ps1`

预期：输出 `PASS`，退出码 0。

- [ ] **Step 5: Commit**

```bash
git add Windows/claude Linux/claude tests/claude/test-wrappers.ps1
git commit -m "feat: add claude provider wrapper scripts"
```

---

### Task 6: README Claude Code 使用说明

**Files:**
- Modify: `README.md`

**Interfaces:**
- Consumes: Task 5 的包装脚本路径。

- [ ] **Step 1: Add failing documentation check**

在 `tests/claude/test-wrappers.ps1` 中增加断言：README 包含 `Windows/claude/` 与 `Linux/claude/` 的 Claude 一键命令示例。

- [ ] **Step 2: Run test to verify it fails**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-wrappers.ps1`

预期：失败，因为 README 尚未添加 Claude 命令。

- [ ] **Step 3: Update README**

增加 Claude Code 章节，列出 12 个受支持 Provider 的 Base URL、模型来源与一键命令。明确 xAI / Meta 暂不支持 Claude Code。

- [ ] **Step 4: Run test to verify it passes**

运行：`powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-wrappers.ps1`

预期：输出 `PASS`，退出码 0。

- [ ] **Step 5: Commit**

```bash
git add README.md tests/claude/test-wrappers.ps1
git commit -m "docs: add claude code setup instructions"
```

---

### Task 7: 全量验证与更新记录

**Files:**
- Create: `docx/YYYY-MM-DD_HH-MM-SS.html`

**Interfaces:**
- Consumes: 所有已完成的 Claude 脚本与测试。

- [ ] **Step 1: Run all Claude tests**

运行：

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-powershell-engine.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-powershell-providers.ps1
bash tests/claude/test-bash-engine.sh
bash tests/claude/test-bash-providers.sh
powershell -NoProfile -ExecutionPolicy Bypass -File tests/claude/test-wrappers.ps1
```

预期：全部输出 `PASS`。

- [ ] **Step 2: Verify folder structure**

确认 `Windows/codex/`、`Linux/codex/`、`Windows/claude/`、`Linux/claude/`、`tests/claude/` 存在，且 GUI 目录未被修改。

- [ ] **Step 3: Create conversation summary HTML**

使用 `C:\Users\Mishu\.codex\rules\conversation-summary-template.html` 生成 `docx/YYYY-MM-DD_HH-MM-SS.html`，记录本对话的更新摘要、修改文件与验证结果。

- [ ] **Step 4: Commit**

```bash
git add docx tests/claude
git commit -m "test: verify claude code setup scripts"
```

