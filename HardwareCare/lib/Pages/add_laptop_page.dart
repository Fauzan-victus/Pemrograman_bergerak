import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/device_model.dart';

class AddLaptopPage extends StatefulWidget {
  const AddLaptopPage({super.key});

  @override
  State<AddLaptopPage> createState() => _AddLaptopPageState();
}

class _AddLaptopPageState extends State<AddLaptopPage> {
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();

  String? _selectedBrand;
  int? _recommendedMonths;
  DateTime? _selectedDate;

  final Map<String, int> _brandRecommendations = {
    'Acer': 4,
    'Asus': 3,
    'Lenovo': 5,
    'HP': 3,
    'Dell': 5,
    'MSI': 4,
    'Lainnya': 6,
  };

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    super.dispose();
  }

  void _onBrandChanged(String brand) {
    setState(() {
      _selectedBrand = brand;
      _recommendedMonths = _brandRecommendations[brand] ?? 6;
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month + _recommendedMonths!, now.day);
    });
  }

  int get _daysLeft {
    if (_selectedDate == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day);
    final diff = target.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  Future<void> _pickDate() async {
    final DateTime initial = _selectedDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF333333),
              onPrimary: Colors.white,
              onSurface: Color(0xFF333333),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitData() {
    final name = _nameController.text.trim();
    final type = _typeController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nama Laptop / Perangkat wajib diisi',
            style: GoogleFonts.instrumentSans(),
          ),
          backgroundColor: const Color(0xFF333333),
        ),
      );
      return;
    }

    if (_selectedBrand == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Silakan pilih merek laptop terlebih dahulu',
            style: GoogleFonts.instrumentSans(),
          ),
          backgroundColor: const Color(0xFF333333),
        ),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Silakan pilih jadwal servis kedepan',
            style: GoogleFonts.instrumentSans(),
          ),
          backgroundColor: const Color(0xFF333333),
        ),
      );
      return;
    }

    final String fullBrandModel = type.isEmpty ? _selectedBrand! : '$_selectedBrand $type';
    final now = DateTime.now();

    final newDevice = DeviceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      brandModel: fullBrandModel,
      lastMaintenanceDate: now,
      nextMaintenanceDate: _selectedDate!,
      intervalMonths: _recommendedMonths ?? 6,
    );

    Navigator.pop(context, newDevice);
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate = _selectedDate == null
        ? 'Pilih Tanggal Servis'
        : '${_selectedDate!.day.toString().padLeft(2, '0')}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.year}';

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
                        'Tambah Device',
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

          // Form Input Full Screen
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Nama Laptop / Perangkat
                  Text(
                    'Nama Laptop / Perangkat',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    style: GoogleFonts.instrumentSans(fontSize: 15),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.laptop_outlined, color: Color(0xFF333333)),
                      hintText: 'Contoh: Laptop Utama / Laptop...',
                      hintStyle: GoogleFonts.instrumentSans(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF4A5568), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF333333), width: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 2. Pilih Merek Laptop + Label Rekomendasi Interval
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pilih Merek Laptop',
                        style: GoogleFonts.instrumentSans(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      if (_recommendedMonths != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F4FD),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Rekomendasi: $_recommendedMonths Bulan',
                            style: GoogleFonts.instrumentSans(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF00A3FF),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedBrand,
                    hint: Text(
                      'Pilih Merek Laptop',
                      style: GoogleFonts.instrumentSans(
                        color: Colors.grey.shade500,
                        fontSize: 15,
                      ),
                    ),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.laptop_chromebook, color: Color(0xFF333333)),
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF4A5568), width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF333333), width: 1.5),
                      ),
                    ),
                    items: _brandRecommendations.keys.map((b) {
                      return DropdownMenuItem(
                        value: b,
                        child: Text(b, style: GoogleFonts.instrumentSans(fontSize: 15)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        _onBrandChanged(val);
                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  // 3. Seri / Tipe Laptop
                  Text(
                    'Seri / Tipe Laptop',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _typeController,
                    style: GoogleFonts.instrumentSans(fontSize: 15),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.memory_outlined, color: Color(0xFF333333)),
                      hintText: 'Contoh: Victus 15 / Vivobook 14',
                      hintStyle: GoogleFonts.instrumentSans(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF4A5568), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF333333), width: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 4. Jadwal Servis Kedepan
                  Text(
                    'Jadwal Servis Kedepan',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF4A5568), width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formattedDate,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 15,
                              fontWeight: _selectedDate == null ? FontWeight.normal : FontWeight.bold,
                              color: _selectedDate == null ? Colors.grey.shade500 : Colors.black,
                            ),
                          ),
                          const Icon(
                            Icons.calendar_today_rounded,
                            color: Color(0xFF00A3FF),
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 5. Card Informasi Sisa Waktu (Biru Muda)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F4FD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          color: Color(0xFF00A3FF),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _selectedDate == null
                                ? 'Sisa waktu: - Hari (Pilih merek laptop terlebih dahulu)'
                                : 'Sisa waktu: $_daysLeft Hari Lagi dari hari ini',
                            style: GoogleFonts.instrumentSans(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF00A3FF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Tombol Simpan Laptop (Gelap)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D141C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Simpan Laptop',
                        style: GoogleFonts.goldman(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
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