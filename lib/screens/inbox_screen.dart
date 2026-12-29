import 'package:flutter/material.dart';

import '../api_service.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late Future<List<dynamic>> _future = ApiService.getNotifications();

  Future<void> _readAll() async {
    try {
      await ApiService.markAllRead();
      if (!mounted) return;
      setState(() {
        _future = ApiService.getNotifications();
      });
    } on ApiException catch (e) {
      debugPrint('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kotak Masuk'),
        actions: [
          IconButton(
            tooltip: 'Tandai semua dibaca',
            icon: const Icon(Icons.done_all),
            onPressed: _readAll,
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada notifikasi'));
          }
          return ListView(
            children: [
              for (final n in items)
                ListTile(
                  leading: Icon(
                    n['is_read'] == true || n['is_read'] == 1
                        ? Icons.drafts
                        : Icons.mark_email_unread,
                  ),
                  title: Text('${n['title']}'),
                  subtitle: Text('${n['body']}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
