import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/device_model.dart';
import '../widgets/app_settings_dialog.dart';

class ProfilePage extends StatelessWidget {
  final bool isLoggedIn;
  final String userName;
  final String userHandle;
  final String userBio;
  final File? avatarFile;
  final File? bannerFile;
  final List<DeviceModel> laptops;
  final VoidCallback onLoginTap;
  final VoidCallback onEditProfileTap;
  final VoidCallback onLogoutTap;

  const ProfilePage({
    super.key,
    required this.isLoggedIn,
    required this.userName,
    required this.userHandle,
    required this.userBio,
    this.avatarFile,
    this.bannerFile,
    required this.laptops,
    required this.onLoginTap,
    required this.onEditProfileTap,
    required this.onLogoutTap,
  });

  int _getDaysLeft(DateTime targetDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final diff = target.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan Profil sebelum login
    if (!isLoggedIn) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Login untuk membuka fitur profil',
                textAlign: TextAlign.center,
                style: GoogleFonts.instrumentSans(
                  fontSize: 16,
                  height: 20 / 16,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFB4C3C2),
                ),
              ),
              const SizedBox(height: 21),
              SizedBox(
                width: 206,
                height: 39,
                child: ElevatedButton(
                  onPressed: onLoginTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB4C3C2),
                    foregroundColor: Colors.black,
                    elevation: 2,
                    shadowColor: const Color.fromRGBO(0, 0, 0, 0.25),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Login',
                    style: GoogleFonts.goldman(
                      fontSize: 16,
                      height: 19 / 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Tampilan Profil sesudah login
    return Column(
      children: [
        // --- HEADER BANNER ---
        SizedBox(
          height: 218,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Banner atas
              Container(
                width: double.infinity,
                height: 142,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1E2229),
                      Color(0xFF333333),
                      Color(0xFF4A5559),
                    ],
                  ),
                ),
                child: bannerFile != null
                    ? Image.file(
                        bannerFile!,
                        width: double.infinity,
                        height: 142,
                        fit: BoxFit.cover,
                      )
                    : Stack(
                        children: [
                          Positioned(
                            right: -20,
                            bottom: -25,
                            child: Icon(
                              Icons.memory_rounded,
                              size: 150,
                              color: Colors.white.withValues(alpha: 0.06),
                            ),
                          ),
                        ],
                      ),
              ),

              // Hanya menyisakan Tombol Settings di pojok kanan atas banner
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, right: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (context) => AppSettingsBottomSheet(
                              onLogoutTap: onLogoutTap,
                            ),
                          );
                        },
                        child: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Foto Profil
              Positioned(
                left: 20,
                top: 118,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8ECEC),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.black,
                      width: 1,
                    ),
                  ),
                  child: ClipOval(
                    child: avatarFile != null
                        ? Image.file(
                            avatarFile!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          )
                        : const Icon(
                            Icons.person,
                            size: 52,
                            color: Color(0xFF333333),
                          ),
                  ),
                ),
              ),

              // Nama, Username, dan Bio
              Positioned(
                left: 137,
                right: 20,
                top: 145,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.goldman(
                        fontSize: 24,
                        height: 29 / 24,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      userHandle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 11,
                        height: 13 / 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFB4C3C2),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      userBio,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 11,
                        height: 13 / 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF706C61),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Tombol Edit Profile + Tombol Share
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: onEditProfileTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB4C3C2),
                      foregroundColor: Colors.black,
                      elevation: 2,
                      shadowColor: const Color.fromRGBO(0, 0, 0, 0.25),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_square,
                          size: 20,
                          color: Colors.black,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Edit Profile',
                          style: GoogleFonts.goldman(
                            fontSize: 16,
                            height: 19 / 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Tautan profil $userHandle disalin!',
                        style: GoogleFonts.instrumentSans(),
                      ),
                      backgroundColor: const Color(0xFF333333),
                    ),
                  );
                },
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB4C3C2),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.25),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Transform.flip(
                    flipX: true,
                    child: const Icon(
                      Icons.reply,
                      size: 22,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Judul Section: Daftar device saat ini
        Text(
          'Daftar device saat ini',
          textAlign: TextAlign.center,
          style: GoogleFonts.goldman(
            fontSize: 15,
            height: 18 / 15,
            fontWeight: FontWeight.w400,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 6),

        // Garis pembatas dua warna
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: double.infinity,
                height: 2,
                color: Colors.black,
              ),
              FractionallySizedBox(
                widthFactor: 0.59,
                child: Container(
                  height: 2,
                  color: const Color(0xFF706C61),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // LIST DEVICE SCROLLABLE
        Expanded(
          child: laptops.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Belum ada device yang dipantau',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 14,
                        color: const Color(0xFFB4C3C2),
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  itemCount: laptops.length,
                  itemBuilder: (context, index) {
                    return _buildProfileDeviceCard(laptops[index]);
                  },
                ),
        ),
      ],
    );
  }

  // Kartu Device di Halaman Profil
  Widget _buildProfileDeviceCard(DeviceModel laptop) {
    final int daysLeft = _getDaysLeft(laptop.nextMaintenanceDate);
    final bool isWarning = daysLeft <= 7;

    final Color badgeBg = isWarning ? const Color(0xFFFFEBEE) : const Color(0xFFE8F4FD);
    final Color badgeText = isWarning ? const Color(0xFFE53935) : const Color(0xFF00A3FF);

    final String formattedDate =
        '${laptop.nextMaintenanceDate.day.toString().padLeft(2, '0')}-${laptop.nextMaintenanceDate.month.toString().padLeft(2, '0')}-${laptop.nextMaintenanceDate.year}';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color.fromRGBO(0, 0, 0, 0.08),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.12),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F6),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.laptop_rounded,
              size: 28,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  laptop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  laptop.brandModel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    color: const Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 11,
                      color: Color(0xFF757575),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Jadwal: $formattedDate',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 11,
                        color: const Color(0xFF757575),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$daysLeft Hari Lagi',
              style: GoogleFonts.instrumentSans(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: badgeText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}