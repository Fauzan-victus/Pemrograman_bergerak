import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _extractNameFromEmail(String email) {
    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) return 'Aphro';
    return prefix[0].toUpperCase() + prefix.substring(1);
  }

  void _submitLogin() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Email dan password wajib diisi.';
      });
      return;
    }

    // Kirimkan email, password, name, dan rememberMe ke home_page
    Navigator.pop(context, {
      'email': email,
      'password': password,
      'name': _extractNameFromEmail(email),
      'rememberMe': _rememberMe,
    });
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
            padding: const EdgeInsets.fromLTRB(32, 48, 32, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Login
                Text(
                  'Login',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.goldman(
                    fontSize: 36,
                    height: 43 / 36,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF030303),
                  ),
                ),
                const SizedBox(height: 15),

                Text(
                  'Welcome ! Please enter your details.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 16,
                    height: 20 / 16,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF636364),
                  ),
                ),
                const SizedBox(height: 36),

                // Label Email
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    'Email',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 16,
                      height: 20 / 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF181818),
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // Input Email
                Container(
                  height: 59,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color.fromRGBO(0, 0, 0, 0.25),
                      width: 1,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.25),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 15,
                      color: const Color(0xFF181818),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Masukkan email Anda',
                      hintStyle: GoogleFonts.instrumentSans(
                        fontSize: 14,
                        color: const Color(0xFF9E9E9E),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Label Password
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    'Password',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 16,
                      height: 20 / 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF181818),
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // Input Password
                Container(
                  height: 59,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color.fromRGBO(0, 0, 0, 0.25),
                      width: 1,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.25),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 15,
                      color: const Color(0xFF181818),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Masukkan password Anda',
                      hintStyle: GoogleFonts.instrumentSans(
                        fontSize: 14,
                        color: const Color(0xFF9E9E9E),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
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
                  ),
                ),
                const SizedBox(height: 14),

                // Checkbox Ingat Saya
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

                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Tombol Login
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submitLogin,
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
                      'Login',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        height: 36 / 24,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.03 * 24,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Link Create Account
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      'Don’t have an account?',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 15,
                        height: 18 / 15,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF595959),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        widget.onCreateAccountTap?.call();
                      },
                      child: Text(
                        'Create an account',
                        style: GoogleFonts.instrumentSans(
                          fontSize: 15,
                          height: 18 / 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF595959),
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