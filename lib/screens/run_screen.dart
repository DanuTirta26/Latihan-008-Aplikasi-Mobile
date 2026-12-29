import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../api_service.dart';
import '../widgets/run_map.dart';
import 'run_history_screen.dart';

class RunScreen extends StatefulWidget {
  const RunScreen({super.key});

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  final _map = MapController();
  final _watch = Stopwatch();
  final List<LatLng> _points = [];
  StreamSubscription<Position>? _gps;
  Timer? _ticker;
  double _meters = 0;
  bool _unsaved = false;
  bool _busy = false;

  bool get _running => _gps != null;

  @override
  void dispose() {
    _gps?.cancel();
    _ticker?.cancel();
    super.dispose();
  }

  void _show(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (!mounted) return;
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => _busy = false);
      _show('Izin lokasi ditolak');
      return;
    }
    _points.clear();
    _meters = 0;
    _watch
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    _gps = Geolocator.getPositionStream().listen(
      _onPosition,
      onError: (e) => _show('GPS: $e'),
    );
    setState(() {
      _busy = false;
      _unsaved = false;
    });
  }

  void _onPosition(Position p) {
    if (p.accuracy > 100) return; // titik terlalu meleset
    final point = LatLng(p.latitude, p.longitude);
    if (_points.isNotEmpty) {
      final step = Geolocator.distanceBetween(_points.last.latitude,
          _points.last.longitude, point.latitude, point.longitude);
      if (step < 5) return; // abaikan goyangan GPS
      _meters += step;
    }
    setState(() => _points.add(point));
    if (_points.length > 1) _map.move(point, _map.camera.zoom);
    if (_points.length == 1) _map.move(point, 16);
  }

  void _stop() {
    _gps?.cancel();
    _gps = null;
    _ticker?.cancel();
    _watch.stop();
    setState(() => _unsaved = _watch.elapsed.inSeconds > 0);
    _save();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ApiService.saveRun({
        'distance_m': _meters.round(),
        'duration_s': _watch.elapsed.inSeconds,
        'path': [
          for (final p in _points) [p.latitude, p.longitude],
        ],
      });
      _unsaved = false;
      _show('Lari tersimpan');
    } on ApiException catch (e) {
      _show(e.message);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lari'),
        actions: [
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RunHistoryScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: RunMap(points: _points, controller: _map)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  runSummary(_meters.round(), _watch.elapsed.inSeconds),
                  style: const TextStyle(fontSize: 26),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : (_running ? _stop : _start),
                  child: Text(_running ? 'Selesai' : 'Mulai lari'),
                ),
                if (_unsaved && !_busy)
                  TextButton(onPressed: _save, child: const Text('Simpan ulang')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
