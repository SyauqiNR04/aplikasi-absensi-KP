import 'package:flutter/material.dart';
import '../constants/app_styles.dart';
import '../screens/dashboard_screen.dart';
import '../screens/camera_screen.dart';
import '../screens/riwayat_absensi.dart';
import '../screens/settings_screen.dart';
import '../services/user_profile_service.dart';

class CustomBottomNav extends StatefulWidget {
  final int activeIndex;

  const CustomBottomNav({super.key, required this.activeIndex});

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  // Mencegah tap ganda memicu dua navigasi selagi profil masih diambil
  // untuk tab Reports (lihat _openReports).
  bool _isLoadingReports = false;

  // Logika Navigasi
  Future<void> _onTap(BuildContext context, int index) async {
    if (index == widget.activeIndex || _isLoadingReports) return;

    if (index == 2) {
      await _openReports(context);
      return;
    }

    final Widget page = switch (index) {
      0 => const DashboardScreen(),
      1 => const CameraScreen(),
      _ => const SettingsScreen(), // index 3
    };

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  /// Tab "Reports" sebelumnya selalu membuka riwayat milik NIP yang
  /// di-hardcode ('TA-2026-001'), bukan milik karyawan yang sedang login —
  /// siapa pun yang login akan diarahkan ke NIP itu. Ambil dulu profil
  /// karyawan aktif via [UserProfileService] (sumber tunggal data profil
  /// yang sama dipakai Dashboard & Settings) baru buka halaman riwayat.
  Future<void> _openReports(BuildContext context) async {
    setState(() => _isLoadingReports = true);

    final hasil = await UserProfileService.fetch();

    if (!mounted) return;
    setState(() => _isLoadingReports = false);
    if (!context.mounted) return;

    if (hasil.status != ProfileStatus.ok || hasil.profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat profil. Coba lagi.')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RiwayatAbsensiPage(nip: hasil.profile!.nip),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.white, // Menggunakan warna putih bersih
        border: Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Color(0x142D5A43),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            Icons.home_outlined,
            "Home",
            0,
            () => _onTap(context, 0),
          ),
          _buildNavItem(
            Icons.fact_check_outlined,
            "Verify",
            1,
            () => _onTap(context, 1),
          ),
          _buildNavItem(
            Icons.bar_chart,
            "Reports",
            2,
            () => _onTap(context, 2),
            isLoading: _isLoadingReports,
          ),
          _buildNavItem(
            Icons.settings_outlined,
            "Settings",
            3,
            () => _onTap(context, 3),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    VoidCallback onTap, {
    bool isLoading = false,
  }) {
    final bool isActive = widget.activeIndex == index;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              // Menggunakan warna dari AppColors agar clean
              color: isActive
                  ? AppColors.goldLight.withValues(alpha: 0.3)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isActive
                          ? AppColors.darkGreen
                          : AppColors.textGrey,
                    ),
                  )
                : Icon(
                    icon,
                    color: isActive ? AppColors.darkGreen : AppColors.textGrey,
                    size: 24,
                  ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? AppColors.darkGreen : AppColors.textGrey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
