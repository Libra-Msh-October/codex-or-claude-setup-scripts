# MIT License
#
# Copyright (c) 2026 msh (https://github.com/techmsh)
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

<#
Claude Code shared setup engine (Windows)

Used by the per-provider wrapper scripts:
  $engine = (Invoke-WebRequest -UseBasicParsing -Uri $engineUrl).Content
  & ([scriptblock]::Create($engine)) -ProviderId 'longcat'

Can also be run directly, in which case it shows a provider menu.

Managed settings keys (everything else is preserved):
  env.ANTHROPIC_BASE_URL / ANTHROPIC_AUTH_TOKEN / ANTHROPIC_MODEL
  top-level model
#>

param(
    [string]$ProviderId = '',
    [switch]$NoDiscover
)

if ($PSVersionTable.PSVersion.Major -ge 7) {
    $OutputEncoding = [System.Text.Encoding]::UTF8
} else {
    $OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
}

$SCRIPT_VERSION = '1.1.0'
$ENGINE_URL     = 'https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Windows/claude/claude-code-setup.ps1'
$ABORT_SENTINEL = '__CLAUDE_SETUP_ABORT__'

# Flags:
#   dual-key      - also write ANTHROPIC_API_KEY (same value as the auth token)
#   clear-api-key - force ANTHROPIC_API_KEY to an empty string
#   tool-search   - set ENABLE_TOOL_SEARCH=true
$ProviderCatalog = [ordered]@{
    'deepseek'    = @{ Display = 'DeepSeek';      BaseUrl = 'https://api.deepseek.com/anthropic';       OpenAIUrl = 'https://api.deepseek.com/v1';               KeyEnv = 'DEEPSEEK_API_KEY';  KeyEnvAlt = '';             Models = @('deepseek-chat','deepseek-reasoner','deepseek-coder','deepseek-v3','deepseek-r1','deepseek-flash','deepseek-v4-pro'); Flags = @() }
    'longcat'     = @{ Display = 'LongCat';       BaseUrl = 'https://api.longcat.chat/anthropic';      OpenAIUrl = 'https://api.longcat.chat/openai/v1';        KeyEnv = 'LONGCAT_API_KEY';   KeyEnvAlt = '';             Models = @('LongCat-2.5','LongCat-2.6-Flash-Preview'); Flags = @() }
    'glm'         = @{ Display = 'GLM';           BaseUrl = 'https://open.bigmodel.cn/api/anthropic';   OpenAIUrl = 'https://open.bigmodel.cn/api/paas/v4';       KeyEnv = 'GLM_API_KEY';       KeyEnvAlt = 'ZHIPU_API_KEY'; Models = @('glm-5.3','glm-5.3-flash','glm-5.3-turbo','glm-5.2','glm-5.1','glm-4.6','glm-4.6v','glm-4.5','glm-4.5v','glm-4.5-air','glm-4.5-flash','glm-4v-plus'); Flags = @() }
    'kimi'        = @{ Display = 'Kimi';          BaseUrl = 'https://api.moonshot.cn/anthropic';       OpenAIUrl = 'https://api.moonshot.cn/v1';                KeyEnv = 'MOONSHOT_API_KEY';  KeyEnvAlt = '';             Models = @('kimi-k3.1-pro','kimi-k3.1-pro-highspeed','kimi-k2.7-code','kimi-k2.7-code-highspeed','kimi-k2.6','kimi-k3'); Flags = @() }
    'minimax'     = @{ Display = 'MiniMax';       BaseUrl = 'https://api.minimax.cn/anthropic';        OpenAIUrl = 'https://api.minimax.chat/v1';               KeyEnv = 'MINIMAX_API_KEY';   KeyEnvAlt = '';             Models = @('MiniMax-M3.1-Flash','MiniMax-M3','MiniMax-M2.7'); Flags = @() }
    'qwen'        = @{ Display = 'Qwen';          BaseUrl = 'https://dashscope.aliyuncs.com/apps/anthropic'; OpenAIUrl = 'https://dashscope.aliyuncs.com/compatible-mode/v1'; KeyEnv = 'DASHSCOPE_API_KEY'; KeyEnvAlt = '';  Models = @('qwen3.8-max','qwen3.7-plus','qwen3.8-flash','qwen3.8-omni-flash'); Flags = @() }
    'openrouter'  = @{ Display = 'OpenRouter';    BaseUrl = 'https://openrouter.ai/api';              OpenAIUrl = 'https://openrouter.ai/api/v1';             KeyEnv = 'OPENROUTER_API_KEY'; KeyEnvAlt = '';            Models = @('anthropic/claude-fable-5.2','openai/gpt-6.3-astra','google/gemini-helium','x-ai/grok-4.7','deepseek/deepseek-v4.1-flash-1214','qwen/qwen4-35b-a3b','moonshotai/kimi-k3.1-pro','z-ai/glm-5.4','z-ai/glm-5.3-flashx-legal','minimax/minimax-m4','minimax/minimax-m3.1-flash','nvidia/nemotron-3.5-super-vl','meta/muse-glimmer-1.5'); Flags = @('clear-api-key') }
    'fireworks'   = @{ Display = 'Fireworks AI';  BaseUrl = 'https://api.fireworks.ai/inference';      OpenAIUrl = 'https://api.fireworks.ai/inference/v1';     KeyEnv = 'FIREWORKS_API_KEY'; KeyEnvAlt = '';             Models = @('accounts/fireworks/routers/glm-5p3-spot','accounts/fireworks/routers/kimi-latest','accounts/fireworks/routers/glm-fast-latest','accounts/fireworks/routers/glm-latest','accounts/fireworks/routers/kimi-fast-latest','accounts/fireworks/routers/minimax-latest','accounts/fireworks/routers/deepseek-flash-latest','accounts/fireworks/routers/deepseek-v4p1-flash-spot'); Flags = @('tool-search') }
    'novita'      = @{ Display = 'Novita AI';     BaseUrl = 'https://api.novita.ai/anthropic';         OpenAIUrl = 'https://api.novita.ai/openai/v1';          KeyEnv = 'NOVITA_API_KEY';    KeyEnvAlt = '';             Models = @('qwen/qwen3.8-max','qwen/qwen3.8-27b','qwen/qwen3.8-flash','qwen/qwen3.8-2.4t-a95b','tencent/hy4-preview','zai-org/glm-5.3','zai-org/glm-5.3-flash','apodex/apodex-1.1-mini'); Flags = @() }
    'huggingface' = @{ Display = 'Hugging Face';  BaseUrl = 'https://router.huggingface.co';           OpenAIUrl = 'https://router.huggingface.co/v1';         KeyEnv = 'HF_TOKEN';          KeyEnvAlt = '';             Models = @('openai/gpt-oss-20b','openai/gpt-oss-120b','tencent/Hy4-preview','tencent/Hy3','meta-llama/Llama-3.3-70B-Instruct','meta-llama/Llama-3.1-8B-Instruct','google/gemma-3-27b-it'); Flags = @('dual-key') }
    'stepfun'     = @{ Display = 'StepFun';       BaseUrl = 'https://api.stepfun.com/step_plan';       OpenAIUrl = 'https://api.stepfun.com/v1';                KeyEnv = 'STEPFUN_API_KEY';   KeyEnvAlt = '';             Models = @('step-3.7-flash','step-5-preview'); Flags = @() }
    'xiaomi'      = @{ Display = 'Xiaomi MiMo';   BaseUrl = 'https://api.xiaomimimo.com/anthropic';    OpenAIUrl = 'https://api.xiaomimimo.com/v1';            KeyEnv = 'XIAOMI_API_KEY';    KeyEnvAlt = '';             Models = @('mimo-v2.6-flash','mimo-v2.6-pro','mimo-v2.6-pro-ultraspeed'); Flags = @() }
    'antling'     = @{ Display = 'Ant Ling 百灵'; BaseUrl = 'https://api.ant-ling.com/anthropic';  OpenAIUrl = 'https://api.ant-ling.com/v1';             KeyEnv = 'ANT_LING_API_KEY';  KeyEnvAlt = '';             Models = @('Ling-3.2-flash','Ling-3.2-air','Ling-3.1-flash','Ling-3.0-tiny','AntAngelMed'); Flags = @('default-models') }
    'custom'      = @{ Display = '自定义';        BaseUrl = '';                                    OpenAIUrl = '';                                      KeyEnv = '';                  KeyEnvAlt = '';             Models = @(); Flags = @() }
}

$script:Provider   = ''
$script:ModelSlug  = ''
$script:ApiKey     = ''
$script:BaseUrl    = ''
$script:ProviderCfg = $null
$script:DesktopConfigTouched  = $false
$script:DesktopConfigPath    = ''
$script:DesktopConfigBackup = ''
$script:DesktopConfigExisted= $false
$script:DesktopMetaExisted   = $false
$script:DesktopMetaBackup    = ''
$script:MergedModels         = @()
$script:DiscoveredNew        = @()

# ---------------------------------------------------------------- output helpers

function Write-Ok    { param($m) Write-Host "[OK] " -ForegroundColor Green -NoNewline; Write-Host $m }
function Write-Warn2 { param($m) Write-Host "[!]  " -ForegroundColor Yellow -NoNewline; Write-Host $m }
function Write-Head  { param($m) Write-Host ''; Write-Host $m -ForegroundColor White }
function Write-Dim   { param($m) Write-Host $m -ForegroundColor DarkGray }
function Die {
    param($m)
    Write-Host ''
    Write-Host "[X] $m" -ForegroundColor Red
    throw $ABORT_SENTINEL
}

# ---------------------------------------------------------------- paths

function Get-ClaudeHomeDir {
    if ($env:CLAUDE_CONFIG_DIR) { return $env:CLAUDE_CONFIG_DIR }
    return (Join-Path $HOME '.claude')
}

