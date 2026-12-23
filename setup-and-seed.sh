#!/usr/bin/env bash

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

docker compose up -d --build --wait
uv run jupyter execute notebooks/seed-generator.ipynb