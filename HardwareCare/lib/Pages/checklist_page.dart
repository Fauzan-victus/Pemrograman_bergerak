import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/device_model.dart';
import '../models/maintenance_model.dart';

class ChecklistPage extends StatefulWidget {
  final DeviceModel laptop;

  const ChecklistPage({super.key, required this.laptop});

  @override
  State<ChecklistPage> createState() => _ChecklistPageState();
}

class _ChecklistPageState extends State<ChecklistPage> {
  final Map<String, bool> _tasks = {
    'Pembersihan Debu Kipas & Heatsink': false,
    'Penggantian Thermal Paste CPU/GPU': false,
    'Pemeriksaan & Pembersihan Kipas (Fan)': false,
    'Pemeriksaan Port & Keyboard': false,
    'Pemeriksaan Suhu Operating (Stress Test)': false,
  };

  File? _proofImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickProofImage() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF333333)),
              title: Text('Ambil Foto Kamera', style: GoogleFonts.instrumentSans()),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF333333)),
              title: Text('Pilih dari Galeri', style: GoogleFonts.instrumentSans()),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _proofImage = File(picked.path);
      });
    }
  }

  void _finishMaintenance() {
    final now = DateTime.now();
    final nextDate = DateTime(
      now.year,
      now.month + widget.laptop.intervalMonths,
      now.day,
    );

    final updatedLaptop = DeviceModel(
      id: widget.laptop.id,
      name: widget.laptop.name,
      brandModel: widget.laptop.brandModel,
      lastMaintenanceDate: now,
      nextMaintenanceDate: nextDate,
      intervalMonths: widget.laptop.intervalMonths,
    );

    final completedList = _tasks.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final historyItem = MaintenanceHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      deviceName: widget.laptop.name,
      date: now.toIso8601String(),
      completedTasks: completedList,
      imagePath: _proofImage?.path ?? '',
    );

    Navigator.pop(context, {
      'updatedLaptop': updatedLaptop,
      'history': historyItem,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        onTap: () => Navigator.pop(context),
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
                        'Checklist Maintenance',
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

          // Konten Checklist Full Screen
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.laptop.name,
                    style: GoogleFonts.goldman(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.laptop.brandModel,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Daftar Perawatan:',
                    style: GoogleFonts.goldman(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // List Tugas Checkbox
                  ..._tasks.keys.map((taskName) {
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: const Color(0xFF333333),
                      title: Text(
                        taskName,
                        style: GoogleFonts.instrumentSans(fontSize: 14),
                      ),
                      value: _tasks[taskName],
                      onChanged: (val) {
                        setState(() {
                          _tasks[taskName] = val ?? false;
                        });
                      },
                    );
                  }),

                  const SizedBox(height: 20),
                  Text(
                    'Foto Bukti Maintenance (Opsional):',
                    style: GoogleFonts.goldman(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10),

                  GestureDetector(
                    onTap: _pickProofImage,
                    child: Container(
                      height: 130,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: _proofImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(_proofImage!, fit: BoxFit.cover),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_a_photo_outlined, size: 36, color: Colors.grey),
                                const SizedBox(height: 6),
                                Text(
                                  'Ketuk untuk mengambil foto',
                                  style: GoogleFonts.instrumentSans(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Tombol Selesaikan Maintenance
                  Center(
                    child: SizedBox(
                      width: 265,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _finishMaintenance,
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
                          'Selesaikan Maintenance',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.goldman(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}