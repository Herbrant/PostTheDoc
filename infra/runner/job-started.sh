#!/bin/bash
# Runs before every job, and fails it unless it is the daily job from main. The repository is
# public: a pull request could otherwise ask for this runner in a workflow of its own.
set -euo pipefail

expected="$GITHUB_REPOSITORY/.github/workflows/daily.yml@refs/heads/main"
if [ "$GITHUB_EVENT_NAME" != workflow_dispatch ] || [ "$GITHUB_WORKFLOW_REF" != "$expected" ]; then
  echo "Refused: this runner only accepts $expected" >&2
  # Failing is not enough, steps with `if: always()` would still run: kill the job's process.
  kill -KILL "$PPID"
  exit 1
fi
