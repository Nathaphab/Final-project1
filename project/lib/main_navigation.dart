import 'package:flutter/material.dart';
// นำเข้าหน้าจอที่เราสร้างไว้ทั้ง 2 หน้า
import 'features/pos/pos_scanner_screen.dart';
import 'features/expenses/receipt_ocr_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0; // ตัวแปรเก็บว่าตอนนี้เลือกแท็บไหนอยู่ (เริ่มที่ 0)

  // รายการหน้าจอที่จะสลับแสดงผล
  final List<Widget> _screens = [
    const PosScannerScreen(), // Index 0: หน้า POS
    const ReceiptOcrScreen(), // Index 1: หน้าสแกนใบเสร็จ OCR
  ];

  // ฟังก์ชันสำหรับเปลี่ยนแท็บเมื่อผู้ใช้กดเมนู
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ส่วนเนื้อหาจะเปลี่ยนไปตาม _selectedIndex
      body: _screens[_selectedIndex],
      
      // แถบเมนูด้านล่าง
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.teal, // สีตอนที่ถูกเลือก
        unselectedItemColor: Colors.grey, // สีตอนที่ไม่ได้เลือก
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.point_of_sale),
            label: 'หมวดหมู่',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'สแกน',
          ),
        ],
      ),
    );
  }
}