#!/usr/bin/env bash
set -euo pipefail

APP_ROOT="/home/tony/Documents/CM/M/Applications/Conundrums"
GITHUB_USER="TonyHoldroyd"
REPO_NAME="mila-conundrums"
BRANCH="main"
COMMIT_MSG="Publish Mila Conundrums Mini App"

if [[ -z "${GITHUB_USER}" || "${GITHUB_USER}" == "YOUR_GITHUB_USERNAME" ]]; then
  echo "Error: replace YOUR_GITHUB_USERNAME with your GitHub username first." >&2
  exit 1
fi

REMOTE_URL="https://github.com/${GITHUB_USER}/${REPO_NAME}.git"

touch "${APP_ROOT}/.nojekyll"
cd "${APP_ROOT}"

if [ ! -d ".git" ]; then
  git init -b "${BRANCH}"
fi

if [ -z "$(git config user.name || true)" ]; then
  git config user.name "${GITHUB_USER}"
fi
if [ -z "$(git config user.email || true)" ]; then
  git config user.email "${GITHUB_USER}@users.noreply.github.com"
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "${REMOTE_URL}"
else
  git remote add origin "${REMOTE_URL}"
fi

git add -A
if ! git diff --cached --quiet; then
  git commit -m "${COMMIT_MSG}"
fi

git push -u origin "${BRANCH}"

echo "Pushed to ${REMOTE_URL}"
echo "Next: open https://github.com/${GITHUB_USER}/${REPO_NAME}/settings/pages"
echo "Set Source -> 'Deploy from a branch', Branch -> '${BRANCH}', Folder -> '/ (root)', then Save."
echo "Your Mini App URL will be: https://${GITHUB_USER}.github.io/${REPO_NAME}/app/index.html"
