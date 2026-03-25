#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

LOOP_STATE="docs/progress/loop_state.json"
MAX_ROUNDS="${MAX_ROUNDS:-20}"

if [ ! -f "$LOOP_STATE" ]; then
  mkdir -p docs/progress
  cat > "$LOOP_STATE" <<EOF
{
  "current_round": 1,
  "current_owner": "planner",
  "last_completed_role": null,
  "qa_passed": false,
  "unmet_conditions": [],
  "next_action": "Run Planner to inspect the repository and generate the first plan packet"
}
EOF
fi

get_json_field() {
  python3 - <<PY
import json
with open("$LOOP_STATE","r",encoding="utf-8") as f:
    data=json.load(f)
print(data.get("$1"))
PY
}

set_loop_state_after_role() {
  local role="$1"
  python3 - <<PY
import json
path = "$LOOP_STATE"
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)
role = "$role"
data["last_completed_role"] = role
if role == "planner":
    data["current_owner"] = "builder"
elif role == "builder":
    data["current_owner"] = "reviewer"
elif role == "reviewer":
    gate_path = "docs/progress/review_gate.json"
    try:
        with open(gate_path, "r", encoding="utf-8") as gf:
            gate = json.load(gf)
        data["current_owner"] = "qa" if gate.get("pass") else "builder"
    except FileNotFoundError:
        data["current_owner"] = "qa"
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
PY
}

sync_from_qa_result() {
  python3 - <<PY
import json
loop_path = "docs/progress/loop_state.json"
qa_path = "docs/progress/qa_result.json"
with open(loop_path, "r", encoding="utf-8") as f:
    loop = json.load(f)
with open(qa_path, "r", encoding="utf-8") as f:
    qa = json.load(f)
loop["last_completed_role"] = "qa"
loop["qa_passed"] = bool(qa.get("pass", False))
loop["unmet_conditions"] = [item.get("condition") for item in qa.get("stop_condition_status", []) if item.get("status") != "pass"]
loop["current_owner"] = "done" if loop["qa_passed"] else qa.get("next_owner", "builder")
loop["current_round"] = int(loop.get("current_round", 1)) + 1
with open(loop_path, "w", encoding="utf-8") as f:
    json.dump(loop, f, indent=2)
PY
}

while true; do
  OWNER="$(get_json_field current_owner)"
  CURRENT_ROUND="$(get_json_field current_round)"
  if [ "$CURRENT_ROUND" -gt "$MAX_ROUNDS" ]; then
    echo "Reached max rounds: $MAX_ROUNDS"
    exit 1
  fi
  if [ "$OWNER" = "done" ]; then
    echo "Loop complete."
    break
  fi
  case "$OWNER" in
    planner|builder|reviewer)
      bash scripts/run_codex_role.sh "$OWNER"
      set_loop_state_after_role "$OWNER"
      ;;
    qa)
      bash scripts/run_codex_role.sh "qa"
      sync_from_qa_result
      ;;
    *)
      echo "Unknown current_owner: $OWNER"
      exit 1
      ;;
  esac
done
