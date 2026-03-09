import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login_screen.dart';
import 'home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // เผื่อมี error จากสตรีม (เช่น network)
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('เกิดข้อผิดพลาดในการตรวจสอบสถานะผู้ใช้')),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ยังไม่ล็อกอิน -> ไปหน้า Login
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        // ล็อกอินแล้ว -> ไปหน้า Home เสมอ
        return const HomeScreen();
      },
    );
  }
}
