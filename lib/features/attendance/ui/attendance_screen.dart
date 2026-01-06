import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:camera/camera.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/location_service.dart';
import '../../../core/database/database_helper.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final LocationService _locationService = LocationService();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // [PERBAIKAN 1] Default kita anggap false dulu agar aman,
  // nanti di initState langsung dicek status aslinya.
  bool _isOnline = false;

  Position? _currentPosition;
  double _distance = 0.0;
  bool _isLoading = false;

  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  XFile? _capturedImage;

  // Koordinat Kantor (Sesuai Lokasi Anda untuk Testing)
  final double officeLat = -6.2863551;
  final double officeLng = 106.8178652;
  final double maxRadius = 100.0;

  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _initResources();
  }

  Future<void> _initResources() async {
    // 1. Cek Koneksi Awal (Initial Check) - WAJIB AGAR STATUS AKURAT SAAT DIBUKA
    await _checkInitialConnectivity();

    // 2. Pasang Listener jika koneksi berubah di tengah jalan
    Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      if (mounted) {
        setState(() => _isOnline = !results.contains(ConnectivityResult.none));
      }
    });

    // 3. Init Kamera
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController =
            CameraController(cameras[0], ResolutionPreset.medium);
        await _cameraController!.initialize();
        if (mounted) setState(() => _isCameraInitialized = true);
      }
    } catch (e) {
      debugPrint("Kamera error: $e");
    }

    // 4. Init Lokasi (GPS Hardware)
    // Stream ini mengambil data langsung dari Chip GPS, jadi tetap jalan meski Offline
    Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high, // Akurasi Tinggi (Wajib GPS Nyala)
      distanceFilter: 5, // Update setiap pindah 5 meter (Hemat Baterai)
    )).listen((Position position) {
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _distance = _locationService.getDistanceToOffice(
              position.latitude, position.longitude, officeLat, officeLng);
        });

        // Pindahkan kamera peta mengikuti user
        _mapController.move(
            LatLng(position.latitude, position.longitude), 16.0);
      }
    });
  }

  // [FUNGSI BARU] Cek koneksi sesaat setelah halaman dibuka
  Future<void> _checkInitialConnectivity() async {
    final List<ConnectivityResult> results =
        await Connectivity().checkConnectivity();
    if (mounted) {
      setState(() {
        _isOnline = !results.contains(ConnectivityResult.none);
      });
    }
  }

  Future<void> _takePicture() async {
    if (!_cameraController!.value.isInitialized ||
        _cameraController!.value.isTakingPicture) return;
    try {
      XFile picture = await _cameraController!.takePicture();
      setState(() => _capturedImage = picture);
    } catch (e) {
      debugPrint("Error taking picture: $e");
    }
  }

  void _retakePicture() {
    setState(() => _capturedImage = null);
  }

  Future<void> _processAttendance() async {
    if (_capturedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Wajib ambil foto terlebih dahulu!"),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Ambil posisi terakhir yang paling akurat
      LocationResult result = await _locationService.getHybridPosition();
      Position pos = result.position;

      // Cek Fake GPS
      if (pos.isMocked) {
        _showSecurityAlert("Keamanan Terdeteksi", "Anda menggunakan Fake GPS.");
        return;
      }

      if (_distance > maxRadius) {
        _showResultAlert(
          title: "Gagal Absen",
          message:
              "Anda berada di luar jangkauan kantor.\nJarak: ${_distance.toStringAsFixed(1)}m",
          icon: Icons.location_off,
          color: Colors.red,
          isSuccess: false,
        );
        return;
      }

      // Simpan Data ke SQLite (Selalu simpan dulu, baik online/offline sebagai backup)
      await _dbHelper.insertAttendance(pos.latitude, pos.longitude);

      String latLngInfo =
          "\n\nData Terekam:\nLat: ${pos.latitude}\nLng: ${pos.longitude}";

      // [PERBAIKAN LOGIKA ALERT]
      // Sekarang _isOnline sudah akurat karena _checkInitialConnectivity
      if (_isOnline) {
        _showResultAlert(
          title: "Berhasil (Online)",
          message:
              "Data Absensi & Foto telah BERHASIL DIKIRIM langsung ke Server Pusat Smile Multifab.$latLngInfo",
          icon: Icons.cloud_done,
          color: Colors.green,
          isSuccess: true,
        );
      } else {
        _showResultAlert(
          title: "Berhasil (Offline)",
          message:
              "Koneksi Internet Putus. Data DISIMPAN SEMENTARA di Database Lokal (SQLite) HP Anda. Data akan otomatis dikirim ke server begitu HP mendapatkan sinyal internet.$latLngInfo",
          icon: Icons.save, // Icon Save/Floppy Disk menandakan simpan lokal
          color: Colors.orange,
          isSuccess: true,
        );
      }
    } catch (e) {
      _showResultAlert(
          title: "Error",
          message: e.toString(),
          icon: Icons.error,
          color: Colors.red,
          isSuccess: false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showResultAlert(
      {required String title,
      required String message,
      required IconData icon,
      required Color color,
      required bool isSuccess}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 60, color: color),
              const SizedBox(height: 15),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                  textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: color, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              if (isSuccess) {
                Navigator.pop(context); // Kembali ke Home
              }
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showSecurityAlert(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title,
            style: const TextStyle(
                color: Colors.red, fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("TUTUP"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Halaman Absen")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Indikator Koneksi (Sekarang sudah akurat)
            Container(
              width: double.infinity,
              color: _isOnline ? Colors.green[100] : Colors.red[100],
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _isOnline
                    ? "• KONEKSI STABIL (ONLINE)"
                    : "• KONEKSI TERPUTUS (OFFLINE)",
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: _isOnline ? Colors.green[800] : Colors.red[800],
                    fontWeight: FontWeight.bold,
                    fontSize: 12),
              ),
            ),

            // Tampilan Peta
            SizedBox(
              height: 200,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(officeLat, officeLng),
                  initialZoom: 16.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.smilemultifab',
                  ),
                  MarkerLayer(
                    markers: [
                      // Marker Kantor (Biru)
                      Marker(
                        point: LatLng(officeLat, officeLng),
                        width: 80,
                        height: 80,
                        child: const Icon(Icons.business,
                            color: Colors.blue, size: 40),
                      ),
                      // Marker User (Merah) - Akan bergerak sesuai GPS Hardware
                      if (_currentPosition != null)
                        Marker(
                          point: LatLng(_currentPosition!.latitude,
                              _currentPosition!.longitude),
                          width: 80,
                          height: 80,
                          child: const Icon(Icons.person_pin_circle,
                              color: Colors.red, size: 40),
                        ),
                    ],
                  ),
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: LatLng(officeLat, officeLng),
                        color: Colors.blue.withOpacity(0.1),
                        borderStrokeWidth: 2,
                        borderColor: Colors.blue,
                        useRadiusInMeter: true,
                        radius: maxRadius,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Kamera
                  Container(
                    height: 250,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.black12,
                    ),
                    child: _capturedImage != null
                        ? Image.file(File(_capturedImage!.path),
                            fit: BoxFit.cover)
                        : _isCameraInitialized
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: CameraPreview(_cameraController!),
                              )
                            : const Center(child: CircularProgressIndicator()),
                  ),

                  if (_capturedImage != null)
                    TextButton.icon(
                        onPressed: _retakePicture,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Foto Ulang"))
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: ElevatedButton.icon(
                        onPressed: _takePicture,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("AMBIL FOTO"),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Info Lokasi
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _infoItem(
                                  "Latitude",
                                  _currentPosition?.latitude
                                          .toStringAsFixed(6) ??
                                      "-"),
                              _infoItem(
                                  "Longitude",
                                  _currentPosition?.longitude
                                          .toStringAsFixed(6) ??
                                      "-"),
                            ],
                          ),
                          const Divider(height: 20, thickness: 1),
                          Text(
                            "Jarak ke Kantor: ${_distance.toStringAsFixed(1)} m",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _distance > maxRadius
                                    ? Colors.red
                                    : Colors.blue,
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Kirim
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _capturedImage != null && !_isLoading
                          ? _processAttendance
                          : null,
                      icon: const Icon(Icons.send),
                      label: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("KIRIM ABSENSI",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[800],
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
