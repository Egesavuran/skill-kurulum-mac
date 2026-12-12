#!/usr/bin/env bash
# skill kurulum mac - Claude skill, plugin ve video araclarini bir Mac'e kurar.
#
# Kullanim (Terminal):
#   bash kur.sh            # her seyi kurar
#   bash kur.sh --hizli    # efekt icin sadece kucuk U2Net modelini indirir (BiRefNet ~970 MB atlanir)
#
# Tekrar calistirmak guvenlidir: kurulu olani atlar, eksigi tamamlar.
# Homebrew yoksa once kullanici kurar (sifre ister): https://brew.sh
set -u
PAKET="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SKILLS="$CLAUDE_DIR/skills"
HIZLI=""; [ "${1:-}" = "--hizli" ] && HIZLI="--hizli"
mkdir -p "$SKILLS"

OK=(); EKSIK=()
sonuc() { if [ "$2" = 1 ]; then OK+=("$1"); else EKSIK+=("$1"); fi; }
var() { command -v "$1" >/dev/null 2>&1; }
bilgi() { printf '\n== %s\n' "$1"; }

# ------------------------------------------------------------------ 0) Homebrew
if ! var brew; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
fi
if ! var brew; then
  echo "Homebrew yok. Once Terminal'de su komutu calistir (Mac sifresini sorar), sonra bu scripti tekrar calistir:"
  echo '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
  exit 1
fi

# ------------------------------------------------------------------ 1) On kosullar
bilgi "On kosullar: git, node, python@3.12, ffmpeg, uv, yt-dlp, bun, rtk"
for f in git node python@3.12 ffmpeg uv yt-dlp; do brew list "$f" >/dev/null 2>&1 || brew install "$f"; done
var bun || brew install oven-sh/bun/bun
var rtk || brew install rtk
PY="$(brew --prefix python@3.12)/bin/python3.12"
export PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"
for k in git node npx ffmpeg uv yt-dlp; do sonuc "$k" "$(var $k && echo 1)"; done
sonuc "Python 3.12" "$([ -x "$PY" ] && echo 1)"

# ------------------------------------------------------------------ 2) skills.sh skill'leri (yedek: bu klasordeki kopya)
bilgi "Skill'ler: vercel-react-best-practices, gsap-react, react-email, find-skills"
for p in "vercel-react-best-practices|vercel-labs/agent-skills@vercel-react-best-practices" \
         "gsap-react|greensock/gsap-skills@gsap-react" \
         "react-email|resend/react-email@react-email" \
         "find-skills|vercel-labs/skills@find-skills"; do
  ad="${p%%|*}"; kaynak="${p#*|}"
  if [ ! -f "$SKILLS/$ad/SKILL.md" ]; then
    npx -y skills add "$kaynak" -g -y >/dev/null 2>&1 || true
    [ -f "$SKILLS/$ad/SKILL.md" ] || cp -R "$PAKET/skills/$ad" "$SKILLS/"
  fi
  sonuc "skill: $ad" "$([ -f "$SKILLS/$ad/SKILL.md" ] && echo 1)"
done

# ------------------------------------------------------------------ 3) Turkce ses (Piper) + Whisper
bilgi "Turkce ses (Piper) ve Whisper"
[ -f "$SKILLS/turkce-ses/SKILL.md" ] || cp -R "$PAKET/skills/turkce-ses" "$SKILLS/"
var piper || uv tool install piper-tts
mkdir -p "$HOME/.cache/piper"
for f in tr_TR-dfki-medium.onnx tr_TR-dfki-medium.onnx.json; do
  [ -s "$HOME/.cache/piper/$f" ] || curl -L --fail -o "$HOME/.cache/piper/$f" "https://huggingface.co/rhasspy/piper-voices/resolve/main/tr/tr_TR/dfki/medium/$f"
done
T="$(mktemp -d)"; echo "Merhaba, bu bir deneme." > "$T/m.txt"
piper -m "$HOME/.cache/piper/tr_TR-dfki-medium.onnx" -i "$T/m.txt" -f "$T/c.wav" >/dev/null 2>&1
sonuc "Piper Turkce ses testi" "$([ -s "$T/c.wav" ] && echo 1)"; rm -rf "$T"
sonuc "skill: turkce-ses" "$([ -f "$SKILLS/turkce-ses/SKILL.md" ] && echo 1)"
var whisper || uv tool install --python "$PY" openai-whisper
sonuc "Whisper" "$(var whisper && echo 1)"

# ------------------------------------------------------------------ 4) efekt (25 kurgu efekti) - orijinal repo Mac icin yazilmis
bilgi "efekt: 25 kurgu efekti (model indirmesi uzun surebilir)"
[ -f "$SKILLS/efekt/SKILL.md" ] || git clone -q --depth 1 https://github.com/ugursaricam/claude-kurgu-efektleri.git "$SKILLS/efekt"
if [ -f "$SKILLS/efekt/scripts/kurulum.sh" ]; then
  (cd "$SKILLS/efekt" && bash scripts/kurulum.sh $HIZLI) | tail -5
fi
sonuc "efekt" "$([ -x "$SKILLS/efekt/.venv/bin/python" ] && ls "$SKILLS/efekt/models/"*.onnx >/dev/null 2>&1 && echo 1)"

# ------------------------------------------------------------------ 5) Scrapling (web veri cekme) + MCP
bilgi "Scrapling"
SCR="$SKILLS/scrapling-official"
[ -f "$SCR/SKILL.md" ] || cp -R "$PAKET/skills/scrapling-official" "$SKILLS/"
if [ ! -x "$SCR/.venv/bin/scrapling" ]; then
  "$PY" -m venv "$SCR/.venv"
  "$SCR/.venv/bin/python" -m pip install -q --disable-pip-version-check "scrapling[all]>=0.5.1"
