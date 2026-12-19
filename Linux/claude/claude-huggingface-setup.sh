#!/usr/bin/env bash
set -euo pipefail
engine_url='https://raw.githubusercontent.com/Libra-Msh-October/codex-or-claude-setup-scripts/main/Linux/claude/claude-code-setup.sh'
source <(curl -fsSL "$engine_url")
claude_setup_main 'huggingface'
