#!/usr/bin/env bash
set -euo pipefail

# --- Top Configuration ---
# Replace "YOUR_ACTUAL_GITHUB_USERNAME" with your GitHub account name,
# or set to "auto" after running `gh auth login`.
GITHUB_USER="TonyHoldroyd"
REPO_NAME="${REPO_NAME:-mila-conundrums}"

BUTTON_TEXT="${BUTTON_TEXT:-Conundrum}"
BOT_TOKEN="${1:-${TELEGRAM_BOT_TOKEN:-}}"
CHAT_ID="${2:-${CHAT_ID:-}}"

if [[ "${GITHUB_USER}" == "auto" || -z "${GITHUB_USER}" ]]; then
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    DETECTED_USER="$(gh api user -q .login 2>/dev/null || true)"
    if [ -n "${DETECTED_USER}" ]; then
      GITHUB_USER="${DETECTED_USER}"
      echo "Detected GitHub username via gh: ${GITHUB_USER}"
    fi
  fi
fi

if [[ -z "${GITHUB_USER}" || "${GITHUB_USER}" == "auto" || "${GITHUB_USER}" == "YOUR_ACTUAL_GITHUB_USERNAME" || "${GITHUB_USER}" == "YOUR_GITHUB_USERNAME" ]]; then
  echo "Error: set GITHUB_USER at the top of set_telegram_menu_button.sh or run 'gh auth login'." >&2
  exit 1
fi

MINI_APP_URL="https://${GITHUB_USER}.github.io/${REPO_NAME}/app/index.html"

if [[ -z "${BOT_TOKEN}" || "${BOT_TOKEN}" == "YOUR_TELEGRAM_BOT_TOKEN" ]]; then
  echo "Error: pass your real Telegram bot token from @BotFather." >&2
  echo "Usage: ./set_telegram_menu_button.sh <REAL_BOT_TOKEN> [OPTIONAL_CHAT_ID]" >&2
  exit 1
fi

if [[ "${MINI_APP_URL}" != https://* ]]; then
  echo "Error: Telegram Mini App URLs must use HTTPS: ${MINI_APP_URL}" >&2
  exit 1
fi

echo "Calling setChatMenuButton for: ${MINI_APP_URL}"

python3 - <<'PYEOF' "${BOT_TOKEN}" "${BUTTON_TEXT}" "${MINI_APP_URL}" "${CHAT_ID}"
import json
import sys
import urllib.error
import urllib.request

token, text, url, chat_id = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
api_url = f"https://api.telegram.org/bot{token}/setChatMenuButton"

body = {
    "menu_button": {
        "type": "web_app",
        "text": text,
        "web_app": {"url": url},
    }
}
if chat_id.strip():
    body["chat_id"] = int(chat_id.strip())

data = json.dumps(body).encode("utf-8")
req = urllib.request.Request(
    api_url,
    data=data,
    headers={"Content-Type": "application/json"},
    method="POST",
)

try:
    with urllib.request.urlopen(req, timeout=20) as resp:
        result_text = resp.read().decode("utf-8")
except urllib.error.HTTPError as exc:
    result_text = exc.read().decode("utf-8", errors="replace")
except urllib.error.URLError as exc:
    print(f"Network/TLS error calling Telegram API: {exc.reason}", file=sys.stderr)
    sys.exit(1)

print("Telegram API response:", result_text)
parsed = json.loads(result_text)
if not parsed.get("ok"):
    sys.exit(1)

print(f"Menu button ('{text}') is now linked to {url}")
PYEOF
