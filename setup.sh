#!/bin/bash
set -euo pipefail

echo "Building PrivaScan..."
cd "$(dirname "$0")"
swift build -c release 2>&1
echo "PrivaScan ready."
