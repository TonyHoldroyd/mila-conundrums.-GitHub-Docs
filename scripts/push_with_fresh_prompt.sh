#!/usr/bin/env bash
set -euo pipefail

APP_ROOT="/home/tony/Documents/CM/M/Applications/Conundrums"
GITHUB_USER="TonyHoldroyd"
REPO_NAME="mila-conundrums.-GitHub-Docs"
REMOTE_URL="https://github.com/${GITHUB_USER}/${REPO_NAME}.git"
BRANCH="main"

cd "${APP_ROOT}"
touch ".nojekyll"

git remote set-url origin "${REMOTE_URL}"
git branch -M "${BRANCH}"
git add -A
if ! git diff --cached --quiet; then
  git commit -m "Publish Mila Conundrums Mini App"
fi

echo "Pushing without cached credentials..."
echo "Username: ${GITHUB_USER}"
echo "Password: paste a PAT with Contents Read/Write (classic 'repo' or fine-grained Contents: Read & write)"
git -c credential.helper= push -u origin "${BRANCH}"

echo ""
echo "Push succeeded to ${REMOTE_URL}"
echo "GitHub Pages URL: https://${GITHUB_USER}.github.io/${REPO_NAME}/app/index.html"
