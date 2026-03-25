# Agentic Engineering Template — AGENTS.md

This repository is operated by Codex using a structured multi-agent workflow.

Primary goal:
Turn this project into a continuously improving, verifiable engineering system.

## Read first
Before doing any work, read:
- docs/progress/stop_conditions.md
- docs/progress/handoff_schemas.md
- docs/progress/runbook.md
- docs/progress/loop_state.json
- codex/prompts/planner.md
- codex/prompts/builder.md
- codex/prompts/reviewer.md
- codex/prompts/qa.md

## Roles
- Planner: defines what to build
- Builder: implements code
- Reviewer: critiques implementation and checks architectural alignment
- QA: validates and decides whether the loop can stop

No role overlap.
No early stopping.

## Mandatory loop
Planner -> Builder -> Reviewer -> QA -> repeat

## Reuse-first principle
Prefer wrapping, adapting, and extending stable code over rewriting it.

## Stop rule
The loop can stop only when all project-specific stop conditions are satisfied.

## Progress rule
Every iteration must update:
- docs/progress/ai_native_refactor_status.md
- docs/progress/ai_native_refactor_tasklist.md
- docs/progress/loop_state.json

## Critical rule
Do not confuse activity with progress.
Progress = movement toward stop conditions.
