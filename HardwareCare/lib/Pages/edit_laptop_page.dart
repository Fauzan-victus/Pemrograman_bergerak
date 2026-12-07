import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/device_model.dart';

class EditLaptopPage extends StatefulWidget {
  final DeviceModel laptop;

  const EditLaptopPage({super.key, required this.laptop});

  @override
  State<EditLaptopPage> createState() => _EditLaptopPageState();
}

class _EditLaptopPageState extends State<EditLaptopPage> {
  late TextEditingController _nameController;
  late int _intervalMonths;
  late DateTime _selectedDate;

  final List<int> _intervalOptions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.laptop.name);
    _intervalMonths = widget.laptop.intervalMonths;
    _selectedDate = widget.laptop.nextMaintenanceDate;

    if (!_intervalOptions.contains(_intervalMonths)) {
      _intervalOptions.add(_intervalMonths);
      _intervalOptions.sort();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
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

  void _saveChanges() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nama device tidak boleh kosong',
            style: GoogleFonts.instrumentSans(),
          ),
          backgroundColor: const Color(0xFF333333),
        ),
      );
      return;
    }

    final updated = DeviceModel(
      id: widget.laptop.id,
      name: name,
      brandModel: widget.laptop.brandModel,
      lastMaintenanceDate: widget.laptop.lastMaintenanceDate,
      nextMaintenanceDate: _selectedDate,
      intervalMonths: _intervalMonths,
    );

    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate =
        '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header Atas "Edit device" Full Width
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
                        'Edit device',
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

          // Konten Edit Device Full Screen
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Preview Card Atas
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.08),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.laptop_mac_rounded,
                          size: 56,
                          color: Color(0xFF333333),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.laptop.name,
                              style: GoogleFonts.instrumentSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.laptop.brandModel,
                              style: GoogleFonts.instrumentSans(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 2. Nama Device
                  Text(
                    'Nama Device',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    style: GoogleFonts.instrumentSans(fontSize: 15),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF333333), width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF333333), width: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. Interval servis (bulan)
                  Text(
                    'Interval servis (bulan)',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF333333), width: 1),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined, color: Color(0xFF333333), size: 22),
                        const SizedBox(width: 14),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _intervalMonths,
                              isExpanded: true,
                              style: GoogleFonts.instrumentSans(fontSize: 15, color: Colors.black),
                              items: _intervalOptions.map((months) {
                                return DropdownMenuItem<int>(
                                  value: months,
                                  child: Text('$months'),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _intervalMonths = val);
                              },
                            ),
                          ),
                        ),
                        Text(
                          'Bulan',
                          style: GoogleFonts.instrumentSans(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 4. Jadwal servis kedepan
                  Text(
                    'Jadwal servis kedepan',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF333333), width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formattedDate,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                          ),
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: Color(0xFF333333),
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // 5. Tombol Simpan perubahan
                  Center(
                    child: SizedBox(
                      width: 234,
                      height: 42,
                      child: ElevatedButton(
                        onPressed: _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB4C3C2),
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Simpan perubahan',
                          style: GoogleFonts.goldman(
                            fontSize: 16,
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