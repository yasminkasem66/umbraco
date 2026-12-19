#!/usr/bin/env bash
# Deploys the last commit (HEAD) of this repo to a Hugging Face Docker Space.
#
# Usage (from Git Bash):   ./deploy-hf.sh <hf-username>/<space-name>
# Example:                 ./deploy-hf.sh Yasmin1233/NewsPortalDemo
#
# Hugging Face rejects binary files (images) pushed as plain git objects, so instead of pushing
# this repo's history, this sends a one-commit snapshot with images stored via Git LFS and the
# README header Spaces needs. GitHub history is left untouched. Uncommitted changes are NOT sent.
#
# When git asks for credentials: username = your HF username,
# password = an HF access token with "write" permission (huggingface.co/settings/tokens).
set -euo pipefail

HF_REPO="${1:?usage: ./deploy-hf.sh <hf-username>/<space-name>}"
ROOT="$(git rev-parse --show-toplevel)"
REV="$(git -C "$ROOT" rev-parse --short HEAD)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git -C "$ROOT" archive HEAD | tar -x -C "$TMP"
cd "$TMP"

cat > README.md <<'EOF'
---
title: News Portal Demo
emoji: 📰
colorFrom: blue
colorTo: indigo
sdk: docker
app_port: 10000
pinned: false
---

Umbraco news portal demo. Source: https://github.com/yasminkasem66/umbraco
EOF

git init -q -b main
git lfs install --local >/dev/null
git lfs track "*.jpg" "*.jpeg" "*.png" "*.gif" "*.webp" "*.ico" "*.woff" "*.woff2" "*.ttf" >/dev/null
git add -A
git commit -qm "Deploy $REV"
git push --force "https://huggingface.co/spaces/$HF_REPO" main

echo "Pushed $REV to https://huggingface.co/spaces/$HF_REPO, watch the build under its Logs tab."
