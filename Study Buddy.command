#!/bin/bash

# Kill any previous instance on port 8765
lsof -ti:8765 | xargs kill -9 2>/dev/null
sleep 0.5

DIR="$(cd "$(dirname "$0")" && pwd)"

# Serve with no-cache headers so updates always load fresh
python3 - "$DIR/build/web" <<'EOF' &
import sys, http.server, os

class NoCacheHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=sys.argv[1], **kwargs)
    def end_headers(self):
        self.send_header('Cache-Control', 'no-cache, no-store, must-revalidate')
        self.send_header('Pragma', 'no-cache')
        self.send_header('Expires', '0')
        super().end_headers()
    def log_message(self, *args):
        pass  # suppress request logs

http.server.test(HandlerClass=NoCacheHandler, port=8765, bind='127.0.0.1')
EOF

SERVER_PID=$!
sleep 1

open http://localhost:8765

echo "Study Buddy is running at http://localhost:8765"
echo "Press Ctrl+C to stop."

wait $SERVER_PID
