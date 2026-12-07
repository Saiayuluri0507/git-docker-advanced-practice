import json
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, HTTPServer

HOST = "0.0.0.0"
PORT = 8000

class AppHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            payload = {
                "service": "secure-cicd-app",
                "status": "healthy",
                "timestamp": datetime.now(timezone.utc).isoformat(),
            }
            body = json.dumps(payload, indent=2) + "\n"
            content_type = "application/json"
        elif self.path == "/":
            body = (
                "Secure CI/CD application\n"
                "Status: healthy\n"
                "Traffic path: client -> Nginx reverse proxy -> Python application\n"
            )
            content_type = "text/plain"
        else:
            body = "Not found\n"
            content_type = "text/plain"
            self.send_response(404)
            self.send_header("Content-Type", content_type)
            self.send_header("Content-Length", str(len(body.encode())))
            self.end_headers()
            self.wfile.write(body.encode())
            return

        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body.encode())))
        self.end_headers()

        self.wfile.write(body.encode())

    def log_message(self, format, *args):
        print(format % args, flush=True)


if __name__ == "__main__":
    print(f"Application listening on port {PORT}", flush=True)
    server = HTTPServer((HOST, PORT), AppHandler)
    server.serve_forever()
