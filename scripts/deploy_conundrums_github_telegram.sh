#!/usr/bin/env bash
set -euo pipefail

# --- Configuration ---
APP_ROOT="/home/tony/Documents/CM/M/Applications/Conundrums"
WEB_DIR="${APP_ROOT}/app"
DATA_DIR="${APP_ROOT}/data"
AUDIO_DIR="${APP_ROOT}/audio"
SCRIPTS_DIR="${APP_ROOT}/scripts"

# Optional: pass repo name as 1st arg, or set GITHUB_REPO_NAME
REPO_NAME="${1:-${GITHUB_REPO_NAME:-mila-conundrums}}"
REPO_VISIBILITY="${GITHUB_REPO_VISIBILITY:-public}" # public or private
PAGES_BRANCH="${GITHUB_PAGES_BRANCH:-main}"

# Optional: set TELEGRAM_BOT_TOKEN in env to auto-set the Telegram Menu Button
TELEGRAM_BOT_TOKEN="${TELEGRAM_BOT_TOKEN:-}"
MENU_BUTTON_TEXT="${MENU_BUTTON_TEXT:-Mila's Conundrum}"

# --- 1. Create folder structure ---
mkdir -p "${WEB_DIR}" "${DATA_DIR}" "${AUDIO_DIR}" "${SCRIPTS_DIR}"
touch "${APP_ROOT}/.nojekyll"

# --- 2. Create data/conundrums.json ---
cat <<'EOF' > "${DATA_DIR}/conundrums.json"
[
  {
    "id": 1,
    "question_en": "I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?",
    "question_uk": "Я говорю без рота і чую без вух. Я не маю тіла, але оживаю від вітру. Що я?",
    "answer_en": "An echo",
    "answer_uk": "Луна",
    "audio_q_en": "../audio/q1_en.mp3",
    "audio_q_uk": "../audio/q1_uk.mp3",
    "audio_a_uk": "../audio/a1_uk.mp3"
  },
  {
    "id": 2,
    "question_en": "The more of me there is, the less you see. What am I?",
    "question_uk": "Чим більше мене, тим менше ти бачиш. Що я?",
    "answer_en": "Darkness",
    "answer_uk": "Темрява",
    "audio_q_en": "",
    "audio_q_uk": "",
    "audio_a_uk": ""
  },
  {
    "id": 3,
    "question_en": "What has cities, but no houses; forests, but no trees; and water, but no fish?",
    "question_uk": "Що має міста, але без будинків; ліси, але без дерев; і воду, але без риби?",
    "answer_en": "A map",
    "answer_uk": "Карта",
    "audio_q_en": "",
    "audio_q_uk": "",
    "audio_a_uk": ""
  }
]
EOF

