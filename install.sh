#!/bin/bash
set -euo pipefail

INSTALL_DIR="${1:-/usr/local/bin}"
BINARY_NAME="privascan"

echo "Building PrivaScan (release)..."
swift build -c release

BINARY_PATH=".build/release/PrivaScan"

if [ ! -f "$BINARY_PATH" ]; then
    echo "Error: Build failed, binary not found at $BINARY_PATH"
    exit 1
fi

echo "Installing to $INSTALL_DIR/$BINARY_NAME..."
mkdir -p "$INSTALL_DIR"
cp "$BINARY_PATH" "$INSTALL_DIR/$BINARY_NAME"
chmod +x "$INSTALL_DIR/$BINARY_NAME"

echo ""
echo "PrivaScan installed to $INSTALL_DIR/$BINARY_NAME"
echo ""
echo "Add to Claude Code config (~/.claude/config.json):"
echo ""
echo '  "mcpServers": {'
echo '    "privascan": {'
echo '      "type": "stdio",'
echo "      \"command\": \"$INSTALL_DIR/$BINARY_NAME\""
echo '    }'
echo '  }'
echo ""
