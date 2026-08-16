import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ReceiptOcrScreen extends StatefulWidget {
  const ReceiptOcrScreen({super.key});
  @override
  State<ReceiptOcrScreen> createState() => _ReceiptOcrScreenState();
}

class _ReceiptOcrScreenState extends State<ReceiptOcrScreen> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isProcessing = false;
  Map<String, dynamic>? _receiptData;

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() { _imageFile = File(pickedFile.path); _receiptData = null; });
    }
  }

  Future<void> _processImage() async {
    if (_imageFile == null) return;
    setState(() { _isProcessing = true; });

    try {
      var request = http.MultipartRequest('POST', Uri.parse('http://10.0.2.2:8000/upload'));
      request.files.add(await http.MultipartFile.fromPath('file', _imageFile!.path));
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var result = json.decode(utf8.decode(response.bodyBytes));
        setState(() { _receiptData = Map<String, dynamic>.from(result['data_simulated']); });
      }
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      setState(() { _isProcessing = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(title: const Text('สแกน (OCR)'), backgroundColor: Colors.teal, foregroundColor: Colors.white, centerTitle: true),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // 🖼️ กรอบรูปขนาดใหญ่
              Container(
                height: 350,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.teal.withOpacity(0.3), width: 2),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: _imageFile != null 
                    ? ClipRRect(borderRadius: BorderRadius.circular(13), child: Image.file(_imageFile!, fit: BoxFit.contain)) 
                    : const Icon(Icons.add_photo_alternate_outlined, size: 80, color: Colors.teal),
              ),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _buildActionButton('ถ่ายรูป', Icons.camera_alt, () => _pickImage(ImageSource.camera)),
                _buildActionButton('เลือกรูป', Icons.image, () => _pickImage(ImageSource.gallery)),
              ]),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _imageFile != null && !_isProcessing ? _processImage : null,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: _isProcessing ? const CircularProgressIndicator(color: Colors.white) : const Text('เริ่มประมวลผล AI', style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 25),
              if (_receiptData != null) RealReceiptCard(ocrData: _receiptData!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(foregroundColor: Colors.teal, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
    );
  }
}

class RealReceiptCard extends StatelessWidget {
  final Map<String, dynamic> ocrData;
  const RealReceiptCard({Key? key, required this.ocrData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String total = ocrData['total'] ?? '0.00';
    List<dynamic> items = ocrData['items'] ?? [];
    String text = items.isNotEmpty ? items[0].toString() : '';
    
    // 🧹 ล้างขยะวินาทีสุดท้าย (ลบปีกกา { } และเครื่องหมายคำพูดส่วนเกิน)
    text = text.replaceAll('{"natural_text":', '')
               .replaceAll('"}', '')
               .replaceAll('{', '')
               .replaceAll('}', '')
               .trim();

    List<String> lines = text.split('\n');

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
      ),
      child: Column(
        children: [
          const Text('ผลลัพธ์การสกัด', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
          const Divider(height: 30, thickness: 1.2),
          ...lines.map((line) {
            String trimmed = line.trim();
            // ลบเครื่องหมายคำพูดที่ AI อาจจะปิดหัวท้ายบรรทัดมาให้
            if (trimmed.startsWith('"')) trimmed = trimmed.substring(1);
            if (trimmed.endsWith('"')) trimmed = trimmed.substring(0, trimmed.length - 1);
            
            if (trimmed.isEmpty || trimmed.length < 2) return const SizedBox.shrink();

            int colonIdx = trimmed.indexOf(':');
            bool isTime = false;

            if (colonIdx > 0 && colonIdx < trimmed.length - 1) {
              String charBefore = trimmed[colonIdx - 1];
              String charAfter = trimmed[colonIdx + 1];
              if (RegExp(r'\d').hasMatch(charBefore) && RegExp(r'\d').hasMatch(charAfter)) {
                isTime = true;
              }
            }

            if (colonIdx != -1 && !isTime) {
              String key = trimmed.substring(0, colonIdx).trim();
              String value = trimmed.substring(colonIdx + 1).trim();
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(flex: 5, child: Text(key, style: TextStyle(color: Colors.grey[700], fontSize: 14))),
                    Expanded(flex: 5, child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                  ],
                ),
              );
            }

            return Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(trimmed, style: const TextStyle(fontSize: 14)),
              ),
            );
          }).toList(),
          const Divider(height: 40, thickness: 1.2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('ยอดรวมสุทธิ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('$total ฿', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.redAccent)),
            ],
          ),
        ],
      ),
    );
  }
}