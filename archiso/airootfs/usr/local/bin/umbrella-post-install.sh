#!/usr/bin/env bash
set -euo pipefail

exec sudo /usr/bin/systemctl enable --now ollama.service
