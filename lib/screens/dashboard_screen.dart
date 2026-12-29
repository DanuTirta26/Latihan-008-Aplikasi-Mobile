import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../notification_service.dart';
import 'chat_list_screen.dart';
import 'inbox_screen.dart';
import 'profile_screen.dart';
import 'run_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _menu = [
    (Icons.chat_bubble, 'Chat'),
    (Icons.directions_run, 'Lari'),
    (Icons.inbox, 'Inbox'),
    (Icons.person, 'Profil'),
    (Icons.logout, 'Keluar'),
  ];
  static const _pages = [
    ChatListScreen(),
    RunScreen(),
    InboxScreen(),
    ProfileScreen(),
  ];

  int _index = 0;
  final _visited = <int>{0};

  void _select(int i) {
    if (i == _pages.length) {
      NotificationService.stop()
          .whenComplete(FirebaseAuth.instance.signOut);
      return;
    }
    setState(() {
      _index = i;
      _visited.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 600;
    // Halaman yang sudah dibuka tetap hidup (rekaman lari tidak putus)
    final body = IndexedStack(
      index: _index,
      children: [
        for (var i = 0; i < _pages.length; i++)
          _visited.contains(i) ? _pages[i] : const SizedBox(),
      ],
    );
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final (icon, label) in _menu)
                  NavigationRailDestination(
                      icon: Icon(icon), label: Text(label)),
              ],
            ),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final (icon, label) in _menu)
                  NavigationDestination(icon: Icon(icon), label: label),
              ],
            ),
    );
  }
}
