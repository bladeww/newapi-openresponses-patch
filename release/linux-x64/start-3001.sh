#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export PORT=3001
exec ./new-api-patched
