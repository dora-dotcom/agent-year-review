#!/usr/bin/env bash
# Turn a card served in the box into shareable GIFs, videos and stills, in two shapes:
#   card.*        3:4, for chats and posts
#   card-story.*  9:16, for Stories, 朋友圈 and 小红书
# Usage: bash export.sh <port> <out-dir> [qr-url] [seconds]
# The card must play its opening by itself when opened with ?autoplay.
set -euo pipefail
PORT=${1:?port}; OUT=${2:?out dir}; QR=${3:-https://box.simular.ai/make}; SECS=${4:-5}
FPS=10; DBG=9333
# The box image has no ffmpeg. Install it once, instead of leaving the videos out.
need_ffmpeg() {
  command -v ffmpeg >/dev/null && return 0
  echo "installing ffmpeg (once, about a minute)" >&2
  local s=""; [ "$(id -u)" = 0 ] || s="sudo -n"
  $s apt-get -o DPkg::Lock::Timeout=120 update -qq >/dev/null 2>&1 || true
  $s env DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=120 install -y -qq ffmpeg >/tmp/ffmpeg-install.log 2>&1 || true
  command -v ffmpeg >/dev/null || { echo "ffmpeg is not installed, so no GIF or video can be made. Install it, then run this again:" >&2; tail -5 /tmp/ffmpeg-install.log >&2; exit 1; }
}
need_ffmpeg
mkdir -p "$OUT"
URL="http://localhost:$PORT/?autoplay&qr=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1],safe=""))' "$QR")"
PROFILE=$(mktemp -d)
google-chrome --headless=new --no-sandbox --hide-scrollbars --user-data-dir="$PROFILE" \
  --remote-debugging-port=$DBG --window-size=540,960 about:blank >/dev/null 2>&1 &
CHROME=$!
trap 'kill $CHROME 2>/dev/null; wait $CHROME 2>/dev/null; rm -rf "$PROFILE" 2>/dev/null || true' EXIT
for _ in $(seq 50); do curl -s "localhost:$DBG/json/version" >/dev/null && break; sleep 0.2; done

capture() { # width height name
  local w=$1 h=$2 name=$3 dir="$OUT/frames-$3"
  mkdir -p "$dir"; rm -f "$dir"/*.png
  # Capture frames in real time over the DevTools protocol (Node's built-in WebSocket).
  node - "$DBG" "$URL" "$dir" "$SECS" "$FPS" "$w" "$h" <<'JS'
const [dbg, url, dir, secs, fps, w, h] = process.argv.slice(2);
const fs = require('fs');
(async () => {
  const t = await (await fetch(`http://localhost:${dbg}/json/new?about:blank`, { method: 'PUT' })).json();
  const ws = new WebSocket(t.webSocketDebuggerUrl); let id = 0; const wait = {};
  const send = (method, params = {}) => new Promise((r) => { wait[++id] = r; ws.send(JSON.stringify({ id, method, params })); });
  ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && wait[d.id]) { wait[d.id](d.result); delete wait[d.id]; } };
  await new Promise((r) => (ws.onopen = r));
  await send('Emulation.setDeviceMetricsOverride', { width: +w, height: +h, deviceScaleFactor: 2, mobile: false });
  await send('Page.enable'); await send('Page.bringToFront'); await send('Emulation.setFocusEmulationEnabled', { enabled: true });
  await send('Page.navigate', { url });
  await new Promise((r) => setTimeout(r, 1500)); // fonts and scripts
  await send('Page.navigate', { url }); await new Promise((r) => setTimeout(r, 200)); // replay from the start, cached
  const n = secs * fps, start = Date.now();
  for (let i = 0; i <= n; i++) {
    const shot = await send('Page.captureScreenshot', { format: 'png' });
    fs.writeFileSync(`${dir}/${String(i).padStart(4, '0')}.png`, Buffer.from(shot.data, 'base64'));
    const next = start + ((i + 1) * 1000) / fps; await new Promise((r) => setTimeout(r, Math.max(0, next - Date.now())));
  }
  await send('Target.closeTarget', { targetId: t.id }).catch(() => {});
  ws.close(); process.exit(0);
})().catch((e) => { console.error(e); process.exit(1); });
JS
  cp "$dir/$(ls "$dir" | tail -1)" "$OUT/$name.png"
  # GIF at the page's own size; video at full (2x) resolution.
  ffmpeg -y -loglevel error -framerate $FPS -i "$dir/%04d.png" -vf "scale=$w:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse" -loop 0 "$OUT/$name.gif"
  ffmpeg -y -loglevel error -framerate $FPS -i "$dir/%04d.png" -vf "fps=30,format=yuv420p" -movflags +faststart "$OUT/$name.mp4"
  rm -rf "$dir"
}

capture 540 720 card
capture 540 960 card-story
echo "$OUT/card.gif $OUT/card.mp4 $OUT/card.png $OUT/card-story.gif $OUT/card-story.mp4 $OUT/card-story.png"
