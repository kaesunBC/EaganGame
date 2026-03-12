#!/bin/zsh
cd "$(dirname "$0")"
PORT=4197
# Hard-stop any process already bound to this port (legacy server or anything else)
if command -v lsof >/dev/null 2>&1; then
  OLD_PIDS="$(lsof -tiTCP:$PORT -sTCP:LISTEN 2>/dev/null)"
  if [[ -n "$OLD_PIDS" ]]; then
    kill -9 $OLD_PIDS >/dev/null 2>&1
    sleep 0.5
  fi
fi

nohup python3 multiplayer_server.py $PORT >/tmp/fifa_soccer_offline_server.log 2>&1 < /dev/null &
sleep 1
if command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:$PORT/api/net/status?room=OFFLINE" >/dev/null 2>&1; then
  open "http://localhost:$PORT/index.html?v=20260311d"
else
  osascript -e 'display dialog "Game server failed to start on port 4197.\nClose old game tabs and try again." buttons {"OK"} default button "OK"' >/dev/null 2>&1
fi
