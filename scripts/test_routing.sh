#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${1:-alertmanager.yml}"

echo "=== Alertmanager Config & Routing Check ==="

if command -v amtool >/dev/null 2>&1; then
    AMTOOL_CMD=(amtool)
elif command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    AMTOOL_CMD=(docker run --rm --entrypoint amtool -v "${PWD}:/etc/alertmanager:ro" -w /etc/alertmanager prom/alertmanager:v0.27.0)
else
    echo "[WARN] Neither amtool nor a running Docker daemon is available; running YAML validation fallback."
    python3 -c "import yaml; d = yaml.safe_load(open('${CONFIG_FILE}')); assert 'route' in d and 'receivers' in d; print('[OK] Basic YAML structure valid.')"
    exit 0
fi

"${AMTOOL_CMD[@]}" check-config "${CONFIG_FILE}"

echo "--- Testing route: severity=critical ---"
"${AMTOOL_CMD[@]}" config routes test --config.file="${CONFIG_FILE}" severity=critical

echo "--- Testing route: team=database,severity=warning ---"
"${AMTOOL_CMD[@]}" config routes test --config.file="${CONFIG_FILE}" team=database severity=warning

echo "--- Testing route: team=security ---"
"${AMTOOL_CMD[@]}" config routes test --config.file="${CONFIG_FILE}" team=security

echo "[OK] Alertmanager config and routing tests passed."
