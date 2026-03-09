import 'package:flutter/material.dart';

class RabbitDetailScreen extends StatelessWidget {
  final Map<String, dynamic> rabbit;
  final String id;

  const RabbitDetailScreen({super.key, required this.rabbit, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(rabbit['name'] ?? 'Rabbit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.network(rabbit['imageUrl'], height: 200, fit: BoxFit.cover),
            const SizedBox(height: 16),
            Text("ชื่อ: ${rabbit['name']}", style: const TextStyle(fontSize: 18)),
            Text("เพศ: ${rabbit['gender']}"),
            Text("ราคา: ${rabbit['price']} บาท"),
            const SizedBox(height: 10),
            Text("รายละเอียด:",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(rabbit['desc'] ?? "ไม่มีรายละเอียด"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("เพิ่มลงตะกร้า (ตัวอย่าง)")));
              },
              child: const Text("เพิ่มลงตะกร้า"),
            ),
          ],
        ),
      ),
    );
  }
}
