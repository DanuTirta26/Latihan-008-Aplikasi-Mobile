import 'dart:async';
 
import 'package:flutter/material.dart';
import '../api_service.dart';
import '../notification_service.dart';
import '../models/chat.dart';
import 'chat_room_screen.dart';
import 'contacts_screen.dart';
import '../utils/chat_format.dart';
import '../widgets/chat_widgets.dart';
 
/// [Materi 10] Daftar percakapan → GET /api/me/chats
/// Diperbarui saat: dibuka, tarik-ke-bawah, ada push chat, dan setiap 10 detik.
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
 
  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}
 
class _ChatListScreenState extends State<ChatListScreen> {
  ChatList? _data;
  List<ChatUser> _contacts = [];
  String _query = '';
  bool _unreadOnly = false;
  String? _error;
  Timer? _pollTimer;
 
  @override
  void initState() {
    super.initState();
    _load();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) => _load());
  }
 
  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
 
  Future<void> _load() async {
    try {
      final data = await ApiService.getChats();
      final contacts = await ApiService.getContacts();
      if (mounted) {
        setState(() {
          _contacts = contacts;
          _data = data;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }
 
  Future<void> _open(Conversation c) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          chatId: c.id,
          title: c.title,
          avatarSeed: c.peer?.id ?? c.id,
        ),
      ),
    );
    _load(); // jumlah belum dibaca berubah setelah chat dibuka
  }
 
  Future<void> _newChat() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContactsScreen()),
    );
    _load();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ChatColors.primary,
        centerTitle: false,
        title: const Text('Satuara',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Aktifkan notifikasi',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => NotificationService.start(ask: true),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Cari percakapan',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF6F5F4),
                isDense: true,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: !_unreadOnly,
                  onSelected: (_) => setState(() => _unreadOnly = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Belum dibaca'),
                  selected: _unreadOnly,
                  onSelected: (_) => setState(() => _unreadOnly = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(onRefresh: _load, child: _buildBody()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: ChatColors.accent,
        foregroundColor: Colors.white,
        tooltip: 'Chat baru',
        onPressed: _newChat,
        child: const Icon(Icons.chat),
      ),
    );
  }
 
  Widget _buildBody() {
    // ListView agar RefreshIndicator tetap bisa ditarik walau isinya pesan error
    if (_data == null && _error == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_data == null) {
      return ListView(children: [
        const SizedBox(height: 120),
        const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
        Center(child: ElevatedButton(onPressed: _load, child: const Text('Coba lagi'))),
      ]);
    }
    final items = _data!.items
        .where((c) =>
            c.title.toLowerCase().contains(_query) &&
            (!_unreadOnly || c.unreadCount > 0))
        .toList();
    // Kontak yang belum pernah diajak chat
    final chatted = {for (final c in _data!.items) c.peer?.id};
    final others = _unreadOnly
        ? <ChatUser>[]
        : _contacts
            .where((u) =>
                !chatted.contains(u.id) &&
                u.displayName.toLowerCase().contains(_query))
            .toList();
    if (items.isEmpty && others.isEmpty) {
      return ListView(children: const [
        SizedBox(height: 80),
        Text('Belum ada yang bisa ditampilkan', textAlign: TextAlign.center),
      ]);
    }
    return ListView(
      children: [
        for (final c in items) _tile(c),
        if (others.isNotEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Kontak', style: TextStyle(color: Colors.grey)),
          ),
        for (final u in others)
          ListTile(
            leading: ChatAvatar(name: u.displayName, seed: u.id),
            title: Text(u.displayName),
            subtitle: const Text('Ketuk untuk mulai chat'),
            onTap: () => _startChat(u),
          ),
      ],
    );
  }

  Future<void> _startChat(ChatUser user) async {
    try {
      final chat = await ApiService.openChat(user.id);
      if (mounted) await _open(chat);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget _tile(Conversation c) {
    final last = c.lastMessage;
    final unread = c.unreadCount > 0;
    final status = c.lastMessageStatus;
 
    return ListTile(
      onTap: () => _open(c),
      leading: ChatAvatar(name: c.title, seed: c.peer?.id ?? c.id),
      title: Text(c.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Row(
        children: [
          if (status != null) ...[StatusTick(status: status), const SizedBox(width: 3)],
          Expanded(
            child: Text((last?.body.startsWith('[foto]') ?? false) ? '📷 Foto' : last?.body ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: unread ? FontWeight.w600 : FontWeight.normal)),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (last != null)
            Text(formatWaktuDaftar(last.createdAt),
                style: TextStyle(fontSize: 12, color: unread ? ChatColors.accent : Colors.grey)),
          const SizedBox(height: 4),
          if (unread)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: ChatColors.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('${c.unreadCount}',
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
