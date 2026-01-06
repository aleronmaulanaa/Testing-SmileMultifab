import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:geolocator/geolocator.dart';
import 'attendance_screen.dart';

// Import Service & Database yang sudah kita buat
import '../services/location_service.dart';
import '../../../core/database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variabel State
  bool _isOnline = true;
  bool _isLoading = false; // Untuk loading button saat cek GPS

  // Inisialisasi Service
  final LocationService _locationService = LocationService();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();

    // Listener Koneksi Internet
    Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      bool isConnected = !results.contains(ConnectivityResult.none);

      if (mounted) {
        setState(() => _isOnline = isConnected);
      }

      // [LOGIKA SINKRONISASI]
      // Jika berubah jadi Online, cek apakah ada data offline yang perlu diupload?
      if (isConnected) {
        _syncDataToServer();
      }
    });
  }

  // Fungsi: Sinkronisasi Data Offline ke Server (Simulasi)
  Future<void> _syncDataToServer() async {
    // 1. Ambil data yang belum disinkron (is_synced = 0) dari SQLite
    final unsyncedData = await _dbHelper.getUnsyncedData();

    if (unsyncedData.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  "Mengunggah ${unsyncedData.length} data absensi offline..."),
              backgroundColor: Colors.blue),
        );
      }

      // 2. Loop upload (Simulasi proses kirim ke API)
      for (var data in unsyncedData) {
        // ... Di sini nanti proses POST ke API Server ...
        await Future.delayed(
            const Duration(milliseconds: 500)); // Simulasi delay

        // 3. Jika sukses, tandai data tersebut sbg synced
        await _dbHelper.markAsSynced(data['id']);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Sinkronisasi Selesai! Data aman di server."),
              backgroundColor: Colors.green),
        );
      }
    }
  }

  // Fungsi: Cek Fake GPS Sebelum Masuk Halaman Absen
  Future<void> _checkAndNavigate() async {
    setState(() => _isLoading = true);

    try {
      // 1. Ambil Lokasi Saat Ini (Hybrid)
      LocationResult result = await _locationService.getHybridPosition();

      // 2. Cek Fake GPS Langsung di Sini
      if (result.position.isMocked) {
        // Jika Palsu -> Tampilkan Alert & JANGAN pindah halaman
        _showFakeGpsAlert();
      } else {
        // 3. Jika Asli -> Pindah ke Halaman Absen
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AttendanceScreen()),
          );
        }
      }
    } catch (e) {
      // Jika GPS mati atau error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Gagal cek lokasi: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Alert Pop-up Fake GPS
  void _showFakeGpsAlert() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("KEAMANAN TERDETEKSI",
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        content: const Text(
            "Sistem mendeteksi penggunaan FAKE GPS / Mock Location.\n\nMohon matikan aplikasi lokasi palsu Anda untuk melanjutkan absensi."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("TUTUP"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smile Multifab Home"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Indikator Koneksi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _isOnline ? Colors.green : Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(_isOnline ? "Mode: Online" : "Mode: Offline",
                    style: TextStyle(
                        color: _isOnline ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 50),

            // Tombol Absen Utama dengan Loading State
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: _checkAndNavigate, // Panggil fungsi cek dulu
                    icon: const Icon(Icons.fingerprint, size: 40),
                    label: const Text("ABSEN SEKARANG",
                        style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 20),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
