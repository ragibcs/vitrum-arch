#!/usr/bin/env bash
# Vitrum — Safe Updater Wrapper (Updates core configs & themes while keeping user overrides!)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/scripts/vitrum" update "$@"
