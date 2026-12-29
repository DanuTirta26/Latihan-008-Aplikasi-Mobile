import re
import socket
from pathlib import Path

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.connect(("8.8.8.8", 80))  # tidak mengirim data, hanya mencari IP laptop
ip = s.getsockname()[0]
s.close()

api = Path("lib/api_service.dart")
text = api.read_text(encoding="utf-8")
url = ("static String get baseUrl => kIsWeb\n"
       "      ? 'http://${Uri.base.host}:5000/api'\n"
       f"      : 'http://{ip}:5000/api';")
text, n = re.subn(r"static (?:const|String get) baseUrl[^;]*;", lambda m: url, text)
if not n:
    raise SystemExit("GAGAL: baseUrl tidak ditemukan")
imp = "import 'package:flutter/foundation.dart';\n"
if imp not in text:
    text = imp + text
text = text.replace("'platform': 'web'", "'platform': kIsWeb ? 'web' : 'android'")
api.write_text(text, encoding="utf-8")

path = Path("android/app/src/main/AndroidManifest.xml")
m = path.read_text(encoding="utf-8")
for p in ("INTERNET", "ACCESS_FINE_LOCATION", "ACCESS_COARSE_LOCATION", "POST_NOTIFICATIONS"):
    if f"android.permission.{p}\"" not in m:
        m = m.replace("<application", f'<uses-permission android:name="android.permission.{p}"/>\n    <application', 1)
if "usesCleartextTraffic" not in m:
    m = m.replace("<application", '<application\n        android:usesCleartextTraffic="true"', 1)
m = re.sub(r'android:label="[^"]*"', 'android:label="Satuara"', m, count=1)
path.write_text(m, encoding="utf-8")
print(f"Siap untuk HP. Alamat server: http://{ip}:5000")
