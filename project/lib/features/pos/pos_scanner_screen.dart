import 'package:flutter/material.dart';

// 1. Model สำหรับสินค้าในตะกร้า
class CartItem {
  final String id;
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });
}

class PosScannerScreen extends StatefulWidget {
  const PosScannerScreen({super.key});

  @override
  State<PosScannerScreen> createState() => _PosScannerScreenState();
}

class _PosScannerScreenState extends State<PosScannerScreen> {
  List<CartItem> cart = [];

  // 2. ข้อมูลหมวดหมู่และสินค้าจำลอง
  final List<Map<String, dynamic>> categories = [
    {
      'name': 'อาหาร',
      'icon': Icons.fastfood,
      'color': Colors.orange,
      'items': [
        {'id': 'f1', 'name': 'ข้าวผัดกะเพรา', 'price': 50.0},
        {'id': 'f2', 'name': 'ก๋วยเตี๋ยวเรือ', 'price': 45.0},
      ]
    },
    {
      'name': 'เครื่องดื่ม',
      'icon': Icons.local_drink,
      'color': Colors.blue,
      'items': [
        {'id': 'd1', 'name': 'น้ำดื่ม 600ml', 'price': 10.0},
        {'id': 'd2', 'name': 'กาแฟเย็น', 'price': 35.0},
      ]
    },
    {
      'name': 'บิล/น้ำไฟ',
      'icon': Icons.receipt_long,
      'color': Colors.purple,
      'items': [
        {'id': 'b1', 'name': 'ค่าน้ำประปา', 'price': 150.0},
        {'id': 'b2', 'name': 'ค่าไฟฟ้า', 'price': 850.0},
      ]
    },
    {
      'name': 'ของใช้',
      'icon': Icons.shopping_bag,
      'color': Colors.green,
      'items': [
        {'id': 's1', 'name': 'สบู่', 'price': 15.0},
        {'id': 's2', 'name': 'ยาสีฟัน', 'price': 40.0},
      ]
    },
  ];

  // ฟังก์ชันเพิ่มสินค้าลงตะกร้า
  void _addToCart(Map<String, dynamic> item) {
    setState(() {
      int index = cart.indexWhere((c) => c.id == item['id']);
      if (index >= 0) {
        cart[index].quantity++;
      } else {
        cart.add(CartItem(
          id: item['id'],
          name: item['name'],
          price: item['price'],
        ));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('เพิ่ม ${item['name']} แล้ว'), duration: const Duration(milliseconds: 500)),
    );
  }

  double get totalPrice => cart.fold(0, (sum, item) => sum + (item.price * item.quantity));

  // หน้าต่างเลือกสินค้าในหมวดหมู่
  void _showProductList(Map<String, dynamic> category) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('เลือกสินค้า: ${category['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              ...List.generate(category['items'].length, (index) {
                final item = category['items'][index];
                return ListTile(
                  leading: CircleAvatar(backgroundColor: category['color'], child: const Icon(Icons.add, color: Colors.white)),
                  title: Text(item['name']),
                  subtitle: Text('฿${item['price']}'),
                  onTap: () {
                    _addToCart(item);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('รายการ'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => setState(() => cart.clear()),
          )
        ],
      ),
      body: Column(
        children: [
          // ส่วนที่ 1: หมวดหมู่สินค้า (Grid View)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.4,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return InkWell(
                  onTap: () => _showProductList(cat),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cat['icon'], size: 40, color: cat['color']),
                        const SizedBox(height: 8),
                        Text(cat['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(alignment: Alignment.centerLeft, child: Text('รายการในตะกร้า', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ),

          // ส่วนที่ 2: รายการในตะกร้า
          Expanded(
            child: cart.isEmpty
                ? const Center(child: Text('ยังไม่มีการเลือกรายการ', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          title: Text(item.name),
                          subtitle: Text('฿${item.price} x ${item.quantity}'),
                          trailing: Text('฿${(item.price * item.quantity).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // ส่วนที่ 3: สรุปราคาด้านล่าง
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ราคารวมทั้งหมด', style: TextStyle(color: Colors.grey)),
                Text('฿${totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
              ],
            ),
            ElevatedButton(
              onPressed: cart.isEmpty ? null : () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('ชำระเงิน', style: TextStyle(fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}