#!/bin/bash
set -euo pipefail

# ============================================
# Claude Code shared setup engine - Linux/macOS
# Version: 1.1.0
# License: MIT
# Copyright (c) 2026 msh (https://github.com/techmsh)
#
# Used by the per-provider wrapper scripts:
#   source <(curl -fsSL "$engine_url")
#   claude_setup_main 'longcat'
#
# Can also be run directly, in which case it shows a provider menu.
# ============================================

export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

SCRIPT_VERSION="1.1.0"
ENGINE_URL="https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-code-setup.sh"

# ---------------------------------------------------------------- color helpers

if [[ -t 1 ]]; then
    C_GREEN='\033[0;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[0;31m'
    C_WHITE='\033[1;37m'; C_DIM='\033[2;37m'; C_RESET='\033[0m'
else
    C_GREEN=''; C_YELLOW=''; C_RED=''; C_WHITE=''; C_DIM=''; C_RESET=''
fi

write_ok()    { echo -e "${C_GREEN}[OK]${C_RESET} $*"; }
write_warn()  { echo -e "${C_YELLOW}[!]${C_RESET}  $*"; }
write_head()  { echo ''; echo -e "${C_WHITE}$*${C_RESET}"; }
write_dim()   { echo -e "${C_DIM}$*${C_RESET}"; }
die() { echo ''; echo -e "${C_RED}[X] $*${C_RESET}"; exit 1; }

# ---------------------------------------------------------------- dependencies

HAS_JQ=0
HAS_PYTHON=0
PYTHON_BIN=""

check_dependencies() {
    if command -v jq &>/dev/null; then HAS_JQ=1; fi
    if command -v python3 &>/dev/null && python3 -c 'import json' &>/dev/null; then
        HAS_PYTHON=1; PYTHON_BIN="python3"
    elif command -v python &>/dev/null && python -c 'import json' &>/dev/null; then
        HAS_PYTHON=1; PYTHON_BIN="python"
    fi
}

require_json_tool() {
    if [[ $HAS_JQ -eq 0 && $HAS_PYTHON -eq 0 ]]; then
        die "未找到 jq 或 Python，无法合并 settings.json。请先安装其一（例如：brew install jq 或 apt install jq），然后重试。"
    fi
}

# ---------------------------------------------------------------- provider catalog

PROVIDER_ORDER=(deepseek longcat glm kimi minimax qwen openrouter fireworks novita huggingface stepfun xiaomi custom)

provider_display() {
    case "$1" in
        deepseek) echo 'DeepSeek' ;;
        longcat) echo 'LongCat' ;;
        glm) echo 'GLM' ;;
        kimi) echo 'Kimi' ;;
        minimax) echo 'MiniMax' ;;
        qwen) echo 'Qwen' ;;
        openrouter) echo 'OpenRouter' ;;
        fireworks) echo 'Fireworks AI' ;;
        novita) echo 'Novita AI' ;;
        huggingface) echo 'Hugging Face' ;;
        stepfun) echo 'StepFun' ;;
        xiaomi) echo 'Xiaomi MiMo' ;;
        custom) echo '自定义' ;;
        *) echo "$1" ;;
    esac
}

provider_base_url() {
    case "$1" in
        deepseek) echo 'https://api.deepseek.com/anthropic' ;;
        longcat) echo 'https://api.longcat.chat/anthropic' ;;
        glm) echo 'https://open.bigmodel.cn/api/anthropic' ;;
        kimi) echo 'https://api.moonshot.cn/anthropic' ;;
        minimax) echo 'https://api.minimax.cn/anthropic' ;;
        qwen) echo 'https://dashscope.aliyuncs.com/apps/anthropic' ;;
        openrouter) echo 'https://openrouter.ai/api' ;;
        fireworks) echo 'https://api.fireworks.ai/inference' ;;
        novita) echo 'https://api.novita.ai/anthropic' ;;
        huggingface) echo 'https://router.huggingface.co' ;;
        stepfun) echo 'https://api.stepfun.com/step_plan' ;;
        xiaomi) echo 'https://api.xiaomimimo.com/anthropic' ;;
        custom) echo '' ;;
        *) echo '' ;;
    esac
}

provider_key_env() {
    case "$1" in
        deepseek) echo 'DEEPSEEK_API_KEY' ;;
        longcat) echo 'LONGCAT_API_KEY' ;;
        glm) echo 'GLM_API_KEY' ;;
        kimi) echo 'MOONSHOT_API_KEY' ;;
        minimax) echo 'MINIMAX_API_KEY' ;;
        qwen) echo 'DASHSCOPE_API_KEY' ;;
        openrouter) echo 'OPENROUTER_API_KEY' ;;
        fireworks) echo 'FIREWORKS_API_KEY' ;;
        novita) echo 'NOVITA_API_KEY' ;;
        huggingface) echo 'HF_TOKEN' ;;
        stepfun) echo 'STEPFUN_API_KEY' ;;
        xiaomi) echo 'XIAOMI_API_KEY' ;;
        *) echo '' ;;
    esac
}

provider_key_env_alt() {
    if [[ "$1" == "glm" ]]; then echo 'ZHIPU_API_KEY'; else echo ''; fi
}

provider_models() {
    case "$1" in
        deepseek) echo 'deepseek-chat deepseek-reasoner deepseek-coder deepseek-v3 deepseek-r1 deepseek-flash deepseek-v4-pro' ;;
        longcat) echo 'LongCat-2.5 LongCat-2.6-Flash-Preview' ;;
        glm) echo 'glm-5.3 glm-5.3-flash glm-5.3-turbo glm-5.2 glm-5.1 glm-4.6 glm-4.6v glm-4.5 glm-4.5v glm-4.5-air glm-4.5-flash glm-4v-plus' ;;
        kimi) echo 'kimi-k3.1-pro kimi-k3.1-pro-highspeed kimi-k2.7-code kimi-k2.7-code-highspeed kimi-k2.6 kimi-k3' ;;
        minimax) echo 'MiniMax-M3.1-Flash MiniMax-M3 MiniMax-M2.7' ;;
        qwen) echo 'qwen3.8-max qwen3.7-plus qwen3.8-flash qwen3.8-omni-flash' ;;
        openrouter) echo 'anthropic/claude-sonnet-5.5 anthropic/claude-opus-5 openai/gpt-6.1-sol google/gemini-3.1-pro-preview x-ai/grok-4.7 deepseek/deepseek-v4-pro qwen/qwen3.8-max-0902 moonshotai/kimi-k3 minimax/minimax-m3 z-ai/glm-5.3 nvidia/nemotron-3-super-120b-a12b meta/muse-spark-1.2' ;;
        fireworks) echo 'accounts/fireworks/routers/glm-5p3-spot accounts/fireworks/routers/kimi-latest accounts/fireworks/routers/glm-fast-latest accounts/fireworks/routers/glm-latest accounts/fireworks/routers/kimi-fast-latest accounts/fireworks/routers/minimax-latest accounts/fireworks/routers/deepseek-flash-latest accounts/fireworks/routers/deepseek-v4p1-flash-spot' ;;
        novita) echo 'qwen/qwen3.8-max qwen/qwen3.8-27b qwen/qwen3.8-flash qwen/qwen3.8-2.4t-a95b tencent/hy4-preview zai-org/glm-5.3 zai-org/glm-5.3-flash apodex/apodex-1.1-mini' ;;
        huggingface) echo 'openai/gpt-oss-20b openai/gpt-oss-120b tencent/Hy4-preview tencent/Hy3 meta-llama/Llama-3.3-70B-Instruct meta-llama/Llama-3.1-8B-Instruct google/gemma-3-27b-it' ;;
        stepfun) echo 'step-3.7-flash step-5-preview' ;;
        xiaomi) echo 'mimo-v2.6-flash mimo-v2.6-pro mimo-v2.6-pro-ultraspeed' ;;
        *) echo '' ;;
    esac
}

provider_has_flag() {
    case "$1:$2" in
        huggingface:dual-key|openrouter:clear-api-key|fireworks:tool-search) return 0 ;;
        *) return 1 ;;
    esac
}

# ---------------------------------------------------------------- globals / paths

PROVIDER=""
MODEL_SLUG=""
API_KEY=""
BASE_URL=""

if [[ -n "${CLAUDE_CONFIG_DIR:-}" ]]; then
    CLAUDE_HOME_DIR="$CLAUDE_CONFIG_DIR"
else
    CLAUDE_HOME_DIR="${HOME}/.claude"
fi
SETTINGS_PATH="$CLAUDE_HOME_DIR/settings.json"
BACKUP_DIR=""
BACKUP_SETTINGS=""
MANIFEST=""

set_provider_paths() {
    BACKUP_DIR="$CLAUDE_HOME_DIR/backup-$PROVIDER"
    BACKUP_SETTINGS="$BACKUP_DIR/settings.json"
    MANIFEST="$BACKUP_DIR/manifest.txt"
}

# ---------------------------------------------------------------- key handling

get_existing_token() {
    [[ -f "$SETTINGS_PATH" ]] || return 0
    require_json_tool
    if [[ $HAS_JQ -eq 1 ]]; then
        jq -r '.env.ANTHROPIC_AUTH_TOKEN // empty' "$SETTINGS_PATH" 2>/dev/null || true
    else
        "$PYTHON_BIN" - "$SETTINGS_PATH" <<'PY' 2>/dev/null || true
import json, sys
try:
    d = json.load(open(sys.argv[1], encoding='utf-8'))
except Exception:
    d = {}
print((d.get('env') or {}).get('ANTHROPIC_AUTH_TOKEN', ''))
PY
    fi
}

get_api_key() {
    [[ -n "$API_KEY" ]] && return 0

    local ke kalt
    ke="$(provider_key_env "$PROVIDER")"
    kalt="$(provider_key_env_alt "$PROVIDER")"

    if [[ -n "$ke" && -n "${!ke:-}" ]]; then
        API_KEY="${!ke}"
        write_ok "使用环境变量 $ke 提供的 API key，跳过询问。"
        return 0
    fi
    if [[ -n "$kalt" && -n "${!kalt:-}" ]]; then
        API_KEY="${!kalt}"
        write_ok "使用环境变量 $kalt 提供的 API key，跳过询问。"
        return 0
    fi

    local existing
    existing="$(get_existing_token)"
    if [[ -n "$existing" ]]; then
        API_KEY="$existing"
        write_ok '复用现有 settings.json 中的 ANTHROPIC_AUTH_TOKEN。'
        return 0
    fi

    local attempt=0
    while [[ -z "$API_KEY" ]]; do
        read -rp "请输入 API key: " API_KEY
        API_KEY="${API_KEY// /}"
        if [[ -z "$API_KEY" ]]; then
            attempt=$((attempt + 1))
            if [[ $attempt -ge 3 ]]; then
                die "未能获得有效的 API key，已退出（未修改任何文件）。"
            fi
            write_warn "API key 不能为空。"
        fi
    done
}

# ---------------------------------------------------------------- settings merge

merge_settings() {
    require_json_tool
    local tmp="${SETTINGS_PATH}.${PROVIDER}-tmp"

    if [[ ! -f "$SETTINGS_PATH" ]]; then
        echo '{}' > "$tmp"
    else
        cp -f "$SETTINGS_PATH" "$tmp"
    fi

    local dual=false clear=false tool=false
    provider_has_flag "$PROVIDER" dual-key && dual=true
    provider_has_flag "$PROVIDER" clear-api-key && clear=true
    provider_has_flag "$PROVIDER" tool-search && tool=true

    if [[ $HAS_JQ -eq 1 ]]; then
        jq --arg b "$BASE_URL" --arg t "$API_KEY" --arg m "$MODEL_SLUG" \
           --argjson dual "$dual" --argjson clear "$clear" --argjson tool "$tool" '
            (.env // {}) as $e
            | . + {
                env: ($e + {ANTHROPIC_BASE_URL:$b, ANTHROPIC_AUTH_TOKEN:$t, ANTHROPIC_MODEL:$m}
                     + (if $dual then {ANTHROPIC_API_KEY:$t} else {} end)
                     + (if $clear then {ANTHROPIC_API_KEY:""} else {} end)
                     + (if $tool then {ENABLE_TOOL_SEARCH:"true"} else {} end)),
                model: $m
            }' "$tmp" > "${tmp}.out" || { rm -f "$tmp" "${tmp}.out"; die '合并 settings.json 失败。'; }
        mv -f "${tmp}.out" "$tmp"
        jq empty "$tmp" || { rm -f "$tmp"; die '生成的 settings.json 未通过校验，已中止（原文件未被修改）。'; }
    else
        "$PYTHON_BIN" - "$tmp" "$BASE_URL" "$API_KEY" "$MODEL_SLUG" "$dual" "$clear" "$tool" <<'PY' || { rm -f "$tmp"; die '合并 settings.json 失败。'; }
import json, os, sys
path, base, token, model, dual, clear, tool = sys.argv[1:8]
try:
    with open(path, encoding='utf-8') as f:
        data = json.load(f)
except Exception:
    data = {}
if not isinstance(data, dict):
    data = {}
env = data.get('env') or {}
if not isinstance(env, dict):
    env = {}
env['ANTHROPIC_BASE_URL'] = base
env['ANTHROPIC_AUTH_TOKEN'] = token
env['ANTHROPIC_MODEL'] = model
if dual == 'true':
    env['ANTHROPIC_API_KEY'] = token
if clear == 'true':
    env['ANTHROPIC_API_KEY'] = ''
if tool == 'true':
    env['ENABLE_TOOL_SEARCH'] = 'true'
data['env'] = env
data['model'] = model
with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write('\n')
PY
        "$PYTHON_BIN" -c "import json,sys; json.load(open(sys.argv[1],encoding='utf-8'))" "$tmp" || { rm -f "$tmp"; die '生成的 settings.json 未通过校验，已中止（原文件未被修改）。'; }
    fi

    mv -f "$tmp" "$SETTINGS_PATH"
}

# ---------------------------------------------------------------- Claude Desktop (3P) hint

show_desktop_hint() {
    local dir=''
    if [[ -d "$HOME/Library/Application Support/Claude-3p/configLibrary" ]]; then
        dir="$HOME/Library/Application Support/Claude-3p/configLibrary"
    elif [[ -d "/etc/claude-desktop" ]]; then
        dir='/etc/claude-desktop'
    fi
    [[ -n "$dir" ]] || return 0

    local ke
    ke="$(provider_key_env "$PROVIDER")"
    write_head 'Claude 桌面版（3P 模式）'
    write_dim "检测到桌面端配置目录：$dir"
    write_warn 'Linux/macOS 的桌面端配置不在本安装器自动写入范围内，请按以下要点手动配置：'
    echo "  inferenceProvider       = gateway"
    echo "  inferenceGatewayBaseUrl = $BASE_URL"
    echo "  modelDiscoveryEnabled   = false"
    echo "  toolSearchEnabled       = false"
    echo "  inferenceModels         = [{\"name\":\"$MODEL_SLUG\",\"labelOverride\":\"$MODEL_SLUG\"}]"
    [[ -n "$ke" ]] && echo "  密钥请使用你的 $ke 值"
    echo ''
}

# ---------------------------------------------------------------- install / switch

save_claude_config() {
    local title="$1"
    write_head "$title（目标模型：$MODEL_SLUG）"

    get_api_key

    mkdir -p "$CLAUDE_HOME_DIR" "$BACKUP_DIR"

    local orig_existed=0
    if [[ -f "$SETTINGS_PATH" ]]; then
        orig_existed=1
    fi
    if [[ -f "$BACKUP_SETTINGS" ]]; then
        write_dim "沿用已有备份 $BACKUP_SETTINGS"
    elif [[ $orig_existed -eq 1 ]]; then
        cp -f "$SETTINGS_PATH" "$BACKUP_SETTINGS"
        write_ok "已备份 settings.json → $BACKUP_SETTINGS"
    else
        write_warn "未找到 settings.json，将创建新文件"
    fi
    local orig_for_manifest=0
    if [[ -f "$BACKUP_SETTINGS" || $orig_existed -eq 1 ]]; then
        orig_for_manifest=1
    fi

    merge_settings

    {
        echo "script_version=$SCRIPT_VERSION"
        echo "installed_at=$(date '+%Y-%m-%d %H:%M:%S')"
        echo "provider=$PROVIDER"
        echo "original_settings_existed=$orig_for_manifest"
        echo "model_slug=$MODEL_SLUG"
        echo "base_url=$BASE_URL"
        echo "claude_home=$CLAUDE_HOME_DIR"
    } > "$MANIFEST"

    write_ok "已写入 $SETTINGS_PATH"
    write_head '已写入的配置'
    echo "  env.ANTHROPIC_BASE_URL   = \"$BASE_URL\""
    echo "  env.ANTHROPIC_AUTH_TOKEN = (已写入)"
    echo "  env.ANTHROPIC_MODEL      = \"$MODEL_SLUG\""
    echo "  model                    = \"$MODEL_SLUG\""
    write_ok 'settings.json 是合法 JSON'
    echo ''
    write_ok '安装完成。重新启动 Claude Code 即可生效。'
    echo ''
    write_dim "原配置已备份到 $BACKUP_DIR"
    echo '再次运行本脚本可切换模型，选 9 可恢复到安装前的配置：'
    echo ''
    echo "  curl -fsSL $ENGINE_URL | bash"
    echo ''

    show_desktop_hint
}

# ---------------------------------------------------------------- restore

do_restore() {
    write_head "恢复默认配置（删除 $PROVIDER 相关配置）"

    if [[ ! -d "$BACKUP_DIR" ]]; then
        die "未找到备份目录：\n  $BACKUP_DIR\n没有可还原的内容——可能尚未安装过，或已经还原过了。"
    fi

    local had_config=1
    if [[ -f "$MANIFEST" ]]; then
        if grep -q "original_settings_existed=0" "$MANIFEST" 2>/dev/null; then
            had_config=0
        fi
    fi

    echo ''
    if [[ $had_config -eq 1 ]]; then
        if [[ ! -f "$BACKUP_SETTINGS" ]]; then
            die "备份已损坏：缺少 $BACKUP_SETTINGS"
        fi
        echo "  • 用备份恢复 $SETTINGS_PATH"
    else
        echo "  • 删除 $SETTINGS_PATH（安装前不存在）"
    fi
    echo "  • 删除备份目录 $BACKUP_DIR"
    echo ''

    read -rp "确认还原? 输入 y 继续，其它任意键取消: " ans
    if [[ ! "$ans" =~ ^[yY]$ ]]; then
        echo '已取消，未做任何修改。'
        return
    fi

    if [[ $had_config -eq 1 ]]; then
        cp -f "$BACKUP_SETTINGS" "$SETTINGS_PATH"
        write_ok 'settings.json 已恢复'
    elif [[ -f "$SETTINGS_PATH" ]]; then
        rm -f "$SETTINGS_PATH"
        write_ok 'settings.json 已删除（安装前不存在）'
    fi

    rm -rf "$BACKUP_DIR"
    write_ok '备份目录已清理'
    echo ''
    write_ok '还原完成，配置已回到安装前的状态。'
}

# ---------------------------------------------------------------- selection

select_provider() {
    write_head '请选择 Provider：'
    local -a opts=()
    local n=1
    local id
    for id in "${PROVIDER_ORDER[@]}"; do
        printf "  %2d. %s\n" "$n" "$(provider_display "$id")"
        opts+=("$id")
        n=$((n + 1))
    done
    echo ''

    local choice attempt=0
    while true; do
        read -rp "输入 1-$((n - 1)): " choice
        if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice < n )); then
            PROVIDER="${opts[$((choice - 1))]}"
            return 0
        fi
        attempt=$((attempt + 1))
        if [[ $attempt -ge 3 ]]; then
            die "无效选择，已退出（未修改任何文件）。"
        fi
        write_warn "无效输入，请输入 1-$((n - 1))。"
    done
}

