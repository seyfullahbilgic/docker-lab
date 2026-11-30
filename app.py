"""HTTP counter for a local Docker networking and volume exercise."""
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

STATE = Path("/data/counter")


def count():
    return int(STATE.read_text()) if STATE.exists() else 0


class Handler(BaseHTTPRequestHandler):
    def reply(self, code, text):
        body = (text + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/healthz":
            self.reply(200, "ok")
        elif self.path == "/":
            self.reply(200, str(count()))
        else:
            self.reply(404, "unknown route")

    def do_POST(self):
        if self.path != "/increment":
            self.reply(404, "unknown route")
            return
        value = count() + 1
        temporary = STATE.with_suffix(".tmp")
        temporary.write_text(str(value))
        temporary.replace(STATE)
        self.reply(200, str(value))


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
