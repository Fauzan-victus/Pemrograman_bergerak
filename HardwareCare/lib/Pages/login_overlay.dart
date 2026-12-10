import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginOverlayDialog extends StatefulWidget {
  final VoidCallback? onCreateAccountTap;

  const LoginOverlayDialog({
    super.key,
    this.onCreateAccountTap,
  });

  @override
  State<LoginOverlayDialog> createState() => _LoginOverlayDialogState();
}

class _LoginOverlayDialogState extends State<LoginOverlayDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _rememberMe = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _extractNameFromEmail(String email) {
    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) return 'Aphro';
    return prefix[0].toUpperCase() + prefix.substring(1);
  }

  void _toggleAuthMode() {
    setState(() {
      _isRegisterMode = !_isRegisterMode;
      _errorMessage = null;
      _successMessage = null;
      _obscurePassword = true;
      _obscureConfirmPassword = true;
    });
  }

  Future<void> _submitForm() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isRegisterMode) {
      final name = _nameController.text.trim();
      final confirmPassword = _confirmPasswordController.text;

      if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
        setState(() {
          _successMessage = null;
          _errorMessage = 'Semua kolom pendaftaran wajib diisi.';
        });
        return;
      }

      if (!email.contains('@') || !email.contains('.')) {
        setState(() {
          _successMessage = null;
          _errorMessage = 'Format email tidak valid.';
        });
        return;
      }

      final lowerEmail = email.toLowerCase();
      final prefs = await SharedPreferences.getInstance();
      final String accountsJson = prefs.getString('registered_accounts') ?? '{}';
      final Map<String, dynamic> registeredAccounts = jsonDecode(accountsJson);

      if (lowerEmail == 'aphro@gmail.com' || registeredAccounts.containsKey(lowerEmail)) {
        if (!mounted) return;
        setState(() {
          _successMessage = null;
          _errorMessage = 'Email ini sudah terdaftar. Silakan langsung login.';
        });
        return;
      }

      if (password.length < 6) {
        if (!mounted) return;
        setState(() {
          _successMessage = null;
          _errorMessage = 'Password minimal 6 karakter.';
        });
        return;
      }

      if (password != confirmPassword) {
        if (!mounted) return;
        setState(() {
          _successMessage = null;
          _errorMessage = 'Konfirmasi password tidak cocok.';
        });
        return;
      }

      // Simpan kredensial akun baru ke SharedPreferences
      registeredAccounts[lowerEmail] = {
        'name': name,
        'password': password,
      };
      await prefs.setString('registered_accounts', jsonEncode(registeredAccounts));

      // Siapkan profil awal yang bersih untuk akun baru
      final String handleSlug = name.toLowerCase().replaceAll(RegExp(r'\s+'), '_');
      await prefs.setString('saved_user_name_$lowerEmail', name);
      await prefs.setString('saved_user_handle_$lowerEmail', '@$handleSlug');
      await prefs.setString('saved_user_bio_$lowerEmail', 'Pengguna Baru HardwareCare');

      // Tetap di overlay, kembali ke tampilan Login, dan tampilkan pesan berhasil
      if (!mounted) return;
      setState(() {
        _isRegisterMode = false;
        _errorMessage = null;
        _successMessage = 'Registrasi berhasil! Silakan login dengan akun baru Anda.';
        _nameController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();
        _obscurePassword = true;
        _obscureConfirmPassword = true;
      });
      return;
    }

    // Mode Login
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _successMessage = null;
        _errorMessage = 'Email dan password wajib diisi.';
      });
      return;
    }

    Navigator.pop(context, {
      'email': email,
      'password': password,
      'name': _extractNameFromEmail(email),
      'rememberMe': _rememberMe,
    });
  }

  Widget _buildInputBox({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromRGBO(0, 0, 0, 0.25),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.18),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: GoogleFonts.instrumentSans(
          fontSize: 15,
          color: const Color(0xFF181818),
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.instrumentSans(
            fontSize: 14,
            color: const Color(0xFF9E9E9E),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.instrumentSans(
          fontSize: 15,
          height: 19 / 15,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF181818),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 398),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.15),
                blurRadius: 40,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(30, 40, 30, 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Judul Dinamis (Login / Register)
                Text(
                  _isRegisterMode ? 'Register' : 'Login',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.goldman(
                    fontSize: 34,
                    height: 40 / 34,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF030303),
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  _isRegisterMode
                      ? 'Create an account to manage your devices.'
                      : 'Welcome ! Please enter your details.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF636364),
                  ),
                ),
                const SizedBox(height: 28),

                // Input Nama (Khusus Mode Register)
                if (_isRegisterMode) ...[
                  _buildFieldLabel('Nama Lengkap'),
                  _buildInputBox(
                    controller: _nameController,
                    hintText: 'Masukkan nama Anda',
                  ),
                  const SizedBox(height: 16),
                ],

                // Input Email
                _buildFieldLabel('Email'),
                _buildInputBox(
                  controller: _emailController,
                  hintText: 'Masukkan email Anda',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),

                // Input Password
                _buildFieldLabel('Password'),
                _buildInputBox(
                  controller: _passwordController,
                  hintText: _isRegisterMode ? 'Minimal 6 karakter' : 'Masukkan password Anda',
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF595959),
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),

                // Input Konfirmasi Password (Khusus Mode Register)
                if (_isRegisterMode) ...[
                  const SizedBox(height: 16),
                  _buildFieldLabel('Konfirmasi Password'),
                  _buildInputBox(
                    controller: _confirmPasswordController,
                    hintText: 'Ulangi password Anda',
                    obscureText: _obscureConfirmPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: const Color(0xFF595959),
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                ],

                // Checkbox Ingat Saya (Khusus Mode Login)
                if (!_isRegisterMode) ...[
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _rememberMe = !_rememberMe;
                      });
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 17,
                          height: 16,
                          decoration: BoxDecoration(
                            color: _rememberMe ? Colors.black : Colors.white,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: Colors.black,
                              width: 0.5,
                            ),
                          ),
                          child: _rememberMe
                              ? const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'Ingat saya',
                          style: GoogleFonts.instrumentSans(
                            fontSize: 10,
                            height: 12 / 10,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Pesan Berhasil Registrasi
                if (_successMessage != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF66BB6A)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: Color(0xFF2E7D32),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _successMessage!,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Pesan Error Validasi
                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.red,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Tombol Utama (Login / Register)
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: const Color.fromRGBO(0, 0, 0, 0.25),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(
                          color: Color.fromRGBO(0, 0, 0, 0.25),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Text(
                      _isRegisterMode ? 'Register' : 'Login',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        height: 32 / 22,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.03 * 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Switch Link Bawah (Create an account <-> Login)
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      _isRegisterMode
                          ? 'Already have an account?'
                          : 'Don’t have an account?',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 14,
                        height: 18 / 14,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF595959),
                      ),
                    ),
                    GestureDetector(
                      onTap: _toggleAuthMode,
                      child: Text(
                        _isRegisterMode ? 'Login' : 'Create an account',
                        style: GoogleFonts.instrumentSans(
                          fontSize: 14,
                          height: 18 / 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF030303),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}