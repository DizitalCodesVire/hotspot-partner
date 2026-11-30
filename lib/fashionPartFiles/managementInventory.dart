import 'dart:math' as math;
import 'package:fashion_partner/fashionPartFiles/addProduct.dart';
import 'package:fashion_partner/fashionPartFiles/editProduct.dart';
import 'package:fashion_partner/fashionPartFiles/stockAlert.dart';
import 'stockDetails.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'miPage.dart';

const Color kOrange = Color(0xFFF08A24);
const Color kOrangeDark = Color(0xFFE8731A);
const bool showBottomStrip = true;

// RESPONSIVE SCALE
double pageScale(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  return (width / 390).clamp(0.85, 1.20);
}

// STAT CARD DATA
class StatItem {
  final String title;
  final String value;
  final Color gradientTop;
  final Color gradientBottom;

  const StatItem(
      this.title,
      this.value,
      this.gradientTop,
      this.gradientBottom,
      );
}

const List<StatItem> stats = [
  StatItem('Total Products', '248453', Color(0xFF311DB8), Color(0xFF10007E)),
  StatItem('In Stock', '248453', Color(0xFF90CD00), Color(0xFF006800)),
  StatItem('Low Stock', '248453', Color(0xFFE5D200), Color(0xFF969100)),
  StatItem('Out of Stock', '248453', Color(0xFFFB009F), Color(0xFF7B0144)),
];

// QUICK ACTION DATA
class ActionItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const ActionItem(this.title, this.icon, this.color, {this.onTap});
}

// MAIN SCREEN
class ManagementInventoryScreen extends StatelessWidget {
  const ManagementInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final height = media.size.height;
    final scale = (width / 390).clamp(0.85, 1.20);

    // Figma frame (390 x 844) -> device scale
    final sx = width / 390; // horizontal
    final sy = height / 844; // vertical
    const whiteFaded = Color(0x33FFFFFF); // #FFFFFF33

    final sidePad = width * 0.07;
    final sheetTop = height * 0.37;

    final stripHeight = showBottomStrip
        ? height * 0.015 + media.padding.bottom  // end line adjust
        : 0.0;

    final actions = [
      ActionItem(
        'Add\nProducts',
        Icons.add_circle_outline,
        const Color(0xFF3B22B5),
        onTap: () {
          Navigator.push(context,
            MaterialPageRoute(builder: (context) => const AddProductPage(),),
          );
        },
      ),
      ActionItem(
        'Bulk\nUpload',
        Icons.file_upload_outlined,
        const Color(0xFFF0A020),
        onTap: () {
          Navigator.push(context,
            MaterialPageRoute(builder: (context) => const EditProductPage(),),
          );
        },
      ),
      ActionItem(
        'Stock\nAlert',
        Icons.notifications_none_rounded,
        const Color(0xFF2E7D32),
        onTap: () {
          Navigator.push(context,
            MaterialPageRoute(builder: (context) => const StockAlertPage(),),
          );
        },
      ),
      ActionItem(
        'Business\nReports',
        Icons.bar_chart_rounded,
        const Color(0xFFD32F2F),
        onTap: () {
          Navigator.push(context,
            MaterialPageRoute(builder: (context) => const  StockDetailsPage(),),
          );
        },
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F3F3),
        body: Stack(
          children: [
            // ORANGE BACKGROUND
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: sheetTop + 40 * scale,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFDF6600),
                      Color(0xFFFFAE68),
                    ],
                    stops: [0.0, 1.0],
                  ),
                ),
              ),
            ),

            // HANGER + SPARKLES (background decoration)
            Positioned(
              top: media.padding.top,
              left: 219 * sx,
              child: SizedBox(
                width: 75 * sx,
                height: 70 * sy,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Hanger: w 65.99, h 50.28, top 11.73, left 0.01
                    Positioned(
                      top: 35 * sy,
                      left: 0.01 * sx,
                      child: Icon(
                        Icons.checkroom_outlined,
                        size: 65.99 * sx,
                        color: whiteFaded,
                      ),
                    ),

                    // Left sparkle: w 19.33, h 19.34, top 19.46
                    Positioned(
                      top: 30 * sy,
                      left: 0,
                      child: CustomPaint(
                        size: Size(19.34 * sx, 19.34 * sx),
                        painter: const SparklePainter(color: whiteFaded),
                      ),
                    ),

                    // Right sparkle
                    Positioned(
                      top: 20 * sy,
                      left: 51 * sx,
                      child: CustomPaint(
                        size: Size(19.34 * sx, 19.34 * sx),
                        painter: const SparklePainter(color: whiteFaded),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // HEADER IMAGE
            Positioned(
              top: 80 * sy,
              left: 185 * sx,
              width: 235 * sx,
              height: 235 * sx,
              child: Image.asset(
                'assets/images/mi.png',
                fit: BoxFit.contain,
                alignment: Alignment.topLeft,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),

            // BACK BUTTON
            Positioned(
              top: media.padding.top + 6 * scale,
              left: sidePad - 12 * scale,
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 25 * scale,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            // HEADER TEXT
            Positioned(
              top: media.padding.top + height * 0.095,
              left: sidePad,
              width: width * 0.75,
              child: HeaderText(scale: scale),
            ),
            Positioned(
              top: media.padding.top + 215 * sy,
              left: sidePad,
              child: Row(
                children: List.generate(
                  3,
                      (i) => Padding(
                    padding: EdgeInsets.only(right: i == 2 ? 0 : 5 * sx),
                    child: CustomPaint(
                      size: Size(21 * sx, 21 * sx),
                      painter: const BadgeStarPainter(borderWidth: 1),
                    ),
                  ),
                ),
              ),
            ),

            // WHITE CONTENT SHEET
            Positioned(
              top: sheetTop,
              left: 0,
              right: 0,
              bottom: stripHeight,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24 * scale),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    sidePad,
                    22 * scale,
                    sidePad,
                    20 * scale,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // STAT CARDS
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        crossAxisCount: 2,
                        crossAxisSpacing: 12 * scale,
                        mainAxisSpacing: 12 * scale,
                        childAspectRatio: 1.6,

                        children: [
                          // Total Products
                          StatCard(
                            item: stats[0],
                            scale: scale,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MiPage(),
                                ),
                              );
                            },
                          ),

                          // In Stock
                          StatCard(
                            item: stats[1],
                            scale: scale,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const StockDetailsPage(),
                                ),
                              );
                            },
                          ),

                          // Low Stock
                          StatCard(
                            item: stats[2],
                            scale: scale,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const StockAlertPage(
                                    openLowStock: true,
                                  ),
                                ),
                              );
                            },
                          ),

                          // Out of Stock
                          StatCard(
                            item: stats[3],
                            scale: scale,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const StockAlertPage(
                                    openLowStock: false,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                      SizedBox(height: 25 * scale),

                      // VIEW INVENTORY BUTTON
                      ViewInventoryButton(
                        scale: scale,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MiPage(),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 25 * scale),

                      // QUICK ACTIONS HEADER
                      QuickActionsHeader(
                        scale: scale,
                        onSeeAll: () {},
                      ),

                      SizedBox(height: 20 * scale),

                      // QUICK ACTION CARDS
                      Row(
                        children: [
                          for (int i = 0; i < actions.length; i++) ...[
                            if (i != 0) SizedBox(width: 8 * scale),
                            Expanded(
                              child: SizedBox(
                                height: 88 * scale,
                                child: ActionCard(
                                  item: actions[i],
                                  scale: scale,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// HEADER TEXT
class HeaderText extends StatelessWidget {
  final double scale;

  const HeaderText({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Inventory\nManagement',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25 * scale,
            height: 1.0,
            letterSpacing: 0,
            fontWeight: FontWeight.w700,
            shadows: const [
              Shadow(
                color: Color(0x29000000),
                offset: Offset(0, 3),
                blurRadius: 10,
              ),
            ],
          ),
        ),

        SizedBox(height: 20 * scale),

        Text(
          'Track and manage your\nproducts stock in real time',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13 * scale,
            height: 1.3,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// STAT CARD
class StatCard extends StatelessWidget {
  final StatItem item;
  final double scale;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.item,
    required this.scale,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE0E0E0),
            Color(0xFFF5F5F5),
          ],
        ),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border.all(
          color: Colors.white,
          width: 1.2 * scale,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.22),
            blurRadius: 18 * scale,
            offset: Offset(0, 10 * scale),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 4 * scale,
            offset: Offset(0, 2 * scale),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10 * scale),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              10 * scale,
              15 * scale,
              10 * scale,
              15 * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30 * scale,
                      height: 30 * scale,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5 * scale),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [item.gradientTop, item.gradientBottom],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x4D000000),
                            offset: Offset(0, 3 * scale),
                            blurRadius: 5 * scale,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.view_in_ar_outlined,
                        color: Colors.white,
                        size: 20 * scale,
                      ),
                    ),

                    SizedBox(width: 10 * scale),

                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13 * scale,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                Text(
                  item.value,
                  style: TextStyle(
                    fontSize: 18 * scale,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// VIEW INVENTORY BUTTON
class ViewInventoryButton extends StatelessWidget {
  final VoidCallback onTap;
  final double scale;

  const ViewInventoryButton({
    super.key,
    required this.onTap,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 45 * scale,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10 * scale),
        gradient: const LinearGradient(
          colors: [kOrange, kOrangeDark],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black87.withOpacity(0.35),
            blurRadius: 16 * scale,
            offset: Offset(0, 4 * scale),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10 * scale),
          onTap: onTap,
          child: Center(
            child: Text(
              'View Inventory',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16 * scale,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// QUICK ACTIONS HEADER
class QuickActionsHeader extends StatelessWidget {
  final VoidCallback onSeeAll;
  final double scale;

  const QuickActionsHeader({
    super.key,
    required this.onSeeAll,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 17 * scale,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 5 * scale),

              Container(
                width: 50 * scale,
                height: 3 * scale,
                decoration: BoxDecoration(
                  color: kOrange,
                  borderRadius: BorderRadius.circular(20 * scale),
                ),
              ),
            ],
          ),
        ),

        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(6 * scale),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 4 * scale,
              horizontal: 6 * scale,
            ),
            child: Text(
              'See All',
              style: TextStyle(
                color: kOrange,
                fontSize: 14 * scale,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// QUICK ACTION CARD
class ActionCard extends StatelessWidget {
  final ActionItem item;
  final double scale;

  const ActionCard({
    super.key,
    required this.item,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0x80EAE7D4)
          ],
        ),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border.all(
          color: const Color(0xFFDEDBC6),
          width: 0.8 * scale,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 14 * scale,
            offset: Offset(0, 8 * scale),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.5),
            blurRadius: 3 * scale,
            offset: Offset(0, 2 * scale),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10 * scale),
          onTap: item.onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30 * scale,
                height: 30 * scale,
                decoration: BoxDecoration(
                  color: Color.lerp(item.color, Colors.white, 0.88),
                  borderRadius: BorderRadius.circular(10 * scale),
                  border: Border.all(
                    color: item.color.withOpacity(0.25),
                  ),
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: 18 * scale,
                ),
              ),

              SizedBox(height: 10 * scale),

              Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.w500,
                  height: 1.15,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// INVENTORY PLACEHOLDER
class InventoryListScreen extends StatelessWidget {
  const InventoryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kOrange,
        foregroundColor: Colors.white,
        title: const Text('Inventory'),
      ),
      body: const Center(
        child: Text('Inventory List'),
      ),
    );
  }
}

// 8-POINT BADGE STAR
class BadgeStarPainter extends CustomPainter {
  final double borderWidth;

  const BadgeStarPainter({this.borderWidth = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2 - borderWidth;
    final inner = outer * 0.82;
    final path = Path();
    const points = 8;

    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outer : inner;
      final a = (math.pi / points) * i - math.pi / 2;
      final p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withOpacity(0.35)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 4-POINT SPARKLE (hanger ke pass wale stars)
class SparklePainter extends CustomPainter {
  final Color color;

  const SparklePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..quadraticBezierTo(w / 2, h / 2, w, h / 2)
      ..quadraticBezierTo(w / 2, h / 2, w / 2, h)
      ..quadraticBezierTo(w / 2, h / 2, 0, h / 2)
      ..quadraticBezierTo(w / 2, h / 2, w / 2, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}