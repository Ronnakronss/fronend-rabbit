import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';           // (ยังใช้ในโปรเจกต์อื่น ๆ ได้ แต่ signOut จะไม่นำทางเองแล้ว)
import 'profile_screen.dart';
import 'rabbit_tab_firestore.dart';   // ✅ หน้ากระต่ายจริง
import 'admin_screen.dart';           // ✅ ปุ่มไปหน้าแอดมิน

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const HomeScreen({super.key, this.profile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _cartCount = 1;
  int _tabIndex = 0;

  Stream<DocumentSnapshot<Map<String, dynamic>>>? _profileStream;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _profileStream = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots();
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    // ❗️ไม่ต้องนำทางเอง ปล่อยให้ AuthGate (ใน main.dart) จับสถานะแล้วพาไป Login อัตโนมัติ
    // ถ้าอยากนำทางเองจริง ๆ ใช้:
    // Navigator.of(context).pushAndRemoveUntil(
    //   MaterialPageRoute(builder: (_) => const AuthGate()),
    //   (route) => false,
    // );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: IndexedStack(
          index: _tabIndex,
          children: [
            _buildHomeTab(context),
            const RabbitTabFirestore(),
            const _StubPage(title: 'Food'),
            const ProfileScreen(),
          ],
        ),
      ),
    );
  }

  // ---------------- HOME TAB ----------------
  Widget _buildHomeTab(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildTopBar()),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(child: _buildBanner(context)),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(child: _buildCategoryRow()),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          sliver: SliverToBoxAdapter(
            child: Text(
              'สินค้ายอดนิยม',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildPopularProducts()),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          sliver: SliverToBoxAdapter(
            child: Text(
              'เคล็ดไม่ลับ',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildTips()),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          sliver: SliverToBoxAdapter(
            child: Text(
              'แนะนำกระต่าย',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildRabbitRecommendations()),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  // Top bar: logo, search, (admin if isAdmin), cart
  Widget _buildTopBar() {
    // ถ้ายังไม่มี stream (เช่น user == null) ให้แสดง topbar แบบปกติ
    if (_profileStream == null) return _topBarRow(isAdmin: false);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profileStream,
      builder: (context, snap) {
        if (snap.hasError) return _topBarRow(isAdmin: false);
        if (snap.connectionState == ConnectionState.waiting) {
          // ระหว่างโหลดโปรไฟล์ ให้ซ่อนปุ่มแอดมินไว้ก่อน
          return _topBarRow(isAdmin: false);
        }
        final data = snap.data?.data();
        final bool isAdmin = (data?['isAdmin'] == true);
        return _topBarRow(isAdmin: isAdmin);
      },
    );
  }

  // แยก Row ของ TopBar ออกมาให้เรียกซ้ำง่าย
  Widget _topBarRow({required bool isAdmin}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // โลโก้
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/logo.png',
              width: 40, height: 40, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 40, height: 40, color: Colors.black,
                child: const Icon(Icons.pets, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // ช่องค้นหา
          Expanded(
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Colors.black87),
                    SizedBox(width: 8),
                    Text('ค้นหา', style: TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // ⭐ ปุ่มแอดมิน (เฉพาะ isAdmin = true) — อยู่ก่อนตะกร้า
          if (isAdmin) ...[
            IconButton(
              tooltip: 'ไปหน้าแอดมิน',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminScreen()),
                );
              },
              icon: const Icon(Icons.admin_panel_settings, size: 26),
            ),
            const SizedBox(width: 4),
          ],

          // 🧺 ตะกร้า (ขวาสุดเหมือนเดิม)
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.shopping_cart_outlined, size: 26),
              ),
              if (_cartCount > 0)
                Positioned(
                  right: 4, top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.orange, shape: BoxShape.circle),
                    child: Text(
                      '$_cartCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Banner hero
  Widget _buildBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFFF9C693),
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: const AssetImage('assets/banner.png'),
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            onError: (_, __) {},
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'เลือกซื้อน้องกระต่าย\nที่ร้านเรา',
                  style: TextStyle(
                    fontSize: 18, height: 1.3, fontWeight: FontWeight.w800,
                    color: Colors.white, shadows: [Shadow(blurRadius: 2, color: Colors.black26)],
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white, foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    // 👉 พาไปแท็บ Rabbit ได้เหมือนกัน
                    setState(() => _tabIndex = 1);
                  },
                  child: const Text('ดูเพิ่มเติม'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Categories (กด "rabbit" เพื่อสลับไปแท็บที่ 2)
  Widget _buildCategoryRow() {
    final cats = [
      ('rabbit', 'assets/cat_rabbit.png'),
      ('food', 'assets/cat_food.png'),
      ('Feeding\nequipment', 'assets/cat_feeding.png'),
      ('health care\nequipment', 'assets/cat_health.png'),
    ];
    return SizedBox(
      height: 106,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (label, path) = cats[i];
          return GestureDetector(
            onTap: () {
              if (label.toLowerCase() == 'rabbit') {
                setState(() => _tabIndex = 1);
              }
            },
            child: _CategoryPill(label: label, imagePath: path),
          );
        },
      ),
    );
  }

  // Popular products
  Widget _buildPopularProducts() {
    final items = [
      ('กรงกระต่าย', 'assets/pop1.png'),
      ('ของเล่นกระต่าย', 'assets/pop2.png'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFAF6F0),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(child: _ProductCard(title: items[0].$1, image: items[0].$2)),
            const SizedBox(width: 12),
            Expanded(child: _ProductCard(title: items[1].$1, image: items[1].$2)),
          ],
        ),
      ),
    );
  }

  // Tips section
  Widget _buildTips() {
    final tips = [
      ('วิธีดูแลน้องกระต่ายให้นิ่มฟู', 'assets/tip1.png'),
      ('วิธีการอุ้มน้องกระต่ายให้ไม่ตื่น', null),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _TipItem(title: tips[0].$1, image: tips[0].$2),
            const SizedBox(height: 10),
            _TipItem(title: tips[1].$1, image: tips[1].$2),
          ],
        ),
      ),
    );
  }

  // Rabbit recommendations
  Widget _buildRabbitRecommendations() {
    final rabbits = ['assets/r1.png','assets/r2.png','assets/r3.png','assets/r4.png'];
    return SizedBox(
      height: 86,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: rabbits.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => CircleAvatar(
          radius: 32,
          backgroundColor: const Color(0xFFF0F0F0),
          backgroundImage: AssetImage(rabbits[i]),
          onBackgroundImageError: (_, __) {},
          child: Image.asset(
            rabbits[i],
            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
          ),
        ),
      ),
    );
  }

  // ---------------- Bottom Nav ----------------
  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(blurRadius: 8, color: Color(0x14000000))],
      ),
      child: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets),
              label: 'Rabbit'),
          NavigationDestination(
              icon: Icon(Icons.restaurant_outlined),
              selectedIcon: Icon(Icons.restaurant),
              label: 'Food'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
    );
  }
}

