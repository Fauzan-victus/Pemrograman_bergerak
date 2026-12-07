import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

class EditProfilePage extends StatefulWidget {
  final String currentName;
  final String currentHandle;
  final String currentBio;
  final File? currentAvatar;
  final File? currentBanner;

  const EditProfilePage({
    super.key,
    required this.currentName,
    required this.currentHandle,
    required this.currentBio,
    this.currentAvatar,
    this.currentBanner,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;

  File? _avatarFile;
  File? _bannerFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    final cleanUsername = widget.currentHandle.startsWith('@')
        ? widget.currentHandle.substring(1)
        : widget.currentHandle;
    _usernameController = TextEditingController(text: cleanUsername);
    _bioController = TextEditingController(text: widget.currentBio);
    _avatarFile = widget.currentAvatar;
    _bannerFile = widget.currentBanner;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool isBanner}) async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isBanner ? 'Pilih Latar Belakang' : 'Pilih Foto Profil',
                style: GoogleFonts.goldman(
                  fontSize: 16,
                  color: const Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF333333)),
                title: Text('Pilih dari Galeri', style: GoogleFonts.instrumentSans(fontSize: 15)),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF333333)),
                title: Text('Ambil Foto Kamera', style: GoogleFonts.instrumentSans(fontSize: 15)),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 90,
    );

    if (picked != null) {
      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: isBanner
            ? const CropAspectRatio(ratioX: 16, ratioY: 9)
            : const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: isBanner ? 'Paskan Latar Belakang' : 'Paskan Foto Profil',
            toolbarColor: const Color(0xFF333333),
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: const Color(0xFFB4C3C2),
            initAspectRatio: isBanner
                ? CropAspectRatioPreset.ratio16x9
                : CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: isBanner ? 'Paskan Latar Belakang' : 'Paskan Foto Profil',
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (cropped != null) {
        setState(() {
          if (isBanner) {
            _bannerFile = File(cropped.path);
          } else {
            _avatarFile = File(cropped.path);
          }
        });
      }
    }
  }

  void _saveChanges() {
    final String finalName = _nameController.text.trim().isEmpty
        ? widget.currentName
        : _nameController.text.trim();

    String rawUsername = _usernameController.text.trim().replaceAll('@', '');
    if (rawUsername.isEmpty) {
      rawUsername = 'aphro_only1';
    }
    final String finalHandle = '@$rawUsername';
    final String finalBio = _bioController.text.trim();

    Navigator.pop(context, {
      'name': finalName,
      'handle': finalHandle,
      'bio': finalBio,
      'avatarFile': _avatarFile,
      'bannerFile': _bannerFile,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner + Avatar Full Width
            SizedBox(
              height: 205,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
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
                    child: _bannerFile != null
                        ? Image.file(
                            _bannerFile!,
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

                  // Tombol Back & Ubah Latar Belakang
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 20, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            behavior: HitTestBehavior.opaque,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _pickImage(isBanner: true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Ubah latar belakang',
                                style: GoogleFonts.goldman(
                                  fontSize: 11,
                                  height: 13 / 11,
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

                  Positioned(
                    top: 118,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(25),
                          topRight: Radius.circular(25),
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: 101,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap: () => _pickImage(isBanner: false),
                        child: SizedBox(
                          width: 100,
                          height: 100,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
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
                                  child: _avatarFile != null
                                      ? Image.file(
                                          _avatarFile!,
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
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 29,
                                  height: 29,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFB4C3C2),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: GestureDetector(
                onTap: () => _pickImage(isBanner: false),
                child: Text(
                  'Edit foto',
                  style: GoogleFonts.goldman(
                    fontSize: 16,
                    height: 19 / 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Form Input Data diri & Info dasar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Data diri',
                    style: GoogleFonts.goldman(
                      fontSize: 16,
                      height: 19 / 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color.fromRGBO(0, 0, 0, 0.08),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.15),
                          blurRadius: 4,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: 115,
                              child: Text(
                                'Nama',
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _nameController,
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 20, thickness: 1, color: Color(0xFFF0F0F0)),

                        Row(
                          children: [
                            SizedBox(
                              width: 115,
                              child: Text(
                                'Nama pengguna',
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _usernameController,
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    'Info dasar',
                    style: GoogleFonts.goldman(
                      fontSize: 16,
                      height: 19 / 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color.fromRGBO(0, 0, 0, 0.08),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.15),
                          blurRadius: 4,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 115,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'Bio',
                              style: GoogleFonts.instrumentSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _bioController,
                            maxLines: 2,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 14,
                              color: Colors.black,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Tombol Simpan Perubahan
                  Center(
                    child: SizedBox(
                      width: 234,
                      height: 42,
                      child: ElevatedButton(
                        onPressed: _saveChanges,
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
                          'Simpan perubahan',
                          style: GoogleFonts.goldman(
                            fontSize: 16,
                            height: 19 / 16,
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
          ],
        ),
      ),
    );
  }
}