#!/usr/bin/env bash
set -euo pipefail

APP_ROOT="/home/tony/Documents/CM/M/Applications/Conundrums"
MSG="${1:-Update conundrums content}"

cd "${APP_ROOT}"

git add -A

if git diff --cached --quiet; then
  echo "No changes to commit in ${APP_ROOT}."
  exit 0
fi

git commit -m "${MSG}"
git push

echo "Pushed changes to GitHub. GitHub Pages will reflect updates shortly."
