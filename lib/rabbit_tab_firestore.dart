import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rabbit_detail_screen.dart';
import 'add_rabbit_screen.dart';

class RabbitTabFirestore extends StatefulWidget {
  const RabbitTabFirestore({super.key});
  @override
  State<RabbitTabFirestore> createState() => _RabbitTabFirestoreState();
}

class _RabbitTabFirestoreState extends State<RabbitTabFirestore> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _searchCtrl,
          decoration: const InputDecoration(
            hintText: "ค้นหากระต่าย…",
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("rabbits")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text("Error: ${snap.error}"));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;
          final q = _searchCtrl.text.trim().toLowerCase();

          // กรองแบบปลอดภัย
          final rabbits = docs.where((d) {
            final m = d.data();
            final name = (m['name'] ?? '').toString().toLowerCase();
            final gender = (m['gender'] ?? '').toString().toLowerCase();
            return "$name $gender".contains(q);
          }).toList();

          if (rabbits.isEmpty) {
            return const Center(child: Text("ไม่พบกระต่าย"));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: rabbits.length,
            itemBuilder: (context, i) {
              final doc = rabbits[i];
              final data = doc.data();

              // ----- ดึงฟิลด์แบบปลอดภัย -----
              final String name = (data['name'] ?? '').toString();
              final String gender = (data['gender'] ?? '').toString();

              final int price = (data['price'] is int)
                  ? data['price'] as int
                  : int.tryParse((data['price'] ?? '0').toString()) ?? 0;

              // ----- สร้างวิดเจ็ตรูป: base64 → memory, ถ้าไม่มีลอง imageUrl, ไม่งั้น placeholder -----
              Widget imageWidget = Container(
                color: const Color(0xFFF3F3F3),
                child: const Icon(Icons.image_not_supported, size: 42, color: Colors.black45),
              );

              // base64 มาก่อน
              final dynamic rawB64 = data['imageBase64'];
              if (rawB64 is String && rawB64.isNotEmpty) {
                try {
                  final Uint8List bytes = base64Decode(rawB64);
                  imageWidget = Image.memory(bytes, fit: BoxFit.cover);
                } catch (_) {
                  imageWidget = Container(
                    color: const Color(0xFFF3F3F3),
                    child: const Icon(Icons.broken_image_outlined, size: 42, color: Colors.black45),
                  );
                }
              } else if (data['imageUrl'] is String && (data['imageUrl'] as String).isNotEmpty) {
                // fallback สำหรับเอกสารเก่าที่เคยใช้ Storage
                imageWidget = Image.network(
                  data['imageUrl'] as String,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFF3F3F3),
                    child: const Icon(Icons.broken_image_outlined, size: 42, color: Colors.black45),
                  ),
                );
              }

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RabbitDetailScreen(rabbit: data, id: doc.id),
                    ),
                  );
                },
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: imageWidget,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (name.isEmpty ? '-' : name) + (gender.isEmpty ? '' : ' ($gender)'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text("ราคา $price บาท"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddRabbitScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
