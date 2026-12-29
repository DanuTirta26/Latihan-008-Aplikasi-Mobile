import 'package:flutter/material.dart';

import '../api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _labels = {'name': 'Nama', 'nim': 'NIM', 'prodi': 'Prodi'};
  final _fields = {for (final k in _labels.keys) k: TextEditingController()};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _show(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.getProfile();
      if (!mounted) return;
      for (final e in _fields.entries) {
        e.value.text = '${data[e.key] ?? ''}';
      }
    } on ApiException catch (e) {
      _show(e.message);
    }
  }

  Future<void> _save() async {
    try {
      await ApiService.updateProfile({
        for (final e in _fields.entries)
          if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
      });
      _show('Profil disimpan');
    } on ApiException catch (e) {
      _show(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          for (final e in _fields.entries)
            TextField(
              controller: e.value,
              decoration: InputDecoration(labelText: _labels[e.key]),
            ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
