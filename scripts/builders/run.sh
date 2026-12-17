#!/usr/bin/env bash
set -euo pipefail
B="$(cd "$(dirname "$0")" && pwd)"
source "$B/common.sh"
cd "$PROJECT_DIR"
source "$B/$PROJECT_TYPE.sh"
