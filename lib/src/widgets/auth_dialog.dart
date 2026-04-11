import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ لازم عشان نكتب في الداتابيز

class AuthDialog extends StatefulWidget {
  const AuthDialog({super.key});

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _accountType = 'individual'; 
  bool _isLogin = true;
  bool _isLoading = false;

  late final AnimationController _animController;

  static const Color kDarkGray = Color(0xFF1F1F1F);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  // 🔥 الدالة السحرية: إنشاء ملف العميل في الداتابيز 🔥
  Future<void> _createUserRecord(User user, {String? name, String type = 'individual'}) async {
    final docRef = FirebaseFirestore.instance.collection('tenants').doc(user.uid);
    
    final doc = await docRef.get();
    if (!doc.exists) {
      // لو المستخدم جديد، ننشئ له ملف
      await docRef.set({
        'uid': user.uid,
        'email': user.email,
        'displayName': name ?? user.displayName ?? 'New Tenant',
        'role': 'tenant', // 👈 الرتبة الافتراضية
        'accountType': type,
        'createdAt': FieldValue.serverTimestamp(),
        'apiKey': null, // 👈 لسه هيعمله Generate
        'stats': {
          'totalCalls': 0,
          'activeUsers': 0,
          'successRate': 100,
        }
      });
    }
  }

  // --- Google Sign In ---
  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      final userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      
      if (userCredential.user != null) {
        // ✅ نكتب بياناته في الداتابيز لو هو جديد
        await _createUserRecord(userCredential.user!);
        if (mounted) Navigator.of(context).pop(); 
      }
    } catch (e) {
      _showError('Google Sign-In Failed: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- Email/Password Logic ---
  Future<void> _submit() async {
    setState(() => _isLoading = true);
    try {
      if (_isLogin) {
        // تسجيل الدخول
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        // (في تسجيل الدخول مش محتاجين ننشئ وثيقة لأنها المفروض موجودة)
      } else {
        // إنشاء حساب جديد
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (credential.user != null) {
          // تحديث الاسم في البروفايل
          if (_nameController.text.isNotEmpty) {
            await credential.user!.updateDisplayName(_nameController.text.trim());
          }
          // ✅ إنشاء ملف العميل في الداتابيز
          await _createUserRecord(
            credential.user!, 
            name: _nameController.text.trim(),
            type: _accountType
          );
        }
      }
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      elevation: 0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          width: 450,
          height: _isLogin ? 600 : 750, 
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Animation
              AnimatedBuilder(
                animation: _animController,
                builder: (_, __) => CustomPaint(
                  painter: _DialogBlobPainter(progress: _animController.value),
                ),
              ),
              Container(color: Colors.white.withOpacity(0.85)),

              Padding(
                padding: const EdgeInsets.all(40),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.lock_person_rounded, size: 48, color: kDarkGray.withOpacity(0.8)),
                      const SizedBox(height: 16),
                      Text(
                        _isLogin
                            ? (isAr ? 'مرحباً بعودتك' : 'Welcome Back')
                            : (isAr ? 'انضم إلينا' : 'Get Started'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kDarkGray),
                      ),
                      const SizedBox(height: 32),

                      // Google Button Only (شيلنا GitHub عشان نركز)
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : _signInWithGoogle,
                        icon: const Icon(Icons.g_mobiledata, size: 32), 
                        label: const Text("Continue with Google"),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          foregroundColor: kDarkGray,
                          side: BorderSide(color: kDarkGray.withOpacity(0.2)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 24),
                      Row(children: [
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text("OR", style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                      ]),
                      const SizedBox(height: 24),

                      if (!_isLogin) ...[
                        _buildTextField(_nameController, isAr ? 'الاسم بالكامل' : 'Full Name', Icons.person_outline),
                        const SizedBox(height: 16),
                        // Account Type Dropdown
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _accountType,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: kDarkGray),
                              items: [
                                DropdownMenuItem(value: 'individual', child: Text(isAr ? 'مطور مستقل' : 'Individual Developer')),
                                DropdownMenuItem(value: 'company', child: Text(isAr ? 'شركة / مؤسسة' : 'Company / Organization')),
                              ],
                              onChanged: (val) => setState(() => _accountType = val!),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      _buildTextField(_emailController, isAr ? 'البريد الإلكتروني' : 'Email Address', Icons.email_outlined),
                      const SizedBox(height: 16),
                      _buildTextField(_passwordController, isAr ? 'كلمة المرور' : 'Password', Icons.lock_outline, isObscure: true),
                      
                      const SizedBox(height: 32),

                      ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kDarkGray,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 5,
                        ),
                        child: _isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text(
                                _isLogin ? (isAr ? 'دخول' : 'Log In') : (isAr ? 'إنشاء حساب' : 'Sign Up'),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),

                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => setState(() => _isLogin = !_isLogin),
                        child: Text(
                          _isLogin
                              ? (isAr ? 'أنشئ حساباً جديداً' : 'New here? Create account')
                              : (isAr ? 'لديك حساب بالفعل؟ دخول' : 'Already have an account? Log in'),
                          style: TextStyle(color: kDarkGray.withOpacity(0.8), fontWeight: FontWeight.w600),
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
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isObscure = false}) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey.shade600),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kDarkGray, width: 1.5)),
      ),
    );
  }
}

class _DialogBlobPainter extends CustomPainter {
  final double progress;
  _DialogBlobPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    double t(double base, double amp, double speed) => base + math.sin(progress * 2 * math.pi * speed) * amp;
    paint.color = const Color(0xFF1F1F1F).withOpacity(0.08);
    canvas.drawCircle(Offset(t(size.width * 0.8, 20, 0.5), t(size.height * 0.2, 20, 0.8)), 100, paint);
    paint.color = Colors.blueAccent.withOpacity(0.05);
    canvas.drawCircle(Offset(t(size.width * 0.2, 30, 0.6), t(size.height * 0.8, 30, 0.4)), 140, paint);
  }
  @override
  bool shouldRepaint(covariant _DialogBlobPainter old) => old.progress != progress;
}