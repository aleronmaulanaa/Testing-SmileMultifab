import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Class sederhana untuk menampung hasil lokasi beserta metode yang dipakai
class LocationResult {
  final Position position;
  final String method; // Contoh: "Online (Network)" atau "Offline (GPS Hardware)"

  LocationResult({required this.position, required this.method});
}

class LocationService {
  /// 1. Mendapatkan Posisi dengan Strategi Hybrid (Online/Offline)
  /// Mengecek koneksi internet terlebih dahulu untuk menentukan akurasi.
  Future<LocationResult> getHybridPosition() async {
    // A. Cek Service GPS (Hardware)
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('GPS mati. Mohon nyalakan GPS (Lokasi) di HP Anda.');
    }

    // B. Cek Izin Aplikasi
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Izin lokasi ditolak.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Izin lokasi ditolak permanen. Silakan buka pengaturan HP.');
    }

    // C. Cek Koneksi Internet (Untuk menentukan strategi)
    final List<ConnectivityResult> connectivityResult = 
        await (Connectivity().checkConnectivity());
    
    // Anggap online jika terhubung ke Mobile, Wifi, atau Ethernet
    bool isOnline = !connectivityResult.contains(ConnectivityResult.none);

    LocationAccuracy accuracy;
    String methodUsed;
    Duration timeoutDuration;

    if (isOnline) {
      // MODE ONLINE:
      // Kita gunakan High agar akurat, tapi biasanya dibantu Network Provider (lebih cepat).
      accuracy = LocationAccuracy.high;
      methodUsed = "Online (Network/GPS)";
      timeoutDuration = const Duration(seconds: 10);
    } else {
      // MODE OFFLINE:
      // WAJIB 'High' atau 'Best' untuk memaksa HP menyalakan chip GPS Hardware.
      // Mode 'Balanced' sering gagal jika tidak ada internet.
      accuracy = LocationAccuracy.high;
      methodUsed = "Offline (GPS Hardware)";
      // Beri waktu lebih lama karena GPS Hardware butuh waktu "Lock" satelit
      timeoutDuration = const Duration(seconds: 20);
    }

    // D. Eksekusi Pengambilan Lokasi
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: accuracy,
          timeLimit: timeoutDuration, // Penting agar tidak loading selamanya
        ),
      );

      return LocationResult(position: position, method: methodUsed);
    } catch (e) {
      if (isOnline) {
        return Future.error("Gagal mendapat lokasi. Sinyal GPS lemah.");
      } else {
        return Future.error(
            "Gagal mendapat lokasi Offline. Pastikan Anda berada di LUAR RUANGAN (Outdoor) agar GPS Hardware bisa bekerja.");
      }
    }
  }

  /// 2. Deteksi Fake GPS (Mock Location)
  String? validateLocation(Position position) {
    if (position.isMocked) {
      return "Terdeteksi menggunakan LOKASI PALSU (Fake GPS). Absensi ditolak demi keamanan.";
    }
    return null;
  }

  /// 3. Cek Jarak (Geofencing)
  double getDistanceToOffice(
      double userLat, double userLng, double officeLat, double officeLng) {
    return Geolocator.distanceBetween(userLat, userLng, officeLat, officeLng);
  }
}