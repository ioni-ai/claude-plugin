#!/bin/sh
# Builds the ChatGPT/Codex upload from openai/ and the shared skills.
set -e
cd "$(dirname "$0")"
rm -f ioni-plugin.zip
(cd openai && zip -rq ../ioni-plugin.zip . -x '*.DS_Store')
(cd plugin && zip -rq ../ioni-plugin.zip README.md skills -x '*.DS_Store')
