#!/usr/bin/env bash
# Run the launder HTML-sanitization proof in a pinned Python image against the
# real nh3 (ammonia) engine. No host ports are published.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim sh -c \
  "pip install -q --no-cache-dir -r requirements.txt && python3 -I tests/test_launder.py"
