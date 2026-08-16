import 'package:flutter/material.dart';
import 'main_navigation.dart'; // ดึงไฟล์เมนูที่เราเพิ่งสร้างเข้ามา

void main() {
  runApp(const LungRiebApp());
}

class LungRiebApp extends StatelessWidget {
  const LungRiebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lung Rieb Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      // กำหนดให้แอปเปิดมาเจอหน้า Navigation ที่มีแถบเมนูด้านล่าง
      home: const MainNavigation(), 
    );
  }
}