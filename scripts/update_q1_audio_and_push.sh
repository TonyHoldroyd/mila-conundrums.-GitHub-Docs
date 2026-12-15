#!/usr/bin/env bash
set -euo pipefail

VENV_NAME="${1:-conundrums-env}"
WORKON_HOME="${WORKON_HOME:-${HOME}/.virtualenvs}"
VENV_ACTIVATE="${WORKON_HOME}/${VENV_NAME}/bin/activate"

APP_ROOT="/home/tony/Documents/CM/M/Applications/Conundrums"
DATA_FILE="${APP_ROOT}/data/conundrums.json"
AUDIO_DIR="${APP_ROOT}/audio"
COMMIT_MSG="${2:-Update Conundrum #1 voice audio for Mila}"

if [ ! -f "${VENV_ACTIVATE}" ]; then
  echo "Error: virtual environment activation script not found at ${VENV_ACTIVATE}" >&2
  exit 1
fi

if [ ! -f "${DATA_FILE}" ]; then
  echo "Error: conundrums.json not found at ${DATA_FILE}" >&2
  exit 1
fi

# 1. Activate the virtual environment
# shellcheck source=/dev/null
source "${VENV_ACTIVATE}"

mkdir -p "${AUDIO_DIR}"

# 2. Generate updated MP3 audio files for Conundrum #1 from data/conundrums.json
python - <<'PYEOF'
import asyncio
import json
from pathlib import Path
import edge_tts

app_root = Path("/home/tony/Documents/CM/M/Applications/Conundrums")
data_path = app_root / "data" / "conundrums.json"
audio_dir = app_root / "audio"

items = json.loads(data_path.read_text(encoding="utf-8"))
if not items:
    raise SystemExit("conundrums.json is empty.")

first = items[0]
voice_en = "en-GB-RyanNeural"
voice_uk = "uk-UA-OstapNeural"


async def synth_all() -> None:
    jobs: list[tuple[str, str, Path]] = []

    if first.get("question_en"):
        jobs.append((first["question_en"], voice_en, audio_dir / "q1_en.mp3"))
    if first.get("question_uk"):
        jobs.append((first["question_uk"], voice_uk, audio_dir / "q1_uk.mp3"))
    if first.get("answer_en"):
        jobs.append((first["answer_en"], voice_en, audio_dir / "a1_en.mp3"))
    if first.get("answer_uk"):
        jobs.append((first["answer_uk"], voice_uk, audio_dir / "a1_uk.mp3"))

    for text, voice, out_path in jobs:
        await edge_tts.Communicate(text, voice).save(str(out_path))
        print(f"Wrote {out_path}")


asyncio.run(synth_all())

# Ensure audio paths for item 1 are present in conundrums.json
first["audio_q_en"] = "../audio/q1_en.mp3"
first["audio_q_uk"] = "../audio/q1_uk.mp3"
first["audio_a_en"] = "../audio/a1_en.mp3"
first["audio_a_uk"] = "../audio/a1_uk.mp3"

data_path.write_text(json.dumps(items, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PYEOF

# 3. Commit and push changes to GitHub
cd "${APP_ROOT}"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: ${APP_ROOT} is not a git repository yet." >&2
  exit 1
fi

git add -A

if git diff --cached --quiet; then
  echo "No git changes detected in ${APP_ROOT}."
  exit 0
fi

git commit -m "${COMMIT_MSG}"
git push

echo "Successfully generated Conundrum #1 audio and pushed updates to GitHub."
