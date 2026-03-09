import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'home_screen.dart';      // ✅ นำทางไป Home หลังล็อกอิน
import 'register_screen.dart';
import 'login_styles.dart';
import 'firebase_options.dart'; // สำหรับ iOS clientId (ถ้าใช้)

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl  = TextEditingController();
  final _auth = FirebaseAuth.instance;

  bool _loading = false;
  bool _showPw = false;

  @override
  void initState() {
    super.initState();
    // ✅ บนเว็บให้คงสถานะล็อกอินไว้ใน local storage
    if (kIsWeb) {
      FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    }
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _mapAuthError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email': return 'อีเมลไม่ถูกต้อง';
        case 'user-disabled': return 'บัญชีนี้ถูกปิดการใช้งาน';
        case 'user-not-found': return 'ไม่พบบัญชีผู้ใช้นี้';
        case 'wrong-password': return 'รหัสผ่านไม่ถูกต้อง';
        case 'account-exists-with-different-credential': return 'อีเมลนี้เคยสมัครไว้ด้วยวิธีอื่น';
        case 'network-request-failed': return 'เครือข่ายมีปัญหา ลองใหม่อีกครั้ง';
        default: return e.message ?? 'เกิดข้อผิดพลาด';
      }
    }
    return 'เกิดข้อผิดพลาด: $e';
  }

  Future<Map<String, dynamic>?> _fetchUserProfile(String uid) async {
    final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return snap.data();
  }

  // ---------- สร้าง/อัปเดตเอกสาร users/{uid} หลังล็อกอินสำเร็จ ----------
  Future<void> _ensureUserDoc(User user) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final snap = await ref.get();

    if (!snap.exists) {
      await ref.set({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.set({
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  // -------- Email/Password --------
  Future<void> _signInEmail() async {
    final email = emailCtrl.text.trim();
    final pass  = passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      _showSnack('กรอกอีเมลและรหัสผ่าน');
      return;
    }

    setState(() => _loading = true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: pass);

      // ✅ สร้าง/อัปเดตเอกสาร users/{uid}
      await _ensureUserDoc(cred.user!);

      // (ไม่บังคับ) แจ้งเตือน
      if (cred.user!.emailVerified == false) {
        _showSnack('เข้าสู่ระบบสำเร็จ (ยังไม่ได้ยืนยันอีเมล)');
      } else {
        _showSnack('เข้าสู่ระบบสำเร็จ');
      }

      // ✅ นำทางไป Home ทันที (กันเคสเว็บสตรีมไม่รีบิลด์)
      if (!mounted) return;
      final profile = await _fetchUserProfile(cred.user!.uid);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeScreen(profile: profile)),
        (route) => false,
      );
    } catch (e) {
      _showSnack(_mapAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // -------- Forgot password --------
  Future<void> _forgotPassword() async {
    final email = emailCtrl.text.trim();
    if (email.isEmpty) {
      _showSnack('กรุณากรอกอีเมลก่อน');
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _showSnack('ส่งลิงก์รีเซ็ตรหัสผ่านไปยังอีเมลแล้ว');
    } catch (e) {
      _showSnack(_mapAuthError(e));
    }
  }

  // -------- Google Sign-In (Android/iOS/Web) --------
  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      UserCredential cred;

      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        cred = await _auth.signInWithPopup(provider);
      } else {
        GoogleSignIn googleSignIn;
        if (Platform.isIOS || Platform.isMacOS) {
          googleSignIn = GoogleSignIn(
            clientId: DefaultFirebaseOptions.currentPlatform.iosClientId,
          );
        } else {
          googleSignIn = GoogleSignIn();
        }

        final gUser = await googleSignIn.signIn();
        if (gUser == null) { setState(() => _loading = false); return; }

        final gAuth = await gUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: gAuth.accessToken,
          idToken: gAuth.idToken,
        );
        cred = await _auth.signInWithCredential(credential);
      }

      // ✅ สร้าง/อัปเดตเอกสาร users/{uid}
      await _ensureUserDoc(cred.user!);

      _showSnack('เข้าสู่ระบบด้วย Google สำเร็จ');

      // ✅ นำทางไป Home ทันที
      if (!mounted) return;
      final profile = await _fetchUserProfile(cred.user!.uid);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeScreen(profile: profile)),
        (route) => false,
      );
    } catch (e) {
      _showSnack(_mapAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // -------- Open Register & prefill email on return --------
  Future<void> _openRegister() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
    if (result is Map && result['justRegistered'] == true) {
      emailCtrl.text = (result['email'] as String?) ?? '';
      _showSnack('สมัครสำเร็จ! ลองเข้าสู่ระบบได้เลย');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 420;
    final logoSize = isNarrow ? 220.0 : 240.0;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: LoginStyles.formPX,
              vertical: LoginStyles.formPY,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: LoginStyles.maxFormWidth),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // โลโก้
                    Container(
                      width: logoSize,
                      height: logoSize,
                      decoration: LoginStyles.logoBoxDecoration(),
                    ),
                    const SizedBox(height: 24),

                    const Text('เข้าสู่ระบบ', style: LoginStyles.title),
                    const SizedBox(height: 16),

                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username, AutofillHints.email],
                      decoration: LoginStyles.emailInput,
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: passCtrl,
                      obscureText: !_showPw,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _loading ? null : _signInEmail(),
                      autofillHints: const [AutofillHints.password],
                      decoration: LoginStyles.passwordInput(
                        show: _showPw,
                        onToggle: () => setState(() => _showPw = !_showPw),
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _loading ? null : _forgotPassword,
                        style: LoginStyles.textBtn(),
                        child: const Text('ลืมรหัสผ่าน'),
                      ),
                    ),

                    const SizedBox(height: 4),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _loading ? null : _signInEmail,
                        style: LoginStyles.primaryFilledButton(),
                        child: _loading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('เข้าสู่ระบบ'),
                      ),
                    ),

                    const SizedBox(height: 16),
                    LoginStyles.orDivider(),
                    const SizedBox(height: 8),

                    // ----- SOCIAL LOGIN: Google -----
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: _loading ? null : _signInWithGoogle,
                          borderRadius: LoginStyles.iconButtonRadius,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: LoginStyles.socialIconBox(),
                            child: Image.asset(
                              'assets/google.png',
                              width: 28,
                              height: 28,
                              errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, size: 32),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('ยังไม่มีบัญชี? '),
                        GestureDetector(
                          onTap: _loading ? null : _openRegister,
                          child: const Text('ลงทะเบียน', style: LoginStyles.link),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
