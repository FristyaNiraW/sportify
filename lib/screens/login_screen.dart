import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/glass_box.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String displayName;
      if (_isRegisterMode) {
        displayName = await AuthService.registerWithEmail(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        displayName = await AuthService.signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(userName: displayName),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = AuthService.getErrorMessage(e);
      });
    }
  }

  void _fillDemoAccount() {
    setState(() {
      _errorMessage = null;
      if (_isRegisterMode) {
        _nameController.text = 'Fristya';
      }
      _emailController.text = 'fristya@sportify.id';
      _passwordController.text = 'sport123';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFirebaseActive = AuthService.isFirebaseReady;

    return Scaffold(
      backgroundColor: GlassTheme.obsidianBg,
      body: GlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo & Judul Aplikasi (Clean Glass Style)
                  GlassBox(
                    borderRadius: 24,
                    blur: 18,
                    tintColor: GlassTheme.softMauve,
                    borderColor: Colors.white.withValues(alpha: 0.22),
                    padding: const EdgeInsets.all(18),
                    child: const Icon(
                      Icons.directions_run_rounded,
                      color: GlassTheme.pearlWhite,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Sportify',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: GlassTheme.pearlWhite,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Rekomendasi olahraga cerdas sesuai cuaca lokasimu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: GlassTheme.mutedText,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Badge Status Firebase Auth
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isFirebaseActive
                              ? Icons.verified_user_outlined
                              : Icons.cloud_sync_outlined,
                          size: 14,
                          color: GlassTheme.softMauve,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isFirebaseActive
                                ? 'Firebase Authentication Aktif'
                                : 'Firebase Auth (Mode Siaga / Tanpa google-services.json)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: GlassTheme.softMauve,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Kartu Form Login / Register (Smoky Frosted Glass)
                  GlassBox(
                    borderRadius: 24,
                    blur: 24,
                    tintColor: GlassTheme.softMauve,
                    borderColor: Colors.white.withValues(alpha: 0.18),
                    padding: const EdgeInsets.all(22),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tab Switcher: Masuk / Daftar Akun Firebase
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isRegisterMode = false;
                                        _errorMessage = null;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        gradient: !_isRegisterMode
                                            ? LinearGradient(
                                                colors: [
                                                  const Color(0xFF432338)
                                                      .withValues(alpha: 0.90),
                                                  const Color(0xFF7A3B63)
                                                      .withValues(alpha: 0.82),
                                                ],
                                              )
                                            : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Masuk',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: !_isRegisterMode
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: !_isRegisterMode
                                              ? GlassTheme.pearlWhite
                                              : GlassTheme.mutedText,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isRegisterMode = true;
                                        _errorMessage = null;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        gradient: _isRegisterMode
                                            ? LinearGradient(
                                                colors: [
                                                  const Color(0xFF432338)
                                                      .withValues(alpha: 0.90),
                                                  const Color(0xFF7A3B63)
                                                      .withValues(alpha: 0.82),
                                                ],
                                              )
                                            : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Daftar Akun',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: _isRegisterMode
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: _isRegisterMode
                                              ? GlassTheme.pearlWhite
                                              : GlassTheme.mutedText,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Judul & Tombol Isi Akun Demo
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Text(
                                _isRegisterMode ? 'Buat Akun Baru' : 'Masuk ke Akun',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: GlassTheme.pearlWhite,
                                ),
                              ),
                              InkWell(
                                onTap: _fillDemoAccount,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: const Text(
                                    'Isi Akun Demo',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: GlassTheme.softMauve,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isRegisterMode
                                ? 'Daftarkan email & kata sandi ke Firebase Authentication.'
                                : 'Silakan masuk menggunakan akun yang telah terdaftar.',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: GlassTheme.mutedText,
                            ),
                          ),

                          if (_errorMessage != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF48FB1).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFF48FB1).withValues(alpha: 0.4),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: Color(0xFFF48FB1),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: GlassTheme.pearlWhite,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),

                          // Input Nama Panggilan (Hanya saat Daftar Akun)
                          if (_isRegisterMode) ...[
                            const Text(
                              'Nama Lengkap / Panggilan',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: GlassTheme.softMauve,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameController,
                              style: const TextStyle(
                                color: GlassTheme.pearlWhite,
                                fontSize: 14,
                              ),
                              decoration: _buildInputDecoration(
                                hint: 'Masukkan nama panggilanmu...',
                                icon: Icons.badge_outlined,
                              ),
                              validator: (value) {
                                if (_isRegisterMode &&
                                    (value == null || value.trim().isEmpty)) {
                                  return 'Nama panggilan tidak boleh kosong';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Input Email atau Username
                          const Text(
                            'Email atau Username',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: GlassTheme.softMauve,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(
                              color: GlassTheme.pearlWhite,
                              fontSize: 14,
                            ),
                            keyboardType: TextInputType.emailAddress,
                            decoration: _buildInputDecoration(
                              hint: 'Masukkan email (misal: nama@email.com)...',
                              icon: Icons.person_outline_rounded,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email atau username tidak boleh kosong';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Input Kata Sandi
                          const Text(
                            'Kata Sandi',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: GlassTheme.softMauve,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(
                              color: GlassTheme.pearlWhite,
                              fontSize: 14,
                            ),
                            decoration: _buildInputDecoration(
                              hint: 'Minimal 6 karakter...',
                              icon: Icons.lock_outline_rounded,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: GlassTheme.mutedText,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Kata sandi tidak boleh kosong';
                              }
                              if (value.trim().length < 6) {
                                return 'Kata sandi minimal 6 karakter (standar Firebase)';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 24),

                          // Tombol Masuk / Daftar
                          GlassBox(
                            borderRadius: 24,
                            blur: 16,
                            borderColor: Colors.white.withValues(alpha: 0.25),
                            customGradient: LinearGradient(
                              colors: [
                                const Color(0xFF432338).withValues(alpha: 0.90),
                                const Color(0xFF7A3B63).withValues(alpha: 0.82),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            onTap: _isLoading ? null : _handleSubmit,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Center(
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: GlassTheme.pearlWhite,
                                      ),
                                    )
                                  : Text(
                                      _isRegisterMode ? 'Daftar & Masuk' : 'Masuk',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: GlassTheme.pearlWhite,
                                        letterSpacing: 0.3,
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
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: GlassTheme.mutedText.withValues(alpha: 0.6),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: GlassTheme.softMauve,
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: Colors.white.withValues(alpha: 0.16),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: Colors.white.withValues(alpha: 0.16),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: GlassTheme.softMauve.withValues(alpha: 0.65),
          width: 1.3,
        ),
      ),
      errorStyle: const TextStyle(color: Color(0xFFF48FB1)),
    );
  }
}
