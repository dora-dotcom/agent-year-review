#!/usr/bin/env bash
# Record the making of a card on the box's screen, then speed it up into a short video.
# It opens its own full-screen browser window (a fresh profile: no tabs, no sign-ins),
# so nothing else on the box ends up in the video.
#   bash record.sh start <card-dir>   # before the first draft
#   bash record.sh show <port>        # after each draft: plays it in that window
#   bash record.sh stop <card-dir>    # writes <card-dir>/share/making-of.mp4 (the last 4 drafts, about 8 seconds)
set -euo pipefail
CMD=${1:?start|show|stop}; ARG=${2:?card dir or port}
export DISPLAY=${DISPLAY:-:0}
DBG=9334; STATE=/tmp/card-record
case "$CMD" in
  start)
    mkdir -p "$ARG/share" "$STATE"; rm -rf "$STATE/profile" "$STATE"/seg-*.mp4
    nohup google-chrome --user-data-dir="$STATE/profile" --kiosk --no-first-run --no-default-browser-check \
      --disable-notifications --disable-infobars --remote-debugging-port=$DBG about:blank >/dev/null 2>&1 &
    echo $! > "$STATE/chrome.pid"; sleep 3; echo ready ;;
  show)
    [[ "$ARG" =~ ^[0-9]+$ ]] || { echo "port must be a number"; exit 1; }
    n=$(find "$STATE" -maxdepth 1 -name "seg-*.mp4" | wc -l | tr -d " ")
    # film only while the draft plays, so every draft gets its moment
    nohup ffmpeg -y -loglevel error -f x11grab -draw_mouse 0 -framerate 24 -video_size 1280x800 -i "$DISPLAY" -t 5 \
      -c:v libx264 -preset ultrafast -pix_fmt yuv420p "$STATE/seg-$(printf %02d "$n").mp4" >/dev/null 2>&1 &
    rec=$!
    node - "$DBG" "http://localhost:$ARG/?autoplay&draft=$n" <<'JS'
const [dbg, url] = process.argv.slice(2);
(async () => {
  const tabs = await (await fetch(`http://localhost:${dbg}/json`)).json();
  const t = tabs.find((x) => x.type === 'page');
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  await new Promise((r) => (ws.onopen = r));
  ws.send(JSON.stringify({ id: 1, method: 'Page.navigate', params: { url } }));
  setTimeout(() => process.exit(0), 500);
})().catch((e) => { console.error(e); process.exit(1); });
JS
    wait $rec 2>/dev/null || true; echo "shown draft $n" ;;
  stop)
    pid=$(cat "$STATE/chrome.pid" 2>/dev/null || true); [ -n "$pid" ] && kill "$pid" 2>/dev/null || true
    ls "$STATE"/seg-*.mp4 >/dev/null 2>&1 || { echo "no drafts were shown"; exit 1; }
    # keep the last 4 drafts, each sped up a little: about 8 seconds in all
    ls "$STATE"/seg-*.mp4 | tail -4 | sed "s/.*/file '&'/" > "$STATE/list.txt"
    ffmpeg -y -loglevel error -f concat -safe 0 -i "$STATE/list.txt" -vf "setpts=PTS/2.2,fps=24,scale=960:-2,format=yuv420p" -an -movflags +faststart "$ARG/share/making-of.mp4"
    rm -rf "$STATE"; echo "$ARG/share/making-of.mp4" ;;
  *) echo "start|show|stop"; exit 2 ;;
esac
