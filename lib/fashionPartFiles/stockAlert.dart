import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'bulkAction.dart';

class StockAlertPage extends StatefulWidget {
  final bool openLowStock;

  const StockAlertPage({
    super.key,
    this.openLowStock = true,
  });

  @override
  State<StockAlertPage> createState() => _StockAlertPageState();
}

// Selected tab ka curved orange border
class CurvedTabPainter extends CustomPainter {
  final Color color;
  final bool selected;

  CurvedTabPainter({required this.color, required this.selected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final double bottom = size.height - 1;
    const double top = 6;

    final path = Path();

    if (selected) {
      path.moveTo(0, bottom);
      path.cubicTo(
        size.width * 0.22, bottom,
        size.width * 0.11, top,
        size.width * 0.23, top,
      );
      path.lineTo(size.width * 0.80, top);
      path.cubicTo(
        size.width * 0.95, top,
        size.width * 0.85, bottom,
        size.width, bottom,
      );
    } else {
      path.moveTo(0, bottom);
      path.lineTo(size.width, bottom);
    }
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant CurvedTabPainter oldDelegate) {
    return oldDelegate.selected != selected || oldDelegate.color != color;
  }
}

// Main Page
class _StockAlertPageState extends State<StockAlertPage> {
  // Colors
  final Color orange = const Color(0xFFED8023);
  final Color background = const Color(0xFFF4F4F7);
  final Color darkText = const Color(0xFF1B1B1F);
  final Color greyText = const Color(0xFF888891);

  late bool isLowStock;
  bool showAll = false;

  @override
  void initState() {
    super.initState();
    isLowStock = widget.openLowStock;
  }

  final List<Map<String, dynamic>> lowStockProducts = [
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS006', 'stock': 3, 'image': 'assets/images/mi (1).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS007', 'stock': 3, 'image': 'assets/images/mi (2).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS008', 'stock': 3, 'image': 'assets/images/mi (3).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS009', 'stock': 3, 'image': 'assets/images/mi (4).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS010', 'stock': 5, 'image': 'assets/images/mi (5).png'},
    ];

  final List<Map<String, dynamic>> outOfStockProducts = [
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS020', 'stock': 0, 'image': 'assets/images/mi (1).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS021', 'stock': 0, 'image': 'assets/images/mi (2).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS022', 'stock': 0, 'image': 'assets/images/mi (3).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS023', 'stock': 0, 'image': 'assets/images/mi (4).png'},
    {'name': 'Stylish Women Floral Dress', 'sku': 'FS024', 'stock': 0, 'image': 'assets/images/mi (5).png'},
   ];

  List<BoxShadow> get raisedShadow {
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.15),
        blurRadius: 12,
        spreadRadius: 1,
        offset: const Offset(0, 5),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final products = isLowStock ? lowStockProducts : outOfStockProducts;
    final visibleProducts = showAll ? products : products.take(4).toList();
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.25),
        titleSpacing: 0,
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFE0E0E6),
          ),
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, color: darkText, size: 25),
        ),
        title: Text(
          'Stock Alert',
          style: TextStyle(
            color: darkText,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 15),
            buildTabs(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 16, 15, 20),
                child: Column(
                  children: [
                    buildAlertBanner(),
                    const SizedBox(height: 16),
                    // product card
                    ...visibleProducts.map((product) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: buildProductCard(product),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ---------------- BOTTOM BUTTON ----------------
      bottomNavigationBar: SafeArea(
        child: Container(
          color: background,
          padding: const EdgeInsets.fromLTRB(15, 8, 15, 18),
          child: SizedBox(
            height: 45,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  showAll = !showAll;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                elevation: 8,
                shadowColor: orange.withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                showAll ? 'SHOW LESS' : 'VIEW ALL ALERTS',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // TABS (Low Stock aur Out of Stock)
  Widget buildTabs() {
    return Row(
      children: [
        Expanded(
          child: buildTabItem(
            title: 'Low Stock (18)',
            selected: isLowStock,
            onTap: () {
              setState(() {
                isLowStock = true;
                showAll = false;
              });
            },
          ),
        ),
        Expanded(
          child: buildTabItem(
            title: '+Out of Stock (20)',
            selected: !isLowStock,
            onTap: () {
              setState(() {
                isLowStock = false;
                showAll = false;
              });
            },
          ),
        ),
      ],
    );
  }

  // Ek single tab
  Widget buildTabItem({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: CurvedTabPainter(color: orange, selected: selected),
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: selected ? orange : darkText,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // PINK ALERT BANNER
  Widget buildAlertBanner() {
    final int count = isLowStock ? 18 : 20;
    final String message = isLowStock ? 'low on Stock' : 'out of Stock';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD6D6),
        borderRadius: BorderRadius.circular(8),
        boxShadow: raisedShadow,
      ),
      child: Row(
        children: [
          // Red icon
          const Icon(Icons.error_outline, color: Colors.red, size: 24),

          const SizedBox(width: 10),

          // Message
          Expanded(
            child: Text(
              '$count Products are running $message',
              style: TextStyle(
                color: darkText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Orange "View All" button
          GestureDetector(
            onTap: () {
              setState(() {
                showAll = true;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: orange,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: orange.withOpacity(0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                'View All',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PRODUCT CARD
  Widget buildProductCard(Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () {
        // navigation
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BulkActionPage(
              products: isLowStock ? lowStockProducts : outOfStockProducts,
              initialSelectedProduct: product,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: raisedShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                product['image'],
                width: 66,
                height: 66,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 66,
                    height: 66,
                    color: const Color(0xFFEDEDF1),
                    child: const Icon(Icons.image_outlined),
                  );
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Stock : ${product['stock']} Units',
                    style: TextStyle(color: greyText, fontSize: 12),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBDA),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isLowStock ? 'Low Stock' : 'Out of Stock',
                          style: TextStyle(
                            color: orange,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      Icon(Icons.arrow_forward, color: orange, size: 20),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}