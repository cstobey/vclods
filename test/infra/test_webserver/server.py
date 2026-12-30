#!/usr/bin/python3
"""Test web server for the test suite. Standard library only (python 3.6+); listens on loopback only.

Routes:
  /cgi-bin/query            echoes the query string or POST body as {"a":...,"total":2} (same as the upstream CGI)
  /status/<code>            answers with that HTTP status
  /retry/<key>[/<seconds>]  first request for <key>: 429 with Retry-After ("date" sends an HTTP date); later: 200
  /redirect                 301 to /page_1.json
  /capture/<name>           POST: appends the body to $NT_CAPTURE_DIR/<name> (stands in for Slack)
  anything else             static files from this directory
"""
import json
import os
import re
import sys
import time
from email.utils import formatdate
from http.server import HTTPServer, SimpleHTTPRequestHandler
from socketserver import ThreadingMixIn
from urllib.parse import unquote_plus, urlsplit

CAPTURE_DIR = os.environ.get("NT_CAPTURE_DIR", ".")
SAFE_NAME = re.compile(r"^[A-Za-z0-9_-]+$")
retry_seen = set()


class Handler(SimpleHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def reply(self, code, body, headers=()):
        data = (body + "\n").encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        for key, value in headers:
            self.send_header(key, value)
        self.end_headers()
        self.wfile.write(data)

    def route(self, post_data):
        url = urlsplit(self.path)
        parts = [p for p in url.path.split("/") if p]
        if url.path == "/cgi-bin/query":
            answer = url.query or post_data or "Empty Query String"
            self.reply(200, json.dumps({"a": answer, "total": 2}, separators=(",", ":")))
        elif len(parts) == 2 and parts[0] == "status" and parts[1].isdigit():
            self.reply(int(parts[1]), json.dumps({"status": int(parts[1])}))
        elif len(parts) in (2, 3) and parts[0] == "retry" and SAFE_NAME.match(parts[1]):
            if parts[1] in retry_seen:
                self.reply(200, json.dumps({"retried": parts[1]}))
            else:
                retry_seen.add(parts[1])
                wait = parts[2] if len(parts) == 3 else "1"
                if wait == "date":
                    wait = formatdate(time.time() + 2, usegmt=True)
                self.reply(429, json.dumps({"status": 429}), [("Retry-After", wait)])
        elif url.path == "/redirect":
            self.send_response(301)
            self.send_header("Location", "/page_1.json")
            self.send_header("Content-Length", "0")
            self.end_headers()
        elif len(parts) == 2 and parts[0] == "capture" and SAFE_NAME.match(parts[1]) and post_data is not None:
            with open(os.path.join(CAPTURE_DIR, parts[1]), "a") as handle:
                # Slack style posts arrive as a form field: payload=<url encoded json>
                handle.write((unquote_plus(post_data[8:]) if post_data.startswith("payload=") else post_data) + "\n")
            self.reply(200, "ok")
        else:
            return False
        return True

    def do_GET(self):
        if not self.route(None):
            super().do_GET()

    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length).decode("utf-8", "replace") if length else ""
        if not self.route(body):
            self.reply(404, json.dumps({"status": 404}))


class Server(ThreadingMixIn, HTTPServer):
    daemon_threads = True


if __name__ == "__main__":
    Server(("127.0.0.1", int(sys.argv[1]) if len(sys.argv) > 1 else 9002), Handler).serve_forever()
