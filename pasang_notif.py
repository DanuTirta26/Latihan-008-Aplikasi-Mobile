import re
from pathlib import Path

options = Path("lib/firebase_options.dart").read_text(encoding="utf-8")
block = re.search(r"FirebaseOptions web = FirebaseOptions\((.*?)\);", options, re.S)
if not block:
    raise SystemExit("GAGAL: konfigurasi web tidak ditemukan")
config = dict(re.findall(r"(\w+):\s*'([^']*)'", block.group(1)))
body = ", ".join(f"{k}: '{v}'" for k, v in config.items())
sw = f"""importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');
firebase.initializeApp({{ {body} }});
firebase.messaging();
"""
Path("web/firebase-messaging-sw.js").write_text(sw, encoding="utf-8")
print("Notifikasi web terpasang")
