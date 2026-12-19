$ErrorActionPreference = 'Stop'
$engineUrl = 'https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Windows/claude/claude-code-setup.ps1'
$engine = (Invoke-WebRequest -UseBasicParsing -Uri $engineUrl).Content
& ([scriptblock]::Create($engine)) -ProviderId 'huggingface'
