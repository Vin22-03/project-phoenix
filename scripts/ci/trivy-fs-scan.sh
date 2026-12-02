#!/usr/bin/env bash

set -euo pipefail

echo "===== Trivy Security Scan ====="

for component in backend frontend
do
    echo "Scanning $component dependencies"

    trivy fs \
        --scanners vuln \
        --include-dev-deps \
        --severity HIGH,CRITICAL \
        --exit-code 1 \
        --no-progress \
        "app/$component/package-lock.json"
done

echo "Security scan passed"
