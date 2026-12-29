import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../api_service.dart';
import '../widgets/run_map.dart';

class RunHistoryScreen extends StatefulWidget {
  const RunHistoryScreen({super.key});

  @override
  State<RunHistoryScreen> createState() => _RunHistoryScreenState();
}

class _RunHistoryScreenState extends State<RunHistoryScreen> {
  late final Future<List<dynamic>> _future = ApiService.getRuns();

  void _open(Map<String, dynamic> run) {
    final points = [
      for (final p in run['path'] as List)
        LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble()),
    ];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Rute')),
          body: RunMap(points: points),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Lari')),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final runs = snapshot.data!;
          if (runs.isEmpty) {
            return const Center(child: Text('Belum ada riwayat'));
          }
          return ListView(
            children: [
              for (final r in runs)
                ListTile(
                  leading: const Icon(Icons.directions_run),
                  title: Text(runSummary(
                      r['distance_m'] as int, r['duration_s'] as int)),
                  subtitle: Text('${r['created_at']}'.replaceFirst('T', ' ')),
                  onTap: () => _open(r as Map<String, dynamic>),
                ),
            ],
          );
        },
      ),
    );
  }
}
