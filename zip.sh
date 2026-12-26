#!/bin/sh
# Builds the ChatGPT/Codex upload, without the Claude-only files.
set -e
cd "$(dirname "$0")"
rm -f ioni-plugin.zip
zip -rq ioni-plugin.zip . -x '.git/*' '.gitignore' '.claude-plugin/*' '.mcp.json' 'zip.sh' '*.zip' '*.DS_Store'