$script:ClaudeHomeDir = Get-ClaudeHomeDir
$script:SettingsPath  = Join-Path $script:ClaudeHomeDir 'settings.json'
$script:BackupDir     = ''
$script:BackupSettings= ''
$script:Manifest      = ''

function Set-ProviderPaths {
    $script:BackupDir      = Join-Path $script:ClaudeHomeDir "backup-$script:Provider"
    $script:BackupSettings = Join-Path $script:BackupDir 'settings.json'
    $script:Manifest       = Join-Path $script:BackupDir 'manifest.txt'
}

# ---------------------------------------------------------------- settings.json helpers

function ConvertTo-OrderedMap {
    param($Object)
    $map = [ordered]@{}
    if ($null -ne $Object) {
        foreach ($p in $Object.PSObject.Properties) { $map[$p.Name] = $p.Value }
    }
    return $map
}

function Read-Settings {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return [ordered]@{} }
    $raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($raw)) { return [ordered]@{} }
    try { $obj = $raw | ConvertFrom-Json } catch { Die "无法解析现有 settings.json：$($_.Exception.Message)" }
    return ConvertTo-OrderedMap $obj
}

function Write-Settings {
    param([string]$Path, $Settings)
    $json = $Settings | ConvertTo-Json -Depth 20
    try { $null = $json | ConvertFrom-Json } catch { Die "生成的 settings.json 未通过校验：$($_.Exception.Message)" }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $json, $utf8NoBom)
    try { $null = (Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { Die "写入后校验失败：$($_.Exception.Message)" }
}

# ---------------------------------------------------------------- key handling

function Get-ApiKey {
    if ($script:ApiKey) { return }

    $cfg = $script:ProviderCfg
    if ($cfg.KeyEnv) {
        $val = [Environment]::GetEnvironmentVariable($cfg.KeyEnv)
        if ($val) {
            $script:ApiKey = $val.Trim()
            Write-Ok "使用环境变量 $($cfg.KeyEnv) 提供的 API key，跳过询问。"
            return
        }
    }
    if ($cfg.KeyEnvAlt) {
        $val = [Environment]::GetEnvironmentVariable($cfg.KeyEnvAlt)
        if ($val) {
            $script:ApiKey = $val.Trim()
            Write-Ok "使用环境变量 $($cfg.KeyEnvAlt) 提供的 API key，跳过询问。"
            return
        }
    }

    if (Test-Path -LiteralPath $script:SettingsPath) {
        $existing    = Read-Settings $script:SettingsPath
        $existingEnv = ConvertTo-OrderedMap $existing['env']
        if ($existingEnv['ANTHROPIC_AUTH_TOKEN']) {
            $script:ApiKey = [string]$existingEnv['ANTHROPIC_AUTH_TOKEN']
            Write-Ok '复用现有 settings.json 中的 ANTHROPIC_AUTH_TOKEN。'
            return
        }
    }

    $attempt = 0
    while (-not $script:ApiKey) {
        try { $script:ApiKey = (Read-Host '请输入 API key').Trim() }
        catch { Die '无法读取输入（非交互环境），已退出（未修改任何文件）。' }
        if ($script:ApiKey -eq '') {
            $script:ApiKey = ''
            $attempt++
            if ($attempt -ge 3) { Die '未能获得有效的 API key，已退出（未修改任何文件）。' }
            Write-Warn2 'API key 不能为空。'
        }
    }
    if ($script:ApiKey -match '"') { Die 'API key 不能包含双引号。' }
}

# ---------------------------------------------------------------- model discovery

function Get-ModelsProbeUrls {
    param($Cfg)
    $urls = @()
    if ($Cfg.BaseUrl)  { $b = $Cfg.BaseUrl.TrimEnd('/');  $urls += "$b/v1/models" }
    if ($Cfg.OpenAIUrl) { $o = $Cfg.OpenAIUrl.TrimEnd('/'); $urls += "$o/models" }
    return @($urls | Where-Object { $_ } | Select-Object -Unique)
}

function Get-DiscoveredModels {
    param([string[]]$Urls, [string]$ApiKey)
    foreach ($u in $Urls) {
        if (-not $u) { continue }
        $headers = @{
            'Authorization'     = "Bearer $ApiKey"
            'x-api-key'         = $ApiKey
            'anthropic-version' = '2023-06-01'
        }
        try {
            $resp = Invoke-RestMethod -Uri $u -Headers $headers -TimeoutSec 8 -ErrorAction Stop
            $ids  = @($resp.data | ForEach-Object { if ($_.id) { [string]$_.id } })
            if ($ids.Count -gt 0) { return @($ids | Where-Object { $_ }) }
        } catch {
            Write-Dim "检查新模型失败（$u），跳过。"
        }
    }
    return @()
}

function Update-MergedModels {
    $cfg = $script:ProviderCfg
    $all = New-Object System.Collections.Generic.List[string]
    foreach ($m in @($cfg.Models)) { if (-not $all.Contains($m)) { [void]$all.Add($m) } }
    $new = @()
    $discovered = @(Get-DiscoveredModels (Get-ModelsProbeUrls $cfg) $script:ApiKey)
    foreach ($m in $discovered) {
        if (-not $all.Contains($m)) { [void]$all.Add($m); $new += $m }
    }
    $script:MergedModels  = @($all)
    $script:DiscoveredNew = @($new)
    if ($new.Count -gt 0) {
        Write-Ok "发现新模型：$($new -join '、')"
    } else {
        Write-Dim '未发现目录之外的新模型。'
    }
}

function Get-OrderedModels {
    $list = New-Object System.Collections.Generic.List[string]
    if ($script:ModelSlug -ne '' -and ($script:MergedModels -contains $script:ModelSlug)) {
        [void]$list.Add($script:ModelSlug)
    }
    foreach ($m in $script:MergedModels) { if ($m -ne $script:ModelSlug) { [void]$list.Add($m) } }
    if ($list.Count -eq 0 -and $script:ModelSlug -ne '') { [void]$list.Add($script:ModelSlug) }
    return @($list)
}

# ---------------------------------------------------------------- install / switch

function Save-ClaudeConfig {
    param([string]$Title)

    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest

    Write-Head "$Title（目标模型：$($script:ModelSlug)）"

    Get-ApiKey

    New-Item -ItemType Directory -Path $script:ClaudeHomeDir -Force | Out-Null
    New-Item -ItemType Directory -Path $script:BackupDir -Force | Out-Null

    $origExisted = Test-Path -LiteralPath $script:SettingsPath
    $hasBackup = Test-Path -LiteralPath $script:BackupSettings
    if ($hasBackup) {
        Write-Dim "沿用已有备份 $($script:BackupSettings)"
    } elseif ($origExisted) {
        Copy-Item -LiteralPath $script:SettingsPath -Destination $script:BackupSettings -Force
        Write-Ok "已备份 settings.json → $($script:BackupSettings)"
    } else {
        Write-Warn2 '未找到 settings.json，将创建新文件'
    }
    $origForManifest = ($hasBackup -or $origExisted)

    $settings = Read-Settings $script:SettingsPath
    $envMap   = ConvertTo-OrderedMap $settings['env']
    $envMap['ANTHROPIC_BASE_URL']   = $script:BaseUrl
    $envMap['ANTHROPIC_AUTH_TOKEN'] = $script:ApiKey
    $envMap['ANTHROPIC_MODEL']      = $script:ModelSlug

    $flags = @($script:ProviderCfg.Flags)
    if ($flags -contains 'dual-key')      { $envMap['ANTHROPIC_API_KEY'] = $script:ApiKey }
    if ($flags -contains 'clear-api-key') { $envMap['ANTHROPIC_API_KEY'] = '' }
    if ($flags -contains 'tool-search')   { $envMap['ENABLE_TOOL_SEARCH'] = 'true' }
    if ($flags -contains 'default-models') {
        $envMap['ANTHROPIC_DEFAULT_OPUS_MODEL']   = $script:ModelSlug
        $envMap['ANTHROPIC_DEFAULT_SONNET_MODEL'] = $script:ModelSlug
        $envMap['ANTHROPIC_DEFAULT_HAIKU_MODEL']  = $script:ModelSlug
    }

    $settings['env']   = $envMap
    $settings['model'] = $script:ModelSlug

    $ordered = Get-OrderedModels
    $pickerOptions = @()
    foreach ($m in $ordered) { $pickerOptions += [ordered]@{ model = $m; label = $m } }
    $settings['modelPicker']     = [ordered]@{ options = $pickerOptions; replaceBuiltInOptions = $true }
    $settings['availableModels'] = @($ordered)

    Write-Settings $script:SettingsPath $settings

    Save-DesktopConfig

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $manifestLines = @(
        "script_version=$SCRIPT_VERSION"
        "installed_at=$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
        "provider=$script:Provider"
        "original_settings_existed=$(if ($origForManifest) { 1 } else { 0 })"
        "model_slug=$($script:ModelSlug)"
        "base_url=$($script:BaseUrl)"
        "claude_home=$($script:ClaudeHomeDir)"
        "models=$(($ordered -join ','))"
        "desktop_config_touched=$(if ($script:DesktopConfigTouched) { 1 } else { 0 })"
        "desktop_config_existed=$(if ($script:DesktopConfigExisted) { 1 } else { 0 })"
        "desktop_config_path=$($script:DesktopConfigPath)"
        "desktop_config_backup=$($script:DesktopConfigBackup)"
        "desktop_meta_existed=$(if ($script:DesktopMetaExisted) { 1 } else { 0 })"
        "desktop_meta_backup=$($script:DesktopMetaBackup)"
    )
    [System.IO.File]::WriteAllText($script:Manifest, (($manifestLines -join "`n") + "`n"), $utf8NoBom)

    Write-Ok "已写入 $($script:SettingsPath)"
    Write-Head '已写入的配置'
    Write-Host "  env.ANTHROPIC_BASE_URL   = `"$($script:BaseUrl)`""
    Write-Host "  env.ANTHROPIC_AUTH_TOKEN = (已写入)"
    Write-Host "  env.ANTHROPIC_MODEL      = `"$($script:ModelSlug)`""
    Write-Host "  model                    = `"$($script:ModelSlug)`""
    Write-Ok 'settings.json 是合法 JSON'
    Write-Host ''
    Write-Ok '安装完成。重新启动 Claude Code 即可生效。'
    Write-Host ''
    Write-Dim "原配置已备份到 $($script:BackupDir)"
    Write-Host '再次运行本脚本可切换模型，选 9 可恢复到安装前的配置：'
    Write-Host ''
    Write-Host "  irm $ENGINE_URL | iex" -ForegroundColor White
    Write-Host ''
}

# ---------------------------------------------------------------- Claude Desktop (3P)

function Get-DesktopModelEntries {
    $names = New-Object System.Collections.Generic.List[string]
    if ($script:Provider -eq 'custom') {
        [void]$names.Add($script:ModelSlug)
    } else {
        $all = @($script:MergedModels)
        if ($all.Count -eq 0) { $all = @($script:ProviderCfg.Models) }
        if ($script:ModelSlug -ne '' -and ($all -contains $script:ModelSlug)) {
            [void]$names.Add($script:ModelSlug)
        }
        foreach ($m in $all) { if ($m -ne $script:ModelSlug) { [void]$names.Add($m) } }
        if ($names.Count -eq 0) { [void]$names.Add($script:ModelSlug) }
    }
    foreach ($n in $names) {
        if ($n.IndexOf('"') -ge 0 -or $n.IndexOf('\') -ge 0) { Die "模型名不能包含双引号或反斜杠：$n" }
    }

    $entries = @()
    foreach ($n in $names) {
        $entries += [ordered]@{ name = $n; labelOverride = $n; maxEffort = 'high' }
    }
    return $entries
}

function Save-DesktopConfig {
    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest

    Write-Host ''
    Write-Head 'Claude 桌面版（3P 模式）'

    $cfgDir = Join-Path $env:LOCALAPPDATA 'Claude-3p\configLibrary'
    if (-not (Test-Path -LiteralPath $cfgDir)) {
        Write-Warn2 "未检测到 Claude 桌面版配置目录，跳过桌面端配置：$cfgDir"
        $script:DesktopConfigTouched = $false
        return
    }

    $metaPath = Join-Path $cfgDir '_meta.json'
    $script:DesktopConfigTouched   = $true
    $script:DesktopConfigPath      = ''
    $script:DesktopConfigBackup   = ''
    $script:DesktopMetaExisted    = Test-Path -LiteralPath $metaPath
    $script:DesktopMetaBackup     = ''
    $script:DesktopConfigExisted  = $false

    $metaBackupPath = Join-Path $script:BackupDir 'desktop-meta-backup.json'
    if ($script:DesktopMetaExisted -and -not (Test-Path -LiteralPath $metaBackupPath)) {
        Copy-Item -LiteralPath $metaPath -Destination $metaBackupPath -Force
        $script:DesktopMetaBackup = $metaBackupPath
    }

    $appliedId = ''
    if ($script:DesktopMetaExisted) {
        try { $metaObj = Get-Content -LiteralPath $metaPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $metaObj = $null }
        if ($metaObj -and $metaObj.appliedId) { $appliedId = $metaObj.appliedId }
    }
    if (-not $appliedId) { $appliedId = [guid]::NewGuid().ToString('D') }

    $configPath = Join-Path $cfgDir "$appliedId.json"
    $script:DesktopConfigPath = $configPath
    $script:DesktopConfigExisted = Test-Path -LiteralPath $configPath

    $configBackupPath = Join-Path $script:BackupDir 'desktop-config-backup.json'
    if ($script:DesktopConfigExisted -and -not (Test-Path -LiteralPath $configBackupPath)) {
        Copy-Item -LiteralPath $configPath -Destination $configBackupPath -Force
        $script:DesktopConfigBackup = $configBackupPath
        Write-Ok "已备份桌面版配置 → $configBackupPath"
    }

    $entries = Get-DesktopModelEntries
    $config = [ordered]@{
        'inferenceGatewayBaseUrl'   = $script:BaseUrl
        'inferenceGatewayApiKey'    = $script:ApiKey
        'inferenceProvider'         = 'gateway'
        'inferenceCredentialKind'   = 'static'
        'inferenceModels'           = $entries
        'modelDiscoveryEnabled'     = $false
        'defaultModelEffort'        = 'high'
        'auto_include_builtin_models'= $false
        'toolSearchEnabled'         = $false
    }
    $json = $config | ConvertTo-Json -Depth 10
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($configPath, $json, $utf8NoBom)

    $metaOut = [ordered]@{
        appliedId = $appliedId
        entries   = @([ordered]@{ id = $appliedId; name = 'Default' })
    }
    [System.IO.File]::WriteAllText($metaPath, ($metaOut | ConvertTo-Json -Depth 5), $utf8NoBom)

    Write-Ok "已写入 $configPath"
    Write-Host "  provider     = gateway"
    Write-Host "  base url     = $($script:BaseUrl)"
    Write-Host "  discovery    = false"
    Write-Host "  models       = $(($entries | ForEach-Object { $_.name }) -join '、')"
    Write-Host ''
    Write-Warn2 '请完全退出 Claude 桌面版后重新打开，桌面端配置才会生效'
}

function Restore-DesktopConfig {
    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest

    if (-not $script:DesktopConfigTouched) { return }

    if ($script:DesktopConfigExisted -and $script:DesktopConfigBackup -and (Test-Path -LiteralPath $script:DesktopConfigBackup)) {
        Copy-Item -LiteralPath $script:DesktopConfigBackup -Destination $script:DesktopConfigPath -Force
        Write-Ok '桌面版配置已恢复'
    } elseif ((-not $script:DesktopConfigExisted) -and $script:DesktopConfigPath -and (Test-Path -LiteralPath $script:DesktopConfigPath)) {
        Remove-Item -LiteralPath $script:DesktopConfigPath -Force
        Write-Ok '已删除本脚本创建的桌面版配置文件'
    }

    $cfgDir = Split-Path -Parent $script:DesktopConfigPath
    if ($script:DesktopMetaBackup -and (Test-Path -LiteralPath $script:DesktopMetaBackup)) {
        Copy-Item -LiteralPath $script:DesktopMetaBackup -Destination (Join-Path $cfgDir '_meta.json') -Force
        Write-Ok '桌面版 _meta.json 已恢复'
    } elseif (-not $script:DesktopMetaExisted) {
        $metaPath = Join-Path $cfgDir '_meta.json'
        if (Test-Path -LiteralPath $metaPath) { Remove-Item -LiteralPath $metaPath -Force }
    }
}

# ---------------------------------------------------------------- restore

function Invoke-ProviderRestore {
    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest

    Write-Head "恢复默认配置（删除 $script:Provider 相关配置）"

    if (-not (Test-Path -LiteralPath $script:BackupDir)) {
        Die "未找到备份目录：`n  $($script:BackupDir)`n没有可还原的内容——可能尚未安装过，或已经还原过了。"
    }

    $hadConfig = $true
    if (Test-Path -LiteralPath $script:Manifest) {
        $m = Get-Content -LiteralPath $script:Manifest -Raw -Encoding UTF8
        if ($m -match 'original_settings_existed=0') { $hadConfig = $false }
        if ($m -match '(?m)^desktop_config_touched=(\d+)') { $script:DesktopConfigTouched = ($matches[1] -eq '1') }
        if ($m -match '(?m)^desktop_config_existed=(\d+)') { $script:DesktopConfigExisted = ($matches[1] -eq '1') }
        if ($m -match '(?m)^desktop_config_path=(.+)$') { $script:DesktopConfigPath = $matches[1].Trim() }
        if ($m -match '(?m)^desktop_config_backup=(.+)$') { $script:DesktopConfigBackup = $matches[1].Trim() }
        if ($m -match '(?m)^desktop_meta_existed=(\d+)') { $script:DesktopMetaExisted = ($matches[1] -eq '1') }
        if ($m -match '(?m)^desktop_meta_backup=(.+)$') { $script:DesktopMetaBackup = $matches[1].Trim() }
    }

    Write-Host ''
    if ($hadConfig) {
        if (-not (Test-Path -LiteralPath $script:BackupSettings)) { Die "备份已损坏：缺少 $($script:BackupSettings)" }
        Write-Host "  • 用备份恢复 $($script:SettingsPath)"
    } else {
        Write-Host "  • 删除 $($script:SettingsPath)（安装前不存在）"
    }
    Write-Host "  • 删除备份目录 $($script:BackupDir)"
    Write-Host ''

    try { $ans = Read-Host '确认还原? 输入 y 继续，其它任意键取消' }
    catch { Die '无法读取输入（非交互环境），已退出。' }
    if ($ans -notmatch '^[yY]') { Write-Host '已取消，未做任何修改。'; return }

    if ($hadConfig) {
        Copy-Item -LiteralPath $script:BackupSettings -Destination $script:SettingsPath -Force
        Write-Ok 'settings.json 已恢复'
    } elseif (Test-Path -LiteralPath $script:SettingsPath) {
        Remove-Item -LiteralPath $script:SettingsPath -Force
        Write-Ok 'settings.json 已删除（安装前不存在）'
    }

    Restore-DesktopConfig

    Remove-Item -LiteralPath $script:BackupDir -Recurse -Force
    Write-Ok '备份目录已清理'
    Write-Host ''
    Write-Ok '还原完成，配置已回到安装前的状态。'
}

# ---------------------------------------------------------------- selection

function Select-Provider {
    Write-Head '请选择 Provider：'
    $script:OptionMap = [ordered]@{}
    $n = 1
    foreach ($id in $ProviderCatalog.Keys) {
        $cfg = $ProviderCatalog[$id]
        Write-Host ("  {0,2}. {1}" -f $n, $cfg.Display)
        $script:OptionMap["$n"] = $id
        $n++
    }
    Write-Host ''
    $choice = ''
    $attempt = 0
    while ($true) {
        try { $choice = Read-Host "输入 1-$($n - 1)" }
        catch { Die '无法读取输入（非交互环境），已退出（未修改任何文件）。' }
        if ($script:OptionMap.Contains($choice)) { break }
        $attempt++
        if ($attempt -ge 3) { Die '无效选择，已退出（未修改任何文件）。' }
        Write-Warn2 "无效输入，请输入 1-$($n - 1)。"
    }
    $script:Provider = $script:OptionMap[$choice]
}

function Select-Model {
    $cfg = $script:ProviderCfg

    if ($script:Provider -eq 'custom') {
        return $true
    }

    Write-Host ''
    Write-Host '请选择模型：'
    Write-Dim '该平台的全部模型都会写入可选列表，这里只决定默认启动的那一个。'
    $script:OptionMap = [ordered]@{}
    $n = 1
    foreach ($slug in $script:MergedModels) {
        Write-Host ("  {0,2}. {1}" -f $n, $slug)
        $script:OptionMap["$n"] = $slug
        $n++
    }
    Write-Host '  0.  全部模型都加入（默认使用列表第一个）'
    Write-Host '  99. 自定义模型（手动输入 slug）'
    Write-Host '  9.  恢复默认配置'
    Write-Host ''

    $choice = ''
    $attempt = 0
    while ($true) {
        try { $choice = Read-Host "输入 0-$($n - 1) / 99 / 9" }
        catch { Die '无法读取输入（非交互环境），已退出（未修改任何文件）。' }
        if ($choice -in @('0','9','99') -or $script:OptionMap.Contains($choice)) { break }
        $attempt++
        if ($attempt -ge 3) { Die '无效选择，已退出（未修改任何文件）。' }
        Write-Warn2 "无效输入，请输入 0-$($n - 1)、99 或 9。"
    }

    if ($choice -eq '9') { Invoke-ProviderRestore; return $false }
    if ($choice -eq '0') {
        $all = @($script:MergedModels)
        if ($all.Count -gt 0) { $script:ModelSlug = $all[0] }
    } elseif ($choice -eq '99') {
        try { $script:ModelSlug = (Read-Host '请输入自定义模型 slug').Trim() }
        catch { Die '无法读取输入（非交互环境），已退出（未修改任何文件）。' }
        if ($script:ModelSlug -eq '') { Die '模型 slug 不能为空，已退出（未修改任何文件）。' }
    } else {
        $script:ModelSlug = $script:OptionMap[$choice]
    }
    return $true
}

# ---------------------------------------------------------------- main

function Invoke-ClaudeSetup {
    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest

    if (-not $ProviderId) {
        Select-Provider
    } else {
        if (-not $ProviderCatalog.Contains($ProviderId)) {
            Die "未知 Provider：$ProviderId`n可用：$(($ProviderCatalog.Keys -join '、'))"
        }
        $script:Provider = $ProviderId
    }

    $script:ProviderCfg = $ProviderCatalog[$script:Provider]
    Set-ProviderPaths

    if ($script:Provider -eq 'custom') {
        Write-Host ''
        try { $script:BaseUrl = (Read-Host '请输入 Base URL（例如 https://api.example.com/anthropic）').Trim() }
        catch { Die '无法读取输入（非交互环境），已退出（未修改任何文件）。' }
        if ($script:BaseUrl -eq '') { Die 'Base URL 不能为空，已退出（未修改任何文件）。' }
        try { $script:ModelSlug = (Read-Host '请输入模型 slug').Trim() }
        catch { Die '无法读取输入（非交互环境），已退出（未修改任何文件）。' }
        if ($script:ModelSlug -eq '') { Die '模型 slug 不能为空，已退出（未修改任何文件）。' }
    } else {
        $script:BaseUrl = $script:ProviderCfg.BaseUrl
    }

    Write-Head "Claude Code $($script:ProviderCfg.Display) Setup  v$SCRIPT_VERSION"
    Write-Dim  "Claude 目录: $($script:ClaudeHomeDir)"

    Get-ApiKey

    if ($NoDiscover) {
        $script:MergedModels = @($script:ProviderCfg.Models)
    } else {
        Write-Dim '正在检查平台是否有新模型…'
        Update-MergedModels
    }

    if (Select-Model) {
        if (Test-Path -LiteralPath $script:BackupDir) {
            Save-ClaudeConfig '更新配置'
        } else {
            Save-ClaudeConfig '首次安装'
        }
    }
}

try {
    Invoke-ClaudeSetup
} catch {
    if ("$_" -ne $ABORT_SENTINEL) { throw }
    if ($PSCommandPath) { exit 1 }
}
