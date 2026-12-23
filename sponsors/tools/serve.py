#!/usr/bin/env python3
"""Serves the sponsors page: sponsors/ at /, and the repository's models/ at /models/ (read only).

Only these two folders are reachable, so the rest of the repository (save, .env, ...) is not.
Run: python3 sponsors/tools/serve.py [port] [page]   (default 3000, all interfaces; page: what "/"
shows instead of index.html, e.g. "preview.html?car=lancia_abarth_037" for one car's liveries)
"""
import functools
import http.server
import os
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
SPONSORS = os.path.dirname(TOOLS)
MODELS = os.path.join(os.path.dirname(SPONSORS), "models")


class Handler(http.server.SimpleHTTPRequestHandler):
    home = None

    def do_GET(self):
        if self.home and self.path.split("?", 1)[0] == "/":
            self.send_response(302)
            self.send_header("Location", "/" + self.home)
            self.end_headers()
            return
        super().do_GET()

    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map,
                      ".obj": "text/plain", ".md": "text/markdown; charset=utf-8", ".svg": "image/svg+xml"}

    def translate_path(self, path):
        clean = path.split("?", 1)[0].split("#", 1)[0]
        if clean == "/models" or clean.startswith("/models/"):
            rel = clean[len("/models"):].lstrip("/")
            full = os.path.realpath(os.path.join(MODELS, rel))
            if full == MODELS or full.startswith(MODELS + os.sep):
                return full
            return os.path.join(MODELS, "__outside__")   # -> 404
        return super().translate_path(path)

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


def main():
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
    Handler.home = sys.argv[2] if len(sys.argv) > 2 else None
    handler = functools.partial(Handler, directory=SPONSORS)
    with http.server.ThreadingHTTPServer(("0.0.0.0", port), handler) as server:
        print(f"serving {SPONSORS} (+ /models/) on port {port}", flush=True)
        server.serve_forever()


if __name__ == "__main__":
    main()
