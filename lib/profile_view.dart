// profile_view.dart
import 'package:flutter/material.dart';
import 'profile_screen.dart' show ProfileData;

class ProfileView extends StatelessWidget {
  final ProfileData data;
  final VoidCallback onSignOut;
  final VoidCallback? onAvatarTap;

  /// ปุ่มแก้ไขโปรไฟล์
  final VoidCallback onEditTap;

  /// ใช้เฉพาะโหมด "ยังไม่ล็อกอิน"
  final VoidCallback? onBack;

  const ProfileView({
    Key? key,
    required this.data,
    required this.onSignOut,
    required this.onEditTap,
    this.onAvatarTap,
    this.onBack,
  }) : super(key: key);

  /// โหมดโหลด
  const ProfileView.loading({
    Key? key,
  })  : data = const ProfileData(
          name: '-',
          phone: '-',
          email: '-',
          address: '-',
          avatarUrl: '',
        ),
        onSignOut = _noop,
        onAvatarTap = null,
        onEditTap = _noop,
        onBack = null,
        super(key: key);

  /// โหมด error
  ProfileView.error({
    Key? key,
    required String message,
  })  : data = ProfileData(
          name: 'Error',
          phone: message,
          email: '-',
          address: '-',
          avatarUrl: '',
        ),
        onSignOut = _noop,
        onAvatarTap = null,
        onEditTap = _noop,
        onBack = null,
        super(key: key);

  /// โหมด "ยังไม่ล็อกอิน"
  const ProfileView.notSignedIn({
    Key? key,
    required VoidCallback onBack,
  })  : data = const ProfileData(
          name: '-',
          phone: '-',
          email: '-',
          address: '-',
          avatarUrl: '',
        ),
        onSignOut = _noop,
        onAvatarTap = null,
        onEditTap = _noop,
        onBack = onBack,
        super(key: key);

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    // โหมด "ยังไม่ล็อกอิน"
    if (onBack != null) {
      return Scaffold(
        appBar: _appBar(),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('ยังไม่เข้าสู่ระบบ', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onBack,
                child: const Text('ย้อนกลับ'),
              ),
            ],
          ),
        ),
      );
    }

    // โหมดปกติ
    return Scaffold(
      appBar: _appBar(), // ❌ ไม่ใส่ปุ่มแก้ไขใน AppBar แล้ว
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _Avatar(avatarUrl: data.avatarUrl, onTap: onAvatarTap),
              const SizedBox(height: 24),

              _ProfileUnderlineField(label: "Name", value: data.name),
              _ProfileUnderlineField(
                label: "Phone",
                value: data.phone,
                valueStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
              _ProfileUnderlineField(
                label: "Email Address",
                value: data.email,
                valueStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
              const _ProfileUnderlineField(label: "Password", value: "********"),
              _ProfileUnderlineField(
                label: "Address",
                value: data.address,
                valueStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: 180,
                height: 46,
                child: ElevatedButton(
                  onPressed: onSignOut,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9E9E9E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Logout",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // ✅ เหลือปุ่มแก้ไขแค่ตรงนี้
      floatingActionButton: FloatingActionButton(
        onPressed: onEditTap,
        child: const Icon(Icons.edit),
      ),
    );
  }

  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      title: const Text(
        "Profile",
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
      ),
      iconTheme: const IconThemeData(color: Colors.black),
    );
  }
}

/// ---------- วิดเจ็ตประกอบ (UI) ----------
class _Avatar extends StatelessWidget {
  final String avatarUrl;
  final VoidCallback? onTap;
  const _Avatar({required this.avatarUrl, this.onTap});

  @override
  Widget build(BuildContext context) {
    const size = 120.0;
    final hasImage = avatarUrl.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: hasImage ? Colors.transparent : const Color(0xFFBDBDBD),
          image: hasImage
              ? DecorationImage(image: NetworkImage(avatarUrl), fit: BoxFit.cover)
              : null,
        ),
        child: hasImage
            ? null
            : const Center(
                child: Text(
                  '+',
                  style: TextStyle(
                    fontSize: 40,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }
}

class _ProfileUnderlineField extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;
  const _ProfileUnderlineField({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54, fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            value,
            style: valueStyle ??
                const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
          ),
          const Divider(thickness: 1.5, color: Colors.black87, height: 18),
        ],
      ),
    );
  }
}
