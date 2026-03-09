import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';
import 'profile_view.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  DocumentReference<Map<String, dynamic>>? _userDoc() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(user.uid);
  }

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ---------- เปิด Dialog สำหรับแก้ไข ----------
  Future<void> _editProfile(BuildContext context, Map<String, dynamic> data) async {
    final nameCtrl   = TextEditingController(text: data['firstName'] ?? '');
    final lastCtrl   = TextEditingController(text: data['lastName'] ?? '');
    final phoneCtrl  = TextEditingController(text: data['phone'] ?? '');
    final addressCtrl= TextEditingController(text: data['address'] ?? '');

    final userRef = _userDoc();
    if (userRef == null) return;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('แก้ไขโปรไฟล์'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'ชื่อ')),
              TextField(controller: lastCtrl, decoration: const InputDecoration(labelText: 'นามสกุล')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'เบอร์โทร')),
              TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'ที่อยู่')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ยกเลิก')),
          ElevatedButton(
            onPressed: () async {
              await userRef.update({
                'firstName': nameCtrl.text.trim(),
                'lastName': lastCtrl.text.trim(),
                'phone': phoneCtrl.text.trim(),
                'address': addressCtrl.text.trim(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return ProfileView.notSignedIn(
        onBack: () => Navigator.of(context).maybePop(),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _userDoc()!.snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const ProfileView.loading();
        }
        if (snap.hasError) {
          return ProfileView.error(message: 'โหลดข้อมูลไม่สำเร็จ: ${snap.error}');
        }

        final data = snap.data?.data() ?? {};
        final first = (data['firstName'] ?? '').toString();
        final last  = (data['lastName']  ?? '').toString();
        final name  = [first, last].where((e) => e.isNotEmpty).join(' ').trim();
        final phone = (data['phone']     ?? '').toString();
        final email = (data['email']     ?? user.email ?? '').toString();
        final address = (data['address'] ?? '').toString();
        final avatarUrl = (data['avatarUrl'] ?? '').toString();

        final profile = ProfileData(
          name: name.isEmpty ? '-' : name,
          phone: phone.isEmpty ? '-' : phone,
          email: email.isEmpty ? '-' : email,
          address: address.isEmpty ? '-' : address,
          avatarUrl: avatarUrl,
        );

        return ProfileView(
          data: profile,
          onSignOut: () => _signOut(context),
          onAvatarTap: () {
            // TODO: เปิด image picker -> upload -> update avatarUrl
          },
          onEditTap: () => _editProfile(context, data), // 👈 เพิ่มปุ่มแก้ไข
        );
      },
    );
  }
}

class ProfileData {
  final String name;
  final String phone;
  final String email;
  final String address;
  final String avatarUrl;

  const ProfileData({
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.avatarUrl,
  });
}
