import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSettingsBottomSheet extends StatelessWidget {
  final VoidCallback onLogoutTap;
  final VoidCallback? onDeleteAccountTap;

  const AppSettingsBottomSheet({
    super.key,
    required this.onLogoutTap,
    this.onDeleteAccountTap,
  });

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Konfirmasi Logout',
          style: GoogleFonts.goldman(fontSize: 16, color: const Color(0xFF333333)),
        ),
        content: Text(
          'Apakah Anda yakin ingin keluar dari akun saat ini?',
          style: GoogleFonts.instrumentSans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: GoogleFonts.instrumentSans(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup Dialog Konfirmasi
              Navigator.pop(context); // Tutup Bottom Sheet Pengaturan
              onLogoutTap(); // Jalankan fungsi logout
            },
            child: Text(
              'Keluar',
              style: GoogleFonts.instrumentSans(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext sheetContext) {
    showDialog(
      context: sheetContext,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Akun',
          style: GoogleFonts.goldman(
            fontSize: 16,
            color: const Color(0xFF333333),
          ),
        ),
        content: Text(
          'Semua data device, riwayat maintenance, dan profil pada akun ini akan dihapus permanen. Lanjutkan?',
          style: GoogleFonts.instrumentSans(
            fontSize: 14,
            color: const Color(0xFF595959),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              'Batal',
              style: GoogleFonts.instrumentSans(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              Navigator.pop(sheetContext);
              onDeleteAccountTap?.call();
            },
            child: Text(
              'Hapus Permanen',
              style: GoogleFonts.instrumentSans(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar Atas
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Judul Modal
            Row(
              children: [
                const Icon(Icons.settings_outlined, color: Color(0xFF333333), size: 22),
                const SizedBox(width: 10),
                Text(
                  'Pengaturan Aplikasi',
                  style: GoogleFonts.goldman(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF333333),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // 1. Informasi Versi Aplikasi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xFF333333), size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Versi Aplikasi',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                Text(
                  'v1.0.0',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // 2. Tombol Logout (Warna Merah)
            InkWell(
              onTap: () => _showLogoutConfirmationDialog(context),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Keluar dari Akun',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => _confirmDeleteAccount(context),
              icon: const Icon(Icons.delete_forever_rounded, color: Colors.red, size: 20),
              label: Text(
                'Hapus Akun',
                style: GoogleFonts.goldman(
                  fontSize: 14,
                  color: Colors.red,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}