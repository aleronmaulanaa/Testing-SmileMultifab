

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _header(),
              const SizedBox(height: 16),
              _menuQuick(),
              const SizedBox(height: 16),
              _banner(),
              const SizedBox(height: 16),
              _menuGrid(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  // ================= HEADER =================
  Widget _header() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFF6B6B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hi, M. Richie Sugestiana.\n83493",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoItem("ABSENSI", "27"),
              Container(
                height: 40,
                width: 1,
                color: Colors.white54,
              ),
              _infoItem("SALDO CUTI", "12 Hari"),
            ],
          )
        ],
      ),
    );
  }

  Widget _infoItem(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ================= QUICK MENU =================
  Widget _menuQuick() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _quickItem(Icons.fact_check, "Kehadiran"),
          _quickItem(Icons.edit_calendar, "Izin/Cuti"),
          _quickItem(Icons.calendar_month, "Kalender"),
          _quickItem(Icons.apartment, "ERP Multifab"),
        ],
      ),
    );
  }

  Widget _quickItem(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.red),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12),
        ),
      ],
    );
  }

  // ================= BANNER =================
  Widget _banner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: AssetImage("assets/images/banner.jpg"),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  // ================= MENU GRID =================
  Widget _menuGrid() {
    final menus = [
      {"icon": Icons.fact_check, "title": "Kehadiran"},
      {"icon": Icons.edit_calendar, "title": "Izin/Cuti"},
      {"icon": Icons.calendar_month, "title": "Kalender"},
      {"icon": Icons.apartment, "title": "ERP Multifab"},
      {"icon": Icons.menu_book, "title": "PKB"},
      {"icon": Icons.account_tree, "title": "Struktur Organisasi"},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: menus.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
        ),
        itemBuilder: (context, index) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  menus[index]["icon"] as IconData,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                menus[index]["title"] as String,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 11),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= BOTTOM NAV =================
  Widget _bottomNav() {
    return BottomNavigationBar(
      backgroundColor: const Color(0xFFB71C1C),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: "HOME",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.qr_code),
          label: "",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: "PROFILE",
        ),
      ],
    );
  }
}
