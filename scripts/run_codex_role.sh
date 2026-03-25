#!/usr/bin/env bash
set -euo pipefail

ROLE="${1:-}"
if [ -z "$ROLE" ]; then
  echo "Usage: $0 <planner|builder|reviewer|qa>"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PROMPT_FILE="codex/prompts/${ROLE}.md"

if [ ! -f "$PROMPT_FILE" ]; then
  echo "Missing prompt file: $PROMPT_FILE"
  exit 1
fi

if [ ! -f "AGENTS.md" ]; then
  echo "Missing AGENTS.md in repo root"
  exit 1
fi

COMMON_INSTRUCTION=$(cat <<EOF
Read AGENTS.md first.

Then read:
- docs/progress/stop_conditions.md
- docs/progress/handoff_schemas.md
- docs/progress/runbook.md
- docs/progress/loop_state.json
- docs/progress/ai_native_refactor_status.md
- docs/progress/ai_native_refactor_tasklist.md

Now act ONLY as the ${ROLE^^} role.

Follow codex/prompts/${ROLE}.md strictly.
Update all required progress artifacts.
Do not switch roles.
EOF
)

codex "$COMMON_INSTRUCTION"
