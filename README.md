# Agentic Engineering Template

A reusable engineering template for Codex-driven multi-agent development.

## What this is
This template turns a normal code repository into a structured AI engineering system with:
- Planner / Builder / Reviewer / QA role separation
- repo-local operating rules via `AGENTS.md`
- progress artifacts and handoff schemas
- stop-condition-driven iteration
- optional GitLab CI integration
- optional strategy queue and graph-aware planning

## Core workflow
Planner -> Builder -> Reviewer -> QA -> repeat

## Quick start
1. Copy this template into a new repository.
2. Edit:
   - `AGENTS.md`
   - `docs/progress/stop_conditions.md`
   - build/test commands in scripts and CI
3. Initialize the loop:
   - confirm `docs/progress/loop_state.json`
   - run Planner first
4. Start the loop:
   ```bash
   chmod +x scripts/run_codex_role.sh
   chmod +x scripts/run_codex_loop.sh
   ./scripts/run_codex_loop.sh
   ```

## Recommended adaptation points
- project mission
- stop conditions
- build/test commands
- CI image/runtime
- architecture docs
- strategy queue inputs

## Optional GitLab integration
Use `.gitlab-ci.yml` to make build/test the objective source of truth.
Suggested usage:
- Codex: planning, coding, reviewing
- GitLab CI: build, lint, typecheck, test
- QA agent: reads CI results and decides whether the loop can stop
