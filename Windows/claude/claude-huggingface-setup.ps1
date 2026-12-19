$ErrorActionPreference = 'Stop'
$engineUrl = 'https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-code-setup.ps1'
$engine = (Invoke-WebRequest -UseBasicParsing -Uri $engineUrl).Content
& ([scriptblock]::Create($engine)) -ProviderId 'huggingface'
