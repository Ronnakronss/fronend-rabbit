import 'dart:convert'; // base64Encode / base64Decode
import 'dart:typed_data';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img; // ใช้ย่อ/บีบอัดรูป

class AddRabbitScreen extends StatefulWidget {
  const AddRabbitScreen({super.key});

  @override
  State<AddRabbitScreen> createState() => _AddRabbitScreenState();
}

class _AddRabbitScreenState extends State<AddRabbitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _gender = "ผู้";
  Uint8List? _imageBytes; // bytes สำหรับพรีวิว/บันทึก
  bool _loading = false;

  // ปรับได้ตามต้องการ
  static const int _maxDocBytes = 900000; // กันชนก่อนถึง 1MB ของ Firestore
  static const int _warnImageBytes = 700 * 1024; // เตือนถ้ารูปยังใหญ่หลังบีบ

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ย่อความกว้างสูงสุด 512px และบีบอัดเป็น JPEG คุณภาพ 70 (เล็กลงมาก)
  Uint8List _shrinkToBase64Friendly(Uint8List input) {
    final decoded = img.decodeImage(input);
    if (decoded == null) return input;

    const maxW = 512;
    img.Image processed = decoded;
    if (decoded.width > maxW) {
      final newH = (decoded.height * maxW / decoded.width).round();
      processed = img.copyResize(decoded, width: maxW, height: newH);
    }

    final jpg = img.encodeJpg(processed, quality: 70);
    return Uint8List.fromList(jpg);
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked == null) return;

    Uint8List raw;
    if (kIsWeb) {
      raw = await picked.readAsBytes();
    } else {
      raw = await File(picked.path).readAsBytes();
    }

    final optimized = _shrinkToBase64Friendly(raw);

    if (optimized.lengthInBytes > _warnImageBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("รูปยังค่อนข้างใหญ่ แนะนำครอป/เลือกรูปที่เล็กลง")),
      );
    }

    setState(() => _imageBytes = optimized);
  }

  Future<void> _chooseImage() async {
    // Bottom sheet ให้เลือกที่มา (เว็บก็ขึ้นได้—กล้องแล้วแต่เบราว์เซอร์รองรับ)
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('เลือกรูปจากแกลเลอรี'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('ถ่ายรูปด้วยกล้อง'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_imageBytes != null)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('เอารูปออก'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _imageBytes = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveRabbit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณาเลือกรูป/ถ่ายรูปกระต่าย")),
      );
      return;
    }

    final base64Str = base64Encode(_imageBytes!);
    if (base64Str.length > _maxDocBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("รูปยังใหญ่เกินไปหลังบีบอัด กรุณาเลือกรูปที่เล็กลง")),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await FirebaseFirestore.instance.collection("rabbits").add({
        "name": _nameCtrl.text.trim(),
        "gender": _gender,
        "price": int.tryParse(_priceCtrl.text) ?? 0,
        "desc": _descCtrl.text.trim(),
        "imageBase64": base64Str,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("บันทึกไม่สำเร็จ: $e")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave = !_loading;

    return Scaffold(
      appBar: AppBar(title: const Text("เพิ่มกระต่าย (Base64)")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // พรีวิวรูป + ปุ่มเลือก/ถ่าย
              InkWell(
                onTap: _chooseImage,
                borderRadius: BorderRadius.circular(12),
                child: _imageBytes == null
                    ? Container(
                        height: 170,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_a_photo, size: 40),
                              SizedBox(height: 6),
                              Text('แตะเพื่อเลือกรูป/ถ่ายรูป'),
                            ],
                          ),
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Image.memory(_imageBytes!, height: 200, width: double.infinity, fit: BoxFit.cover),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: FilledButton.tonal(
                                onPressed: _chooseImage,
                                child: const Text('เปลี่ยนรูป'),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "ชื่อกระต่าย"),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "กรุณากรอกชื่อกระต่าย" : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField(
                value: _gender,
                items: const [
                  DropdownMenuItem(value: "ผู้", child: Text("ผู้")),
                  DropdownMenuItem(value: "เมีย", child: Text("เมีย")),
                  DropdownMenuItem(value: "ไม่ระบุ", child: Text("ไม่ระบุ")),
                ],
                onChanged: (v) => setState(() => _gender = v!),
                decoration: const InputDecoration(labelText: "เพศ"),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: "ราคา (บาท)"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "รายละเอียด"),
              ),
              const SizedBox(height: 20),

              _loading
                  ? const CircularProgressIndicator()
                  : FilledButton(
                      onPressed: canSave ? _saveRabbit : null,
                      child: const Text("บันทึก"),
                    ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _chooseImage,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('เพิ่มรูป'),
      ),
    );
  }
}
