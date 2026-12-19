#!/usr/bin/env bash
set -euo pipefail
engine_url='https://raw.githubusercontent.com/techmsh/codex--custom-setup/main/Linux/claude/claude-code-setup.sh'
source <(curl -fsSL "$engine_url")
claude_setup_main 'huggingface'
