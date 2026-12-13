import http.server,socketserver
class H(http.server.BaseHTTPRequestHandler):
    def _r(self):
        self.send_response(401); self.send_header('WWW-Authenticate','Bearer'); self.send_header('Content-Length','0'); self.end_headers()
    do_POST=_r; do_GET=_r
    def log_message(self,*a): pass
socketserver.TCPServer.allow_reuse_address=True
socketserver.TCPServer(('127.0.0.1',8931),H).serve_forever()
