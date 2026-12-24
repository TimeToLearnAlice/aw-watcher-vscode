#!/bin/bash
# trial.sh old|new: a real VS Code beside the released ActivityWatch server; what ends up in the database?
set -u
kind=$1; out=$PWD/out; mkdir -p "$out" demo
( cd demo && git init -q -b feature/tracker . && git config user.email t@example.com && git config user.name t
  for i in $(seq 1 300); do echo "export const answer$i = $i;"; done > a.ts; seq 1 50 | sed 's/^/note /' > notes.md
  git add . && git commit -qm start && git remote add origin https://user:secret@example.com/demo.git )
./activitywatch/aw-server-rust/aw-server-rust > "$out/server.log" 2>&1 &
for _ in $(seq 30); do curl -sf localhost:5600/api/0/info > "$out/info.json" && break; sleep 1; done
openbox > /dev/null 2>&1 &
sleep 1
code() { ./VSCode-linux-x64/bin/code --no-sandbox --user-data-dir "$PWD/user" --extensions-dir "$PWD/ext" "$@"; }
mkdir -p user/User && cat > user/User/settings.json <<'J'
{"workbench.startupEditor":"none","security.workspace.trust.enabled":false,"telemetry.telemetryLevel":"off","update.mode":"none","extensions.autoUpdate":false,"chat.disableAIFeatures":true,"workbench.secondarySideBar.defaultVisibility":"hidden"}
J
if [ "$kind" = old ]; then code --install-extension activitywatch.aw-watcher-vscode; else code --install-extension "$PWD"/new.vsix; fi 2>&1 | tail -2
code --list-extensions --show-versions
code --disable-gpu "$PWD/demo" "$PWD/demo/a.ts" > "$out/code.log" 2>&1 &
sleep 25
W=$(xdotool search --onlyvisible --class code | tail -1); echo "window: $W $(xdotool getwindowname "$W")"
xdotool windowactivate --sync "$W"; xdotool windowsize "$W" 1400 900; sleep 2
say() { echo "$(date -u +%T) $*" | tee -a "$out/what.txt"; }
say "typing in a.ts for 20 s"; xdotool mousemove 800 400 click 1
for i in $(seq 10); do xdotool type "x$i "; sleep 2; done
say "over to notes.md, typing for 20 s"; xdotool key ctrl+p; sleep 1; xdotool type "notes.md"; sleep 1; xdotool key Return; sleep 2
xdotool mousemove 800 400 click 1; for i in $(seq 8); do xdotool type "y$i "; sleep 2; done
import -window root "$out/typing.png"
say "back to a.ts, only scrolling for 60 s"; xdotool key ctrl+p; sleep 1; xdotool type "a.ts"; sleep 1; xdotool key Return; sleep 2
xdotool mousemove 800 400; for i in $(seq 20); do xdotool click 5; sleep 3; done
say "hands off for 5 minutes, the window stays in front"; sleep 300
import -window root "$out/idle.png"
say "another window in front for 20 s"; xterm & sleep 20; kill %% 2>/dev/null; wait %% 2>/dev/null
xdotool windowactivate --sync "$W"; say "back, one click"; xdotool mousemove 800 300 click 1; sleep 10
say "end"; import -window root "$out/end.png"
curl -s localhost:5600/api/0/buckets/ > "$out/buckets.json"
python3 show.py "$out"