# --- 3. Create app/index.html ---
cat <<'EOF' > "${WEB_DIR}/index.html"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>Conundrum of the Day for Mila</title>
  <script src="https://telegram.org/js/telegram-web-app.js"></script>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link href="https://fonts.googleapis.com/css2?family=Caveat:wght@600;700&family=Nunito:wght@500;700;800&display=swap" rel="stylesheet">
  <style>
    :root {
      --note-yellow: #fff475;
      --note-pink: #ffccb6;
      --note-mint: #ccff90;
      --ink: #292524;
      --ink-muted: #57534e;
    }

    * {
      box-sizing: border-box;
      -webkit-tap-highlight-color: transparent;
    }

    body {
      margin: 0;
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      padding: 20px;
      background: radial-gradient(circle at center, #3b332b 0%, #1c1917 100%);
      font-family: 'Nunito', sans-serif;
      color: var(--ink);
      overflow: hidden;
      perspective: 1400px;
    }

    .stage {
      position: relative;
      width: 100%;
      max-width: 400px;
      min-height: 440px;
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .postit {
      position: absolute;
      width: 100%;
      min-height: 420px;
      padding: 36px 26px 28px;
      border-radius: 2px 2px 28px 2px;
      cursor: pointer;
      user-select: none;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      transform-origin: top left;
      transition:
        transform 0.85s cubic-bezier(0.22, 1, 0.36, 1),
        opacity 0.65s ease,
        filter 0.65s ease;
      box-shadow:
        0 18px 35px rgba(0, 0, 0, 0.45),
        0 4px 10px rgba(0, 0, 0, 0.25),
        inset 0 28px 22px -18px rgba(0, 0, 0, 0.08);
      background-image: repeating-linear-gradient(
        transparent,
        transparent 31px,
        rgba(0, 0, 0, 0.05) 32px
      );
    }

    .postit::after {
      content: "";
      position: absolute;
      bottom: 6px;
      right: 6px;
      width: 46px;
      height: 46px;
      background: linear-gradient(135deg, transparent 48%, rgba(0, 0, 0, 0.12) 52%, rgba(255, 255, 255, 0.45) 100%);
      border-bottom-right-radius: 26px;
      pointer-events: none;
    }

    .tape {
      position: absolute;
      top: -14px;
      left: 50%;
      transform: translateX(-50%) rotate(-2deg);
      width: 115px;
      height: 28px;
      background: rgba(255, 255, 255, 0.4);
      backdrop-filter: blur(2px);
      border-left: 1px dashed rgba(0, 0, 0, 0.12);
      border-right: 1px dashed rgba(0, 0, 0, 0.12);
      box-shadow: 0 2px 5px rgba(0, 0, 0, 0.12);
    }

    .note-1 {
      background-color: var(--note-yellow);
      transform: rotate(-1.5deg) scale(1);
      z-index: 3;
    }

    .note-2 {
      background-color: var(--note-pink);
      transform: rotate(2deg) scale(0.92) translateY(18px);
      opacity: 0;
      pointer-events: none;
      z-index: 2;
    }

    .note-3 {
      background-color: var(--note-mint);
      transform: rotate(-2deg) scale(0.88) translateY(28px);
      opacity: 0;
      pointer-events: none;
      z-index: 1;
    }

    .postit.peeled {
      transform: rotate(-24deg) translate(-115%, -85%) rotateY(-55deg) scale(1.06);
      opacity: 0;
      pointer-events: none;
      filter: brightness(1.08);
    }

    .postit.active {
      opacity: 1;
      pointer-events: auto;
      transform: rotate(0deg) scale(1) translateY(0);
    }

    @keyframes dramaticReveal {
      0% {
        opacity: 0;
        transform: scale(0.6) rotate(-5deg);
        filter: blur(6px);
      }
      65% {
        opacity: 1;
        transform: scale(1.07) rotate(1.5deg);
        filter: blur(0);
      }
      100% {
        opacity: 1;
        transform: scale(1) rotate(0deg);
      }
    }

    .note-3.active .answer-block {
      animation: dramaticReveal 0.85s cubic-bezier(0.18, 0.89, 0.32, 1.28) forwards;
    }

    .title-en {
      font-family: 'Caveat', cursive;
      font-size: 2.05rem;
      font-weight: 700;
      line-height: 1.08;
      margin: 0 0 4px;
      color: #1c1917;
    }

    .title-uk {
      font-family: 'Caveat', cursive;
      font-size: 1.8rem;
      font-weight: 700;
      line-height: 1.12;
      margin: 0 0 14px;
      color: #44403c;
    }

    .divider {
      height: 2px;
      width: 60%;
      background: rgba(0, 0, 0, 0.14);
      margin: 6px 0 16px;
      border-radius: 2px;
    }

    .date-box {
      background: rgba(255, 255, 255, 0.45);
      padding: 12px 14px;
      border-radius: 8px;
      border: 1px dashed rgba(0, 0, 0, 0.16);
    }

    .date-line {
      font-size: 0.96rem;
      font-weight: 700;
      margin: 4px 0;
    }

    .header-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 8px;
      margin-bottom: 10px;
    }

    .badge {
      display: inline-block;
      font-size: 0.72rem;
      font-weight: 800;
      letter-spacing: 0.07em;
      text-transform: uppercase;
      padding: 4px 10px;
      border-radius: 999px;
      background: rgba(0, 0, 0, 0.09);
    }

    .audio-row {
      display: flex;
      gap: 6px;
      flex-wrap: wrap;
    }

    .audio-btn {
      background: rgba(255, 255, 255, 0.65);
      color: var(--ink);
      border: 1px solid rgba(0, 0, 0, 0.16);
      padding: 4px 10px;
      border-radius: 999px;
      font-size: 0.76rem;
      font-weight: 700;
      cursor: pointer;
      display: inline-flex;
      align-items: center;
      gap: 4px;
    }

    .audio-btn:hover {
      background: rgba(255, 255, 255, 0.9);
    }

    .content-stack {
      margin: auto 0;
      display: flex;
      flex-direction: column;
      gap: 14px;
    }

    .lang-en {
      font-size: 1.12rem;
      line-height: 1.45;
      font-weight: 700;
      color: #1c1917;
    }

    .lang-uk {
      font-size: 1.08rem;
      line-height: 1.45;
      font-weight: 600;
      color: #44403c;
      padding-top: 10px;
      border-top: 1px dashed rgba(0, 0, 0, 0.15);
    }

    .answer-block {
      margin: auto 0;
      text-align: center;
    }

    .answer-en {
      font-family: 'Caveat', cursive;
      font-size: 2.3rem;
      font-weight: 700;
      line-height: 1.15;
      color: #14532d;
    }

    .answer-uk {
      font-family: 'Caveat', cursive;
      font-size: 2.1rem;
      font-weight: 700;
      line-height: 1.15;
      color: #166534;
      margin-top: 8px;
    }

    .tap-hint {
      font-size: 0.82rem;
      color: var(--ink-muted);
      text-align: center;
      margin-top: 16px;
      font-weight: 700;
      animation: pulse 2s infinite;
    }

    @keyframes pulse {
      0%, 100% { opacity: 0.65; }
      50% { opacity: 1; }
    }

    .controls {
      margin-top: 20px;
      display: flex;
      align-items: center;
      gap: 12px;
      z-index: 10;
    }

    .nav-btn {
      background: rgba(255, 255, 255, 0.14);
      color: #f5f5f4;
      border: 1px solid rgba(255, 255, 255, 0.25);
      padding: 8px 16px;
      border-radius: 20px;
      font-size: 0.85rem;
      cursor: pointer;
      font-family: inherit;
    }

    .nav-btn:active {
      transform: scale(0.96);
    }

    .counter {
      color: #a8a29e;
      font-size: 0.82rem;
      font-weight: 700;
    }
  </style>
</head>
<body>

  <div class="stage">
    <div id="note1" class="postit note-1 active" onclick="openConundrum()">
      <div class="tape"></div>
      <div>
        <h1 class="title-en">Conundrum of the day for Mila</h1>
        <h2 class="title-uk">Загадка дня для Міли</h2>
        <div class="divider"></div>
        <div class="date-box">
          <div id="date-en" class="date-line"></div>
          <div id="date-uk" class="date-line"></div>
        </div>
      </div>
      <div class="tap-hint">Tap note to peel • Натисніть, щоб відкрити</div>
    </div>

    <div id="note2" class="postit note-2" onclick="openAnswer()">
      <div class="tape"></div>
      <div class="header-row">
        <span class="badge">Conundrum • Загадка</span>
        <div id="q-audio-controls" class="audio-row"></div>
      </div>
      <div class="content-stack">
        <div id="q-en" class="lang-en">Loading...</div>
        <div id="q-uk" class="lang-uk"></div>
      </div>
      <div class="tap-hint">Tap for the answer • Натисніть для відповіді</div>
    </div>

    <div id="note3" class="postit note-3" onclick="resetNotes()">
      <div class="tape"></div>
      <div class="header-row">
        <span class="badge">Answer • Відповідь</span>
        <div id="a-audio-controls" class="audio-row"></div>
      </div>
      <div class="answer-block">
        <div id="a-en" class="answer-en">...</div>
        <div id="a-uk" class="answer-uk"></div>
      </div>
      <div class="tap-hint">Tap to fold back • Натисніть, щоб згорнути</div>
    </div>
  </div>

  <div class="controls">
    <button class="nav-btn" onclick="prevConundrum()">◀ Prev</button>
    <span id="counter" class="counter">1 / 1</span>
    <button class="nav-btn" onclick="nextConundrum()">Next ▶</button>
  </div>

  <audio id="sfx-peel" src="../audio/peel.wav" preload="auto"></audio>
  <audio id="sfx-fanfare" src="../audio/fanfare.wav" preload="auto"></audio>
  <audio id="voice-player" preload="none"></audio>

  <script>
    const tg = window.Telegram && window.Telegram.WebApp;
    if (tg) {
      tg.ready();
      tg.expand();
    }

    function triggerHaptic(style = 'medium') {
      if (tg && tg.HapticFeedback) {
        tg.HapticFeedback.impactOccurred(style);
      }
    }

    function renderDates() {
      const now = new Date();
      const enDate = new Intl.DateTimeFormat('en-GB', {
        weekday: 'long',
        day: 'numeric',
        month: 'long',
        year: 'numeric'
      }).format(now);

      let ukDate = new Intl.DateTimeFormat('uk-UA', {
        weekday: 'long',
        day: 'numeric',
        month: 'long',
        year: 'numeric'
      }).format(now);
      ukDate = ukDate.charAt(0).toUpperCase() + ukDate.slice(1);

      document.getElementById('date-en').textContent = enDate;
      document.getElementById('date-uk').textContent = ukDate;
    }

    function playSfx(audioId, fallbackType) {
      const el = document.getElementById(audioId);
      if (el && el.readyState >= 2) {
        el.currentTime = 0;
        el.play().catch(() => {});
        return;
      }
      try {
        const ctx = new (window.AudioContext || window.webkitAudioContext)();
        const osc = ctx.createOscillator();
        const gain = ctx.createGain();
        osc.connect(gain);
        gain.connect(ctx.destination);

        if (fallbackType === 'peel') {
          osc.type = 'triangle';
          osc.frequency.setValueAtTime(180, ctx.currentTime);
          osc.frequency.exponentialRampToValueAtTime(520, ctx.currentTime + 0.25);
          gain.gain.setValueAtTime(0.15, ctx.currentTime);
          gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.28);
          osc.start();
          osc.stop(ctx.currentTime + 0.28);
        } else {
          osc.type = 'sine';
          osc.frequency.setValueAtTime(523.25, ctx.currentTime);
          osc.frequency.setValueAtTime(659.25, ctx.currentTime + 0.12);
          osc.frequency.setValueAtTime(783.99, ctx.currentTime + 0.24);
          gain.gain.setValueAtTime(0.18, ctx.currentTime);
          gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.65);
          osc.start();
          osc.stop(ctx.currentTime + 0.65);
        }
      } catch (e) {}
    }

    function playVoice(event, src) {
      event.stopPropagation();
      if (!src) return;
      triggerHaptic('light');
      const player = document.getElementById('voice-player');
      player.src = src;
      player.currentTime = 0;
      player.play().catch(() => {});
    }

    function buildAudioButtons(containerId, tracks) {
      const container = document.getElementById(containerId);
      container.innerHTML = '';
      tracks.forEach(track => {
        if (track.src && track.src.trim() !== '') {
          const btn = document.createElement('button');
          btn.className = 'audio-btn';
          btn.textContent = `🔊 ${track.label}`;
          btn.onclick = (e) => playVoice(e, track.src.trim());
          container.appendChild(btn);
        }
      });
    }

    let items = [];
    let currentIndex = 0;

    async function loadConundrums() {
      try {
        const res = await fetch('../data/conundrums.json?t=' + Date.now());
        if (!res.ok) throw new Error('JSON not found');
        items = await res.json();
      } catch (err) {
        items = [{
          id: 1,
          question_en: "I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?",
          question_uk: "Я говорю без рота і чую без вух. Я не маю тіла, але оживаю від вітру. Що я?",
          answer_en: "An echo",
          answer_uk: "Луна"
        }];
      }

      if (items.length > 0) {
        const dayOfYear = Math.floor((Date.now() - new Date(new Date().getFullYear(), 0, 0)) / 86400000);
        currentIndex = dayOfYear % items.length;
        displayItem(currentIndex);
      }
    }

    function displayItem(idx) {
      if (!items.length) return;
      const item = items[idx];
      document.getElementById('q-en').textContent = item.question_en || '';
      document.getElementById('q-uk').textContent = item.question_uk || '';
      document.getElementById('a-en').textContent = item.answer_en || '';
      document.getElementById('a-uk').textContent = item.answer_uk || '';
      document.getElementById('counter').textContent = `${idx + 1} / ${items.length}`;

      buildAudioButtons('q-audio-controls', [
        { label: 'EN', src: item.audio_q_en },
        { label: 'UA', src: item.audio_q_uk }
      ]);

      buildAudioButtons('a-audio-controls', [
        { label: 'EN', src: item.audio_a_en },
        { label: 'UA', src: item.audio_a_uk }
      ]);
    }

    function stopVoice() {
      const player = document.getElementById('voice-player');
      player.pause();
      player.currentTime = 0;
    }

    function openConundrum() {
      triggerHaptic('medium');
      playSfx('sfx-peel', 'peel');
      document.getElementById('note1').classList.add('peeled');
      document.getElementById('note1').classList.remove('active');
      document.getElementById('note2').classList.add('active');
    }

    function openAnswer() {
      stopVoice();
      triggerHaptic('heavy');
      playSfx('sfx-fanfare', 'fanfare');
      document.getElementById('note2').classList.add('peeled');
      document.getElementById('note2').classList.remove('active');
      document.getElementById('note3').classList.add('active');
    }

    function resetNotes() {
      stopVoice();
      triggerHaptic('light');
      document.getElementById('note3').classList.remove('active');
      document.getElementById('note2').classList.remove('peeled', 'active');
      document.getElementById('note1').classList.remove('peeled');
      document.getElementById('note1').classList.add('active');
    }

    function nextConundrum() {
      if (!items.length) return;
      currentIndex = (currentIndex + 1) % items.length;
      displayItem(currentIndex);
      resetNotes();
    }

    function prevConundrum() {
      if (!items.length) return;
      currentIndex = (currentIndex - 1 + items.length) % items.length;
      displayItem(currentIndex);
      resetNotes();
    }

    renderDates();
    loadConundrums();
  </script>
