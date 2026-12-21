#!/usr/bin/env bash
# Turn a card served in the box into a shareable GIF, MP4 and still image.
# Usage: bash export.sh <port> <out-dir> [qr-url] [seconds]
# The card must play its opening by itself when opened with ?autoplay.
set -euo pipefail
PORT=${1:?port}; OUT=${2:?out dir}; QR=${3:-https://box.simular.ai/}; SECS=${4:-5}
FPS=10; W=540; H=720; DBG=9333
mkdir -p "$OUT/frames"; rm -f "$OUT"/frames/*.png
URL="http://localhost:$PORT/?autoplay&qr=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1],safe=""))' "$QR")"
PROFILE=$(mktemp -d)
google-chrome --headless=new --no-sandbox --hide-scrollbars --user-data-dir="$PROFILE" \
  --remote-debugging-port=$DBG --window-size=$W,$H about:blank >/dev/null 2>&1 &
CHROME=$!
trap 'kill $CHROME 2>/dev/null; wait $CHROME 2>/dev/null; rm -rf "$PROFILE" 2>/dev/null || true' EXIT
for _ in $(seq 50); do curl -s "localhost:$DBG/json/version" >/dev/null && break; sleep 0.2; done
# Capture frames in real time over the DevTools protocol (Node's built-in WebSocket).
node - "$DBG" "$URL" "$OUT/frames" "$SECS" "$FPS" "$W" "$H" <<'JS'
const [dbg, url, dir, secs, fps, w, h] = process.argv.slice(2);
const fs = require('fs');
(async () => {
  const t = await (await fetch(`http://localhost:${dbg}/json/new?about:blank`, { method: 'PUT' })).json();
  const ws = new WebSocket(t.webSocketDebuggerUrl); let id = 0; const wait = {};
  const send = (method, params = {}) => new Promise((r) => { wait[++id] = r; ws.send(JSON.stringify({ id, method, params })); });
  ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && wait[d.id]) { wait[d.id](d.result); delete wait[d.id]; } };
  await new Promise((r) => (ws.onopen = r));
  await send('Emulation.setDeviceMetricsOverride', { width: +w, height: +h, deviceScaleFactor: 1, mobile: false });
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
  ws.close(); process.exit(0);
})().catch((e) => { console.error(e); process.exit(1); });
JS
LAST=$(ls "$OUT/frames" | tail -1)
cp "$OUT/frames/$LAST" "$OUT/card.png"
ffmpeg -y -loglevel error -framerate $FPS -i "$OUT/frames/%04d.png" -vf "split[a][b];[a]palettegen[p];[b][p]paletteuse" -loop 0 "$OUT/card.gif"
ffmpeg -y -loglevel error -framerate $FPS -i "$OUT/frames/%04d.png" -vf "fps=30,format=yuv420p" -movflags +faststart "$OUT/card.mp4"
rm -rf "$OUT/frames"
echo "$OUT/card.gif $OUT/card.mp4 $OUT/card.png"
