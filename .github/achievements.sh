#!/usr/bin/env bash
set -euo pipefail

# Metrics v3.34 still requests Projects Classic. Omit only the Manager badge.
image=ghcr.io/lowlighter/metrics@sha256:b8013996b12be3ea049fad2e18db6b31083575a197e43ed63a690a094b9164fb
mkdir -p "$RUNNER_TEMP/renders"
docker run --rm --init --entrypoint sh \
  -v "$RUNNER_TEMP/renders:/renders" \
  -e INPUT_TOKEN -e GITHUB_REPOSITORY -e GITHUB_REPOSITORY_OWNER \
  -e INPUT_USER="$GITHUB_REPOSITORY_OWNER" -e INPUT_BASE= \
  -e INPUT_FILENAME=achievements.svg -e INPUT_OUTPUT_ACTION=none \
  -e INPUT_PLUGIN_ACHIEVEMENTS=yes -e INPUT_PLUGIN_ACHIEVEMENTS_DISPLAY=compact \
  -e INPUT_PLUGIN_FORTUNE=yes "$image" -ec '
    cd /metrics/source/plugins/achievements
    sed -i "/^    projects(/,/^    }/d" queries/achievements.graphql
    sed -i "/^  \/\/Manager$/,/^  }/d" list/users.mjs
    cd /metrics
    exec node source/app/action/index.mjs
  '
card="$RUNNER_TEMP/renders/achievements.svg"
grep -q 'class="achievement ' "$card"
if grep -q 'field error' "$card"; then exit 1; fi
cp "$card" achievements.svg