select_model() {
    if [[ "$PROVIDER" == "custom" ]]; then
        echo ''
        read -rp '请输入 Base URL（例如 https://api.example.com/anthropic）: ' BASE_URL
        BASE_URL="${BASE_URL// /}"
        [[ -n "$BASE_URL" ]] || die 'Base URL 不能为空，已退出（未修改任何文件）。'
        read -rp '请输入模型 slug: ' MODEL_SLUG
        MODEL_SLUG="${MODEL_SLUG// /}"
        [[ -n "$MODEL_SLUG" ]] || die '模型 slug 不能为空，已退出（未修改任何文件）。'
        return 0
    fi

    echo ''
    echo '请选择模型：'
    local -a opts=()
    local n=1 slug
    for slug in $(provider_models "$PROVIDER"); do
        printf "  %2d. %s\n" "$n" "$slug"
        opts+=("$slug")
        n=$((n + 1))
    done
    echo '  99. 自定义模型（手动输入 slug）'
    echo '  9.  恢复默认配置'
    echo ''

    local choice attempt=0
    while true; do
        read -rp "输入 1-$((n - 1)) / 99 / 9: " choice
        if [[ "$choice" == "9" || "$choice" == "99" ]]; then
            break
        fi
        if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice < n )); then
            MODEL_SLUG="${opts[$((choice - 1))]}"
            break
        fi
        attempt=$((attempt + 1))
        if [[ $attempt -ge 3 ]]; then
            die "无效选择，已退出（未修改任何文件）。"
        fi
        write_warn "无效输入，请输入 1-$((n - 1))、99 或 9。"
    done

    if [[ "$choice" == "9" ]]; then
        do_restore
        return 1
    fi
    if [[ "$choice" == "99" ]]; then
        read -rp "请输入自定义模型 slug: " MODEL_SLUG
        MODEL_SLUG="${MODEL_SLUG// /}"
        [[ -n "$MODEL_SLUG" ]] || die '模型 slug 不能为空，已退出（未修改任何文件）。'
    fi
    return 0
}

# ---------------------------------------------------------------- main

claude_setup_main() {
    local requested="${1:-}"
    check_dependencies

    if [[ -z "$requested" ]]; then
        select_provider
    else
        local found=0 id
        for id in "${PROVIDER_ORDER[@]}"; do
            if [[ "$id" == "$requested" ]]; then found=1; break; fi
        done
        if [[ $found -eq 0 ]]; then
            die "未知 Provider：$requested\n可用：$(printf '%s ' "${PROVIDER_ORDER[@]}")"
        fi
        PROVIDER="$requested"
    fi

    set_provider_paths
    BASE_URL="$(provider_base_url "$PROVIDER")"

    write_head "Claude Code $(provider_display "$PROVIDER") Setup  v${SCRIPT_VERSION}"
    write_dim "Claude 目录: $CLAUDE_HOME_DIR"

    if select_model; then
        if [[ -d "$BACKUP_DIR" ]]; then
            save_claude_config '更新配置'
        else
            save_claude_config '首次安装'
        fi
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    claude_setup_main "${1:-}"
fi