// ---------- Small widgets ----------
class _CategoryPill extends StatelessWidget {
  final String label;
  final String imagePath;
  const _CategoryPill({required this.label, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64, height: 64,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEAF6FF)),
          child: ClipOval(
            child: Image.asset(
              imagePath, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 80,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final String title;
  final String image;
  const _ProductCard({required this.title, required this.image});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final imgW = w < 360 ? 96.0 : 110.0;

    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minHeight: 120),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14, height: 1.25,
                        ),
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 32, minWidth: 92),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black, borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text('ดูเพิ่มเติม',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                            softWrap: false, overflow: TextOverflow.fade,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
              child: Image.asset(
                image, width: imgW, height: 120, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => SizedBox(
                  width: imgW, height: 120,
                  child: const Center(child: Icon(Icons.image_outlined)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final String title;
  final String? image;
  const _TipItem({required this.title, this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(12),
              image: image != null ? DecorationImage(image: AssetImage(image!), fit: BoxFit.cover) : null,
            ),
            child: image == null ? const Icon(Icons.lightbulb_outline) : null,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
          const Icon(Icons.chevron_right, color: Colors.black45),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _StubPage extends StatelessWidget {
  final String title;
  const _StubPage({required this.title});
  @override
  Widget build(BuildContext context) {
    return Center(child: Text(title, style: const TextStyle(fontSize: 18)));
  }
}
