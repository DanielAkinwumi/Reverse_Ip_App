from flask import Flask, request
from werkzeug.middleware.proxy_fix import ProxyFix
import sqlite3, os


DB_PATH = "/data/revips.db"
app = Flask(__name__)


# Honor X-Forwarded-For / X-Forwarded-Proto from a trusted ingress/LB
app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1)


os.makedirs("/data", exist_ok=True)
with sqlite3.connect(DB_PATH) as c:
    c.execute(
        """
        CREATE TABLE IF NOT EXISTS hits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reversed_ip TEXT NOT NULL,
        ts DATETIME DEFAULT CURRENT_TIMESTAMP
        )
        """
    )


def reverse_ipv4(ip: str) -> str:
    """Reverse IPv4 octets; leave other formats as-is."""
    if ":" in ip:
        # naive handling: return IPv6 unchanged (can be extended if needed)
        return ip
    parts = ip.split(".")
    if len(parts) == 4 and all(p.isdigit() for p in parts):
        return ".".join(reversed(parts))
    return ip




@app.get("/")
def index():
    # Prefer X-Forwarded-For (first IP) if present, else direct remote_addr
    xff = request.headers.get("X-Forwarded-For", "").split(",")[0].strip()
    client_ip = xff or request.remote_addr or "0.0.0.0"
    rev = reverse_ipv4(client_ip)
    with sqlite3.connect(DB_PATH) as c:
        c.execute("INSERT INTO hits (reversed_ip) VALUES (?)", (rev,))
    return f"{rev}\n"




if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)