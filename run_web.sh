#!/usr/bin/env bash
set -euo pipefail

URL="http://localhost:8080"

# Open in the user's real Chrome profile once the dev server is listening
# (avoids flutter_tools' ephemeral chrome-device temp profile that loses localStorage on Ctrl+C / q / flutter clean).
(
  for _ in $(seq 1 60); do
    if curl -s -o /dev/null "$URL"; then
      if [[ "$(uname)" == "Darwin" ]]; then
        open -a "Google Chrome" "$URL" 2>/dev/null || open "$URL"
      else
        xdg-open "$URL" 2>/dev/null || true
      fi
      break
    fi
    sleep 0.5
  done
) &

exec flutter run -d web-server --web-port 8080 "$@"
