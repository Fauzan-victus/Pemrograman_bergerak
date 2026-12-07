import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationSettingsPage extends StatefulWidget {
  final bool initialReminderH7;
  final bool initialActivityNotif;
  final bool initialSound;
  final bool initialVibration;

  const NotificationSettingsPage({
    super.key,
    this.initialReminderH7 = true,
    this.initialActivityNotif = true,
    this.initialSound = true,
    this.initialVibration = true,
  });

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  late bool _reminderH7;
  late bool _activityNotif;
  late bool _sound;
  late bool _vibration;

  @override
  void initState() {
    super.initState();
    _reminderH7 = widget.initialReminderH7;
    _activityNotif = widget.initialActivityNotif;
    _sound = widget.initialSound;
    _vibration = widget.initialVibration;
  }

  void _onBack() {
    Navigator.pop(context, {
      'reminderH7': _reminderH7,
      'activityNotif': _activityNotif,
      'sound': _sound,
      'vibration': _vibration,
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBack();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // Header Atas Full Width
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.25),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: 68,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _onBack,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Color(0xFF333333),
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          'Pengaturan Notifikasi',
                          style: GoogleFonts.goldman(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF333333),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Daftar Opsi Pengaturan Full Screen
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                children: [
                  Text(
                    'Pengingat & Jadwal',
                    style: GoogleFonts.goldman(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    title: 'Pengingat H-7 Maintenance',
                    subtitle:
                        'Kirim notifikasi otomatis 7 hari sebelum jadwal servis tiba',
                    value: _reminderH7,
                    onChanged: (val) {
                      setState(() {
                        _reminderH7 = val;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    title: 'Notifikasi Aktivitas',
                    subtitle:
                        'Pemberitahuan saat penambahan atau penghapusan device',
                    value: _activityNotif,
                    onChanged: (val) {
                      setState(() {
                        _activityNotif = val;
                      });
                    },
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Suara & Efek',
                    style: GoogleFonts.goldman(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    title: 'Suara Notifikasi',
                    subtitle: 'Bunyikan nada saat notifikasi masuk',
                    value: _sound,
                    onChanged: (val) {
                      setState(() {
                        _sound = val;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSettingTile(
                    title: 'Getaran HP',
                    subtitle: 'Aktifkan getaran saat pengingat berbunyi',
                    value: _vibration,
                    onChanged: (val) {
                      setState(() {
                        _vibration = val;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color.fromRGBO(0, 0, 0, 0.08),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.08),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            activeColor: const Color(0xFF333333),
            activeTrackColor: const Color(0xFFB4C3C2),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}