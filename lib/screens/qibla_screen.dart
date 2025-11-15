import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  Position? _currentPosition;
  double? _deviceHeading;
  StreamSubscription<Position>? _posStreamSub;
  StreamSubscription<CompassEvent?>? _compassSub;

  static const double kaabaLat = 21.422487;
  static const double kaabaLon = 39.826206;

  @override
  void initState() {
    super.initState();
    _initLocationAndCompass();
  }

  @override
  void dispose() {
    _posStreamSub?.cancel();
    _compassSub?.cancel();
    super.dispose();
  }

  Future<void> _initLocationAndCompass() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Aktifkan layanan lokasi')));
      }
      return;
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() => _currentPosition = pos);
    } catch (e) {
      // ignore
    }

    // listen posisi
    _posStreamSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(distanceFilter: 10),
    ).listen(
      (Position p) => setState(() => _currentPosition = p),
      onError: (err) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error posisi: $err')),
          );
        }
      },
    );

    // listen kompas
    final compassEvents = FlutterCompass.events;
    if (compassEvents != null) {
      _compassSub = compassEvents.listen(
        (CompassEvent? event) {
          if (event?.heading != null) {
            setState(() => _deviceHeading = event!.heading);
          }
        },
        onError: (err) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error kompas: $err')),
            );
          }
        },
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sensor kompas tidak tersedia pada perangkat ini.')),
        );
      }
    }
  }

  double _calculateBearing(double lat1, double lon1, double lat2, double lon2) {
    final phi1 = _degToRad(lat1);
    final phi2 = _degToRad(lat2);
    final deltaLon = _degToRad(lon2 - lon1);

    final y = math.sin(deltaLon) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(deltaLon);
    final brng = math.atan2(y, x);

    return (_radToDeg(brng) + 360) % 360;
  }

  double _degToRad(double deg) => deg * (math.pi / 180.0);
  double _radToDeg(double rad) => rad * (180.0 / math.pi);

  @override
  Widget build(BuildContext context) {
    String subtitle;
    double? qiblaAngle;

    if (_currentPosition == null) {
      subtitle = 'Menunggu lokasi...';
    } else {
      subtitle =
          'Lokasi: ${_currentPosition!.latitude.toStringAsFixed(5)}, ${_currentPosition!.longitude.toStringAsFixed(5)}';
      qiblaAngle = _calculateBearing(_currentPosition!.latitude,
          _currentPosition!.longitude, kaabaLat, kaabaLon);
    }

    double? difference;
    if (_deviceHeading != null && qiblaAngle != null) {
      difference = (qiblaAngle - _deviceHeading! + 360) % 360;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Petunjuk Arah Kiblat')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(subtitle),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: qiblaAngle == null
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 220,
                                  height: 220,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(width: 4)),
                                  child: const Center(child: Text('Kompas')),
                                ),
                                if (difference != null)
                                  Transform.rotate(
                                    angle: _degToRad(difference),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.arrow_upward, size: 64),
                                        const SizedBox(height: 8),
                                        Text(
                                            'Arah ke Kaaba: ${qiblaAngle.toStringAsFixed(1)}°'),
                                        const SizedBox(height: 4),
                                        Text(
                                            'Heading device: ${_deviceHeading!.toStringAsFixed(1)}°'),
                                      ],
                                    ),
                                  ),
                                if (difference == null)
                                  const Text('Heading device tidak tersedia')
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text('Qibla bearing: ${qiblaAngle.toStringAsFixed(2)}°')
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: () async {
                  try {
                    final p = await Geolocator.getCurrentPosition(
                        desiredAccuracy: LocationAccuracy.high);
                    setState(() => _currentPosition = p);
                  } catch (e) {
                    // ignore
                  }
                },
                child: const Text('Refresh Lokasi'))
          ],
        ),
      ),
    );
  }
}
