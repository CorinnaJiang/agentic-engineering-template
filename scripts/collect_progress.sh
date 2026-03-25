#!/usr/bin/env bash
set -euo pipefail
mkdir -p progress-exports
cp docs/progress/*.json progress-exports/ 2>/dev/null || true
cp docs/progress/*.md progress-exports/ 2>/dev/null || true
echo "Collected progress artifacts."