</body>
</html>
EOF

# --- 4. Generate WAV sound effects (peel.wav and fanfare.wav) ---
python3 - <<'PYEOF'
import math
import struct
import wave
from pathlib import Path

audio_dir = Path("/home/tony/Documents/CM/M/Applications/Conundrums/audio")

def write_tone_wav(path: Path, freqs: list[float], duration_per_note: float = 0.14, sample_rate: int = 22050) -> None:
    samples: list[float] = []
    for freq in freqs:
        n_samples = int(sample_rate * duration_per_note)
        for i in range(n_samples):
            t = i / sample_rate
            env = math.sin(math.pi * (i / n_samples)) ** 0.7
            samples.append(0.35 * env * math.sin(2 * math.pi * freq * t))

    with wave.open(str(path), "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples)
        wf.writeframes(frames)

write_tone_wav(audio_dir / "peel.wav", [220.0, 340.0, 480.0], duration_per_note=0.09)
write_tone_wav(audio_dir / "fanfare.wav", [523.25, 659.25, 783.99, 1046.5], duration_per_note=0.14)
PYEOF

# --- 5. Optional MP3 synthesis if edge-tts is available ---
if command -v edge-tts >/dev/null 2>&1; then
  edge-tts --voice en-GB-RyanNeural \
    --text "I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?" \
    --write-media "${AUDIO_DIR}/q1_en.mp3"
  edge-tts --voice uk-UA-OstapNeural \
    --text "Я говорю без рота і чую без вух. Я не маю тіла, але оживаю від вітру. Що я?" \
    --write-media "${AUDIO_DIR}/q1_uk.mp3"
  edge-tts --voice uk-UA-OstapNeural \
    --text "Луна" \
    --write-media "${AUDIO_DIR}/a1_uk.mp3"
fi

# --- 6. Push to GitHub and enable GitHub Pages ---
if ! command -v gh >/dev/null 2>&1 || ! command -v git >/dev/null 2>&1; then
  echo "Both 'git' and 'gh' (GitHub CLI) are required for automated deployment." >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Not authenticated with GitHub CLI. Run: gh auth login" >&2
  exit 1
fi

GH_USER="$(gh api user -q .login)"
FULL_REPO="${GH_USER}/${REPO_NAME}"

cd "${APP_ROOT}"

if [ ! -d ".git" ]; then
  git init -b "${PAGES_BRANCH}"
fi

git add -A
if ! git diff --cached --quiet; then
  git commit -m "Deploy Mila Conundrums Mini App"
fi

if ! gh repo view "${FULL_REPO}" >/dev/null 2>&1; then
  gh repo create "${FULL_REPO}" "--${REPO_VISIBILITY}" --source="${APP_ROOT}" --remote=origin --push
else
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/${FULL_REPO}.git"
  git push -u origin "${PAGES_BRANCH}"
fi

# Enable GitHub Pages from branch root (ignore error if already enabled)
gh api -X POST "repos/${FULL_REPO}/pages" \
  -f "source[branch]=${PAGES_BRANCH}" \
  -f "source[path]=/" >/dev/null 2>&1 || true

PAGES_URL="https://${GH_USER}.github.io/${REPO_NAME}/app/index.html"
echo ""
echo "GitHub Pages Mini App URL:"
echo "  ${PAGES_URL}"

# --- 7. Optional: Configure Telegram Bot Menu Button via Bot API ---
if [ -n "${TELEGRAM_BOT_TOKEN}" ]; then
  curl -sS -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/setChatMenuButton" \
    -H "Content-Type: application/json" \
    -d "{\"menu_button\":{\"type\":\"web_app\",\"text\":\"${MENU_BUTTON_TEXT}\",\"web_app\":{\"url\":\"${PAGES_URL}\"}}}"
  echo ""
  echo "Telegram Menu Button updated to launch: ${PAGES_URL}"
else
  echo ""
  echo "To attach this URL to your Telegram bot:"
  echo "  1. Open @BotFather in Telegram and run /newbot (if you haven't already)."
  echo "  2. Either run /setmenubutton in @BotFather with '${PAGES_URL}', or re-run this script with:"
  echo "     TELEGRAM_BOT_TOKEN='<your_bot_token>' ./deploy_conundrums_github_telegram.sh"
fi
