import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:geolocator/geolocator.dart';
import 'features/attendance/ui/attendance_screen.dart';
import 'features/attendance/services/location_service.dart'; // Pastikan import ini ada

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmileMultifabApp());
}

class SmileMultifabApp extends StatelessWidget {
  const SmileMultifabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smile Multifab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1565C0),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isOnline = true;
  bool _isLoading = false; // Untuk loading saat cek GPS
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      if (mounted) {
        setState(() => _isOnline = !results.contains(ConnectivityResult.none));
      }
    });
  }

  // Fungsi Cek Fake GPS Sebelum Masuk
  Future<void> _checkAndNavigate() async {
    setState(() => _isLoading = true);

    try {
      // 1. Ambil Lokasi Saat Ini
      LocationResult result = await _locationService.getHybridPosition();

      // 2. Cek Fake GPS Langsung di Sini
      if (result.position.isMocked) {
        _showFakeGpsAlert();
      } else {
        // 3. Jika Aman, Baru Pindah ke Halaman Absen
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AttendanceScreen()),
          );
        }
      }
    } catch (e) {
      // Handle jika GPS mati atau error lain
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showFakeGpsAlert() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("KEAMANAN TERDETEKSI",
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        content: const Text(
            "Anda terdeteksi menggunakan FAKE GPS. Mohon matikan aplikasi lokasi palsu untuk melanjutkan."),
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
                Text(
                  _isOnline ? "Mode: Online" : "Mode: Offline",
                  style: TextStyle(
                      color: _isOnline ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 50),

            // Tombol dengan Loading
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