fi
if [ -x "$SCR/.venv/bin/scrapling" ]; then
  "$SCR/.venv/bin/scrapling" install >/dev/null 2>&1
  "$SCR/.venv/bin/python" -m patchright install chromium >/dev/null 2>&1
  T="$(mktemp -d)"; "$SCR/.venv/bin/scrapling" extract get "https://example.com" "$T/o.md" >/dev/null 2>&1
  sonuc "Scrapling (web veri cekme testi)" "$(grep -q "Example Domain" "$T/o.md" 2>/dev/null && echo 1)"; rm -rf "$T"
else
  sonuc "Scrapling (web veri cekme testi)" ""
fi

# ------------------------------------------------------------------ 6) graphify, headroom, codegraph, rtk
bilgi "graphify, headroom, codegraph, rtk"
[ -f "$SKILLS/graphify/SKILL.md" ] || cp -R "$PAKET/skills/graphify" "$SKILLS/"
var graphify || uv tool install --python "$PY" graphifyy
sonuc "graphify" "$(var graphify && echo 1)"
var headroom || uv tool install --python "$PY" "headroom-ai[all]"
sonuc "headroom" "$(var headroom && echo 1)"
var codegraph || npm install -g @colbymchenry/codegraph >/dev/null 2>&1
if var codegraph; then codegraph install --target claude --location global --yes >/dev/null 2>&1; codegraph telemetry off >/dev/null 2>&1; fi
sonuc "codegraph" "$(var codegraph && echo 1)"
if var rtk; then rtk init -g --auto-patch >/dev/null 2>&1; fi
sonuc "rtk" "$(var rtk && grep -q "rtk" "$CLAUDE_DIR/settings.json" 2>/dev/null && echo 1)"

# ------------------------------------------------------------------ 7) gstack (70+ is akisi skill'i)
bilgi "gstack"
GS="$SKILLS/gstack"
[ -f "$GS/setup" ] || git clone -q --depth 1 https://github.com/garrytan/gstack.git "$GS"
[ -f "$GS/setup" ] && (cd "$GS" && ./setup) | tail -5
sonuc "gstack" "$([ -f "$SKILLS/review/SKILL.md" ] && echo 1)"

# ------------------------------------------------------------------ 8) Claude plugin'leri + MCP
bilgi "Plugin'ler"
CLI=""
for c in claude "$HOME/.claude/local/claude" "$HOME/.local/bin/claude"; do var "$c" && { CLI="$c"; break; }; [ -x "$c" ] && { CLI="$c"; break; }; done
[ -z "$CLI" ] && npm install -g @anthropic-ai/claude-code >/dev/null 2>&1 && CLI=claude
PLUGINLER=(
  "ponytail@ponytail|DietrichGebert/ponytail"
  "superpowers@superpowers-dev|obra/superpowers"
  "mattpocock-skills@mattpocock|mattpocock/skills"
  "andrej-karpathy-skills@karpathy-skills|multica-ai/andrej-karpathy-skills"
  "ui-ux-pro-max@ui-ux-pro-max-skill|nextlevelbuilder/ui-ux-pro-max-skill"
  "taste-skill@taste-skill|Leonxlnx/taste-skill"
  "impeccable@impeccable|pbakaus/impeccable"
  "hallmark@hallmark|Nutlope/hallmark"
  "claude-hud@claude-hud|jarrodwatts/claude-hud"
  "last30days@last30days-skill|mvanhorn/last30days-skill"
  "context7@context7-marketplace|upstash/context7"
  "caveman@caveman|JuliusBrussee/caveman"
  "headroom-skill@headroom-marketplace|headroomlabs-ai/headroom"
)
if [ -n "$CLI" ]; then
  for p in "${PLUGINLER[@]}"; do
    id="${p%%|*}"; repo="${p#*|}"
    "$CLI" plugin marketplace add "$repo" >/dev/null 2>&1
    "$CLI" plugin install "$id" >/dev/null 2>&1
  done
  LISTE="$("$CLI" plugin list 2>/dev/null)"
  for p in "${PLUGINLER[@]}"; do id="${p%%|*}"; sonuc "plugin: ${id%%@*}" "$(echo "$LISTE" | grep -q "${id%%@*}@" && echo 1)"; done
  MCP="$("$CLI" mcp list 2>/dev/null)"
  echo "$MCP" | grep -q "scrapling:" || "$CLI" mcp add scrapling -s user -- "$SCR/.venv/bin/scrapling" mcp >/dev/null 2>&1
  MCP="$("$CLI" mcp list 2>/dev/null)"
  sonuc "MCP: scrapling" "$(echo "$MCP" | grep -q "scrapling:" && echo 1)"
  sonuc "MCP: codegraph" "$(echo "$MCP" | grep -q "codegraph" && echo 1)"
else
  sonuc "claude komutu (plugin kurulumu icin)" ""
fi

# ------------------------------------------------------------------ Ozet
printf '\n================ OZET ================\n'
for k in "${OK[@]}"; do echo "[OK]    $k"; done
for k in "${EKSIK[@]+"${EKSIK[@]}"}"; do echo "[EKSIK] $k"; done
echo
echo "Bitince Claude'u tamamen kapatip yeniden ac."
echo "context7 icin Claude'da /mcp yaz, context7 > Authenticate ile kendi hesabinla gir."
[ ${#EKSIK[@]} -eq 0 ]
