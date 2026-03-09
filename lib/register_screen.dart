// register_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'register_view.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // ----- State & Controllers -----
  final formKey = GlobalKey<FormState>();

  final firstNameCtrl = TextEditingController();
  final lastNameCtrl  = TextEditingController();
  final usernameCtrl  = TextEditingController();
  final emailCtrl     = TextEditingController();
  final phoneCtrl     = TextEditingController();
  final passwordCtrl  = TextEditingController();
  final confirmCtrl   = TextEditingController();

  bool loading = false;
  bool showPw = false;
  bool showConfirm = false;

  @override
  void dispose() {
    firstNameCtrl.dispose();
    lastNameCtrl.dispose();
    usernameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  // ----- Helpers -----
  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  String? _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'อีเมลนี้ถูกใช้สมัครแล้ว';
      case 'invalid-email':
        return 'รูปแบบอีเมลไม่ถูกต้อง';
      case 'weak-password':
        return 'รหัสผ่านอ่อนเกินไป (อย่างน้อย 6 ตัวอักษร)';
      case 'operation-not-allowed':
        return 'ยังไม่ได้เปิดวิธีสมัครแบบอีเมล/รหัสผ่านใน Firebase';
      default:
        return e.message ?? 'เกิดข้อผิดพลาดที่ไม่ทราบสาเหตุ';
    }
  }

  Future<bool> _isUsernameTaken(String username) async {
    final q = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: username.trim())
        .limit(1)
        .get();
    return q.docs.isNotEmpty;
  }

  // ----- Validators (ตรรกะอยู่ฝั่งลอจิก) -----
  String? _vFirst(String? v) =>
      (v == null || v.trim().isEmpty) ? 'กรอกชื่อ' : null;

  String? _vUsername(String? v) {
    final t = v?.trim() ?? '';
    if (t.length < 3) return 'ชื่อผู้ใช้ขั้นต่ำ 3 ตัวอักษร';
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(t)) {
      return 'ใช้ได้เฉพาะ a-z 0-9 จุด ขีดกลาง ขีดล่าง';
    }
    return null;
  }

  String? _vEmail(String? v) =>
      (v == null || !v.contains('@')) ? 'อีเมลไม่ถูกต้อง' : null;

  String? _vPhone(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null; // ไม่บังคับ
    if (!RegExp(r'^0\d{9}$').hasMatch(t)) return 'กรอกเบอร์โทร 10 หลัก (ขึ้นต้น 0)';
    return null;
  }

  String? _vPassword(String? v) =>
      (v == null || v.length < 6) ? 'รหัสผ่านขั้นต่ำ 6 ตัวอักษร' : null;

  String? _vConfirm(String? v) =>
      (v != passwordCtrl.text) ? 'รหัสผ่านไม่ตรงกัน' : null;

  // ----- Action: สมัครสมาชิก -----
  Future<void> _register() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);
    try {
      // 1) กัน username ซ้ำ
      if (await _isUsernameTaken(usernameCtrl.text)) {
        _toast('ชื่อผู้ใช้นี้ถูกใช้แล้ว');
        setState(() => loading = false);
        return;
      }

      // 2) สมัคร Firebase Auth
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      // 3) อัปเดต displayName
      await cred.user!.updateDisplayName(
        '${firstNameCtrl.text.trim()} ${lastNameCtrl.text.trim()}'.trim(),
      );

      // 4) บันทึกโปรไฟล์
      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        'uid': cred.user!.uid,
        'firstName': firstNameCtrl.text.trim(),
        'lastName': lastNameCtrl.text.trim(),
        'username': usernameCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'photoUrl': cred.user!.photoURL,
        'role': 'user',
      }, SetOptions(merge: true));

      // 5) ส่งเมลยืนยัน (ถ้าทำได้)
      try {
        await cred.user!.sendEmailVerification();
        _toast('สมัครสำเร็จ! โปรดตรวจอีเมลเพื่อยืนยันบัญชี');
      } catch (_) {
        _toast('สมัครสำเร็จ! (ส่งอีเมลยืนยันไม่สำเร็จ)');
      }

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _toast(_mapAuthError(e)!);
    } catch (e) {
      _toast('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RegisterView(
      // controllers
      firstNameCtrl: firstNameCtrl,
      lastNameCtrl: lastNameCtrl,
      usernameCtrl: usernameCtrl,
      emailCtrl: emailCtrl,
      phoneCtrl: phoneCtrl,
      passwordCtrl: passwordCtrl,
      confirmCtrl: confirmCtrl,

      // state
      formKey: formKey,
      loading: loading,
      showPw: showPw,
      showConfirm: showConfirm,

      // validators
      vFirst: _vFirst,
      vUsername: _vUsername,
      vEmail: _vEmail,
      vPhone: _vPhone,
      vPassword: _vPassword,
      vConfirm: _vConfirm,

      // actions
      onTogglePw: () => setState(() => showPw = !showPw),
      onToggleConfirm: () => setState(() => showConfirm = !showConfirm),
      onSubmit: _register,
    );
  }
}
