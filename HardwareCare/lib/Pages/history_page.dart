import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/maintenance_model.dart';

// Extension fleksibel untuk mencegah error nama getter properti model
extension MaintenanceHistoryExt on MaintenanceHistory {
  String get laptopName {
    final d = this as dynamic;
    try {
      if (d.laptopName != null) return d.laptopName.toString();
    } catch (_) {}
    try {
      if (d.deviceName != null) return d.deviceName.toString();
    } catch (_) {}
    try {
      if (d.name != null) return d.name.toString();
    } catch (_) {}
    return 'Device';
  }

  List<String> get actions {
    final d = this as dynamic;
    try {
      if (d.actions != null) return List<String>.from(d.actions);
    } catch (_) {}
    try {
      if (d.actionsDone != null) return List<String>.from(d.actionsDone);
    } catch (_) {}
    try {
      if (d.completedTasks != null) return List<String>.from(d.completedTasks);
    } catch (_) {}
    try {
      if (d.tasks != null) return List<String>.from(d.tasks);
    } catch (_) {}
    try {
      if (d.notes != null) return [d.notes.toString()];
    } catch (_) {}
    return [];
  }

  String? get proofImagePath {
    final d = this as dynamic;
    try {
      if (d.proofImagePath != null) return d.proofImagePath.toString();
    } catch (_) {}
    try {
      if (d.imagePath != null) return d.imagePath.toString();
    } catch (_) {}
    try {
      if (d.photoPath != null) return d.photoPath.toString();
    } catch (_) {}
    try {
      if (d.proofImage != null) return d.proofImage.toString();
    } catch (_) {}
    return null;
  }
}

class HistoryPage extends StatefulWidget {
  final List<MaintenanceHistory> historyList;
  final Function(MaintenanceHistory)? onDeleteHistory;

  const HistoryPage({
    super.key,
    required this.historyList,
    this.onDeleteHistory,
  });

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  // Format tanggal ISO menjadi dd-MM-yyyy HH:mm
  String _formatDate(String isoString) {
    try {
      final dt = DateTime.parse(isoString);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$day-$month-$year $hour:$minute';
    } catch (e) {
      return isoString;
    }
  }

  void _confirmDelete(BuildContext context, MaintenanceHistory item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Riwayat',
          style: GoogleFonts.goldman(fontSize: 16, color: const Color(0xFF333333)),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus riwayat maintenance "${item.laptopName}" ini?',
          style: GoogleFonts.instrumentSans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.instrumentSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (widget.onDeleteHistory != null) {
                widget.onDeleteHistory!(item);
              }
            },
            child: Text(
              'Hapus',
              style: GoogleFonts.instrumentSans(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 21, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat terbaru',
            style: GoogleFonts.goldman(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: widget.historyList.isEmpty
                ? Center(
                    child: Text(
                      'Belum ada riwayat maintenance',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 14,
                        color: const Color(0xFFB4C3C2),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: widget.historyList.length,
                    itemBuilder: (context, index) {
                      final item = widget.historyList[index];
                      return _HistoryExpandableCard(
                        item: item,
                        formattedDate: _formatDate(item.date),
                        onDelete: () => _confirmDelete(context, item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryExpandableCard extends StatefulWidget {
  final MaintenanceHistory item;
  final String formattedDate;
  final VoidCallback onDelete;

  const _HistoryExpandableCard({
    required this.item,
    required this.formattedDate,
    required this.onDelete,
  });

  @override
  State<_HistoryExpandableCard> createState() => _HistoryExpandableCardState();
}

class _HistoryExpandableCardState extends State<_HistoryExpandableCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: Column(
        children: [
          // Header Ringkas (Dropdown Trigger & Delete)
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.build_rounded,
                    color: Color(0xFF333333),
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item.laptopName,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.formattedDate,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 11,
                            color: const Color(0xFF757575),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    tooltip: 'Hapus Riwayat',
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF333333),
                    size: 26,
                  ),
                ],
              ),
            ),
          ),

          // Detail Isi Riwayat saat Kartu Terbuka
          if (_isExpanded) ...[
            const Divider(height: 1, color: Color.fromRGBO(0, 0, 0, 0.08)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Device :',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.laptop_rounded, size: 36, color: Color(0xFF333333)),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.laptopName,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Selesai pada ${widget.formattedDate}',
                            style: GoogleFonts.instrumentSans(
                              fontSize: 11,
                              color: const Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tindakan dikerjakan :',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...widget.item.actions.map(
                    (actionText) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_box_rounded,
                            color: Color(0xFF66BB6A),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              actionText,
                              style: GoogleFonts.instrumentSans(
                                fontSize: 13,
                                color: const Color(0xFF424242),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Foto bukti :',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: widget.item.proofImagePath != null &&
                            widget.item.proofImagePath!.isNotEmpty &&
                            File(widget.item.proofImagePath!).existsSync()
                        ? Image.file(
                            File(widget.item.proofImagePath!),
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: double.infinity,
                            height: 140,
                            color: const Color(0xFFF0F0F0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Colors.grey,
                                  size: 36,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tidak ada foto bukti',
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}