#!/usr/bin/env bash
set -euo pipefail

VENV_NAME="${1:-conundrums-env}"
WORKON_HOME="${WORKON_HOME:-${HOME}/.virtualenvs}"
VENV_DIR="${WORKON_HOME}/${VENV_NAME}"
APP_ROOT="/home/tony/Documents/CM/M/Applications/Conundrums"

# 1. Ensure git is installed on the system
if ! command -v git >/dev/null 2>&1; then
  echo "git not found. Installing via apt..."
  sudo apt-get update && sudo apt-get install -y git
else
  echo "git already installed: $(git --version)"
fi

# 2. Ensure python3 -m venv is available
if ! python3 -c "import venv" >/dev/null 2>&1; then
  echo "python3-venv not found. Installing via apt..."
  sudo apt-get update && sudo apt-get install -y python3-venv
fi

# 3. Create virtual environment if it does not exist yet
mkdir -p "${WORKON_HOME}"
if [ ! -d "${VENV_DIR}" ]; then
  echo "Creating virtual environment at: ${VENV_DIR}"
  python3 -m venv "${VENV_DIR}"
else
  echo "Virtual environment already exists at: ${VENV_DIR}"
fi

# 4. Activate virtual environment and install edge-tts
# shellcheck source=/dev/null
source "${VENV_DIR}/bin/activate"

python -m pip install --upgrade pip
python -m pip install edge-tts

echo ""
echo "Setup complete."
echo "Activate anytime with:"
echo "  source \"${VENV_DIR}/bin/activate\""
echo "Or (if virtualenvwrapper is loaded):"
echo "  workon ${VENV_NAME}"
echo ""
echo "App directory: ${APP_ROOT}"
