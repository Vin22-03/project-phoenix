#!/usr/bin/env bash

set -euo pipefail

echo "===== Environment Verification ====="

echo "Hostname: $(hostname)"
echo "User: $(whoami)"

for tool in node npm git java; do
    if command -v "$tool" >/dev/null 2>&1; then
        echo "[PASS] $tool is installed"
    else
        echo "[FAIL] $tool is missing"
        exit 1
    fi
done

node --version
npm --version
git --version
java -version

echo "Environment verification successful"
