#!/usr/bin/env bash
set -euo pipefail

APP_ROOT="/home/tony/Documents/CM/M/Applications/Conundrums"
SCRIPTS_DIR="${APP_ROOT}/scripts"
GITHUB_USER="TonyHoldroyd"
REPO_NAME="mila-conundrums.-GitHub-Docs"
REMOTE_URL="https://github.com/${GITHUB_USER}/${REPO_NAME}.git"
BRANCH="main"

# 1. Clear cached GitHub HTTPS credentials so Git prompts with a fresh token
if [ -f "${HOME}/.git-credentials" ]; then
  sed -i '/github\.com/d' "${HOME}/.git-credentials"
fi
printf "protocol=https\nhost=github.com\n" | git credential reject >/dev/null 2>&1 || true

# 2. If .git was accidentally initialized inside scripts/, clean it up
if [ -d "${SCRIPTS_DIR}/.git" ] && [ "${APP_ROOT}" != "${SCRIPTS_DIR}" ]; then
  rm -rf "${SCRIPTS_DIR}/.git"
  echo "Removed stray .git inside ${SCRIPTS_DIR}"
fi

# 3. Initialize Git at the Conundrums root so app/, data/, audio/, and scripts/ are all included
touch "${APP_ROOT}/.nojekyll"
cd "${APP_ROOT}"

if [ ! -d ".git" ]; then
  git init -b "${BRANCH}"
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "${REMOTE_URL}"
else
  git remote add origin "${REMOTE_URL}"
fi

git add -A
if ! git diff --cached --quiet; then
  git commit -m "Publish Mila Conundrums Mini App"
fi

echo "Pushing ${APP_ROOT} to ${REMOTE_URL} (enter 'TonyHoldroyd' and a valid PAT when prompted)..."
git push -u origin "${BRANCH}"

echo ""
echo "Push succeeded."
echo "GitHub Pages URL (once Pages is enabled on branch '${BRANCH}', folder '/'):"
echo "  https://${GITHUB_USER}.github.io/${REPO_NAME}/app/index.html"
