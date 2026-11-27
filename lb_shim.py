"""RunPod LB health shim.

LB polls /ping on PORT_HEALTH: 200 = ready, 204 = still initializing.
llama.cpp /health returns 503 while loading, so translate:
- llama /health 200 -> /ping 200
- anything else     -> /ping 204
"""

import os
import urllib.request
from http.server import BaseHTTPRequestHandler, HTTPServer

LLAMA_PORT = os.environ.get("LLAMA_PORT", "8000")
PORT_HEALTH = int(os.environ.get("PORT_HEALTH", "8081"))


def llama_ready() -> bool:
    try:
        with urllib.request.urlopen(
            f"http://127.0.0.1:{LLAMA_PORT}/health", timeout=2
        ) as resp:
            return resp.status == 200
    except Exception:
        return False


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/ping":
            self.send_response(404)
            self.end_headers()
            return
        self.send_response(200 if llama_ready() else 204)
        self.end_headers()

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", PORT_HEALTH), Handler).serve_forever()
