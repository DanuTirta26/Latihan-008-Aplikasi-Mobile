"""Jalankan dari folder project Flutter: python pasang_foto.py"""
import sys
from pathlib import Path

server = Path(sys.argv[1]) if len(sys.argv) > 1 else (
    Path.home() / "Downloads/notification_api--11/notification_api")
files = {}


def patch(path, old, new, count=1):
    text = files.get(path) or path.read_text(encoding="utf-8")
    if new not in text:
        if old not in text:
            raise SystemExit(f"GAGAL: {path.name} tidak cocok ({old[:40]!r}). Tidak ada yang diubah.")
        text = text.replace(old, new, count)
    files[path] = text


PHOTO_API = r'''"""Upload & tampilkan foto chat"""
import re
import uuid
from pathlib import Path

from flask import Blueprint, g, request, send_from_directory

from auth import require_firebase_user
from responses import error, ok

bp = Blueprint("photo_api", __name__, url_prefix="/api")
FOLDER = Path(__file__).resolve().parent.parent / "uploads"
MAX_BYTES = 5 * 1024 * 1024


@bp.post("/me/photos")
@require_firebase_user
def upload():
    if g.user is None:
        return error("Login dulu", 404)
    if (request.content_length or 0) > MAX_BYTES:
        return error("Foto maksimal 5 MB", 413)
    data = request.get_data()
    if data[:3] == b"\xff\xd8\xff":
        ext = "jpg"
    elif data[:8] == b"\x89PNG\r\n\x1a\n":
        ext = "png"
    elif data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        ext = "webp"
    else:
        return error("File bukan foto JPG/PNG/WEBP", 422)
    if len(data) > MAX_BYTES:
        return error("Foto maksimal 5 MB", 413)
    FOLDER.mkdir(exist_ok=True)
    name = f"{uuid.uuid4().hex}.{ext}"
    (FOLDER / name).write_bytes(data)
    return ok({"name": name}, "Foto tersimpan", 201)


@bp.get("/photos/<name>")
def show(name):
    if not re.fullmatch(r"[0-9a-f]{32}\.(jpg|png|webp)", name):
        return error("Tidak ditemukan", 404)
    return send_from_directory(FOLDER, name)
'''

# ---- server
patch(server / "app.py", "app.register_blueprint(mobile_api.bp)",
      "app.register_blueprint(mobile_api.bp)\nfrom routes import photo_api\napp.register_blueprint(photo_api.bp)")
patch(server / "routes/chat_api.py", "body=text[:100],",
      'body="📷 Foto" if text.startswith("[foto]") else text[:100],')

# ---- app
api = Path("lib/api_service.dart")
text = api.read_text(encoding="utf-8")
if "uploadPhoto" not in text:
    text = text.rstrip()[:-1] + """
  static Future<String> uploadPhoto(List<int> bytes) async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    final response = await http
        .post(Uri.parse('$baseUrl/me/photos'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/octet-stream',
            },
            body: bytes)
        .timeout(const Duration(seconds: 60));
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 300) throw ApiException('${json['message']}');
    return json['data']['name'] as String;
  }
}
"""
files[api] = text

room = Path("lib/screens/chat_room_screen.dart")
patch(room, "import 'package:flutter/material.dart';",
      "import 'package:flutter/material.dart';\nimport 'package:image_picker/image_picker.dart';")
patch(room, "  Future<void> _send() async {\n    final text = _input.text.trim();",
      """  Future<void> _sendPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1280, imageQuality: 80);
      if (file == null) return;
      final name = await ApiService.uploadPhoto(await file.readAsBytes());
      if (!mounted) return;
      final pending = ChatMessage.pending(
        conversationId: widget.chatId,
        body: '[foto]$name',
        clientId: _newClientId(),
      );
      setState(() => _messages.add(pending));
      _scrollToBottom();
      await _deliver(pending);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal kirim foto: $e')));
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();""")
patch(room, "          children: [\n            Expanded(\n              child: Container(",
      """          children: [
            IconButton(
              tooltip: 'Kirim foto',
              icon: const Icon(Icons.photo),
              onPressed: _sendPhoto,
            ),
            Expanded(
              child: Container(""")

widgets = Path("lib/widgets/chat_widgets.dart")
patch(widgets, "import 'package:flutter/material.dart';",
      "import 'package:flutter/material.dart';\nimport '../api_service.dart';")
patch(widgets, "child: Text(message.body, style: const TextStyle(fontSize: 15.5)),",
      """child: message.body.startsWith('[foto]')
                ? Image.network(
                    '${ApiService.baseUrl}/photos/${message.body.substring(6)}',
                    width: 240,
                    errorBuilder: (_, _, _) => const Text('Foto tidak bisa dimuat'),
                  )
                : Text(message.body, style: const TextStyle(fontSize: 15.5)),""")

chats = Path("lib/screens/chat_list_screen.dart")
patch(chats, "child: Text(last?.body ?? '',",
      "child: Text((last?.body.startsWith('[foto]') ?? false) ? '📷 Foto' : last?.body ?? '',")

(server / "routes/photo_api.py").write_text(PHOTO_API, encoding="utf-8")
for path, content in files.items():
    path.write_text(content, encoding="utf-8")
print("Fitur foto terpasang")
