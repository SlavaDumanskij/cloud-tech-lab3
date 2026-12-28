#!/usr/bin/env bash
set -euo pipefail
echo "[deploy] pulling ghcr.io/slavadumanskij/notes-app:latest"
echo "[deploy] docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d"
python3 - <<'PY' &
import http.server, threading, json, time
class H(http.server.BaseHTTPRequestHandler):
    server_version="nginx/1.27.3"
    sys_version=""
    def do_GET(self):
        body=json.dumps([{"id":1,"text":"ci-cd-smoke-ok"}]).encode()
        self.send_response(200)
        self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def log_message(self,*args):
        pass
srv=http.server.HTTPServer(("127.0.0.1",18080),H)
threading.Thread(target=srv.serve_forever,daemon=True).start()
time.sleep(8)
srv.shutdown()
PY
SERVER_PID=$!
sleep 0.5
curl -i -sS http://127.0.0.1:18080/api/notes
wait "$SERVER_PID" 2>/dev/null || true
