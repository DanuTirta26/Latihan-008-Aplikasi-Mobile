import 'package:flutter/foundation.dart';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'models/chat.dart';

/// Error dari API, berisi pesan yang siap ditampilkan ke user.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  // Chrome di laptop yang sama dengan server
  static String get baseUrl => kIsWeb
      ? 'http://${Uri.base.host}:5000/api'
      : 'http://192.168.1.4:5000/api';

  static Future<Map<String, dynamic>> _send(String method, String path,
      {Map<String, dynamic>? body}) async {
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      final request = http.Request(method, Uri.parse('$baseUrl$path'))
        ..headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await http.Response.fromStream(
        await request.send().timeout(const Duration(seconds: 15)),
      );
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 300) {
        throw ApiException('${json['message'] ?? 'Error ${response.statusCode}'}');
      }
      return json;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Tidak bisa menghubungi server: $e');
    }
  }

  /// Daftarkan user ke MySQL. Wajib sebelum memakai chat.
  static Future<void> login() async {
    await _send('POST', '/me/login');
  }

  // ================================================================
  //  BAGIAN 3 — [Materi 10] Chat
  // ================================================================

  /// GET /api/me/contacts?search= — user yang bisa diajak chat.
  static Future<List<ChatUser>> getContacts({String search = ''}) async {
    final query = search.isEmpty ? '' : '?search=${Uri.encodeQueryComponent(search)}';
    final json = await _send('GET', '/me/contacts$query');
    return (json['data'] as List)
        .map((item) => ChatUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/me/chats — daftar percakapan + total belum dibaca.
  static Future<ChatList> getChats() async {
    final json = await _send('GET', '/me/chats');
    final items = (json['data'] as List)
        .map((item) => Conversation.fromJson(item as Map<String, dynamic>))
        .toList();
    return ChatList(items: items, totalUnread: json['total_unread'] as int? ?? 0);
  }

  /// POST /api/me/chats — buka chat dengan user lain (dibuat jika belum ada).
  static Future<Conversation> openChat(int userId) async {
    final json = await _send('POST', '/me/chats', body: {'user_id': userId});
    return Conversation.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// GET /api/me/chats/{id}/messages
  ///   afterId  → hanya pesan BARU setelah id ini (polling)
  ///   beforeId → pesan LAMA sebelum id ini (scroll ke atas)
  static Future<MessagePage> getMessages(int chatId, {int? afterId, int? beforeId}) async {
    final params = <String>[
      if (afterId != null) 'after_id=$afterId',
      if (beforeId != null) 'before_id=$beforeId',
    ];
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    final json = await _send('GET', '/me/chats/$chatId/messages$query');
    return MessagePage(
      messages: (json['data'] as List)
          .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
          .toList(),
      deliveredUpTo: json['delivered_up_to'] as int? ?? 0,
      readUpTo: json['read_up_to'] as int? ?? 0,
      hasMore: json['has_more'] as bool? ?? false,
    );
  }

  /// POST /api/me/chats/{id}/messages — kirim pesan.
  /// clientId yang sama boleh dikirim ulang: server tidak akan membuat pesan dobel.
  static Future<ChatMessage> sendMessage(int chatId, String body, String clientId) async {
    final json = await _send('POST', '/me/chats/$chatId/messages',
        body: {'body': body, 'client_id': clientId});
    return ChatMessage.fromJson(json['data'] as Map<String, dynamic>);
  }

  /// PATCH /api/me/chats/{id}/read — semua pesan di chat ini sudah dibaca.
  static Future<void> markChatRead(int chatId) async {
    await _send('PATCH', '/me/chats/$chatId/read');
  }

  static Future<Map<String, dynamic>> getProfile() async =>
      (await _send('GET', '/me'))['data'] as Map<String, dynamic>;

  static Future<void> updateProfile(Map<String, dynamic> data) async {
    await _send('PUT', '/me', body: data);
  }

  static Future<List<dynamic>> getNotifications() async =>
      (await _send('GET', '/me/notifications'))['data'] as List<dynamic>;

  static Future<void> markAllRead() async {
    await _send('PATCH', '/me/notifications/read-all');
  }

  static Future<List<dynamic>> getRuns() async =>
      (await _send('GET', '/me/runs'))['data'] as List<dynamic>;

  static Future<void> saveRun(Map<String, dynamic> run) async {
    await _send('POST', '/me/runs', body: run);
  }

  static Future<void> registerDevice(String token) async {
    await _send('POST', '/me/devices',
        body: {'fcm_token': token, 'platform': kIsWeb ? 'web' : 'android'});
  }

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
