import 'package:fashion_partner/fashionPartFiles/refPage.dart';
import 'package:flutter/material.dart';

const Color orangeColor = Color(0xFFFF6D00);
const Color backgroundColor = Color(0xFFF2F2F7);

class RefundPageScreen extends StatefulWidget {
  const RefundPageScreen({super.key});

  @override
  State<RefundPageScreen> createState() => _RefundPageScreenState();
}

class _RefundPageScreenState extends State<RefundPageScreen> {
  late double screenWidth;
  late double screenHeight;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  int selectedTab = 2;

  final List<String> tabs = [
    'Return Requests',
    'Refunds',
    'Completed',
  ];

  final List<int> tabFlex = [1, 1, 1];

  final TextEditingController searchController = TextEditingController();

  String selectedDate = 'Last 30 Days';

  final List<Map<String, dynamic>> completedOrders = [
    {
      'image': 'assets/images/girl1.png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
    },
    {
      'image': 'assets/images/r&r (8).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
    },
    {
      'image': 'assets/images/r&r (2).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
    },
    {
      'image': 'assets/images/r&r (7).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
    },
    {
      'image': 'assets/images/r&r (4).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
    },
    {
      'image': 'assets/images/r&r (6).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
    },
  ];

  List<Map<String, dynamic>> get filteredOrders {
    final query = searchController.text.toLowerCase().trim();

    return completedOrders.where((order) {
      return order['name'].toString().toLowerCase().contains(query) ||
          order['orderId'].toString().toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    screenWidth = media.size.width;
    screenHeight = media.size.height;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            size: s(25),
            color: Colors.black,
          ),
        ),
        title: Text(
          'Return & Refunds',
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // TABS SECTION - FIXED
            SizedBox(height: v(15)),
            SizedBox(
              height: v(58),
              child: Container(
                color: backgroundColor,
                child: SizedBox(
                  height: v(44),
                  child: CustomPaint(
                    painter: TabLinePainter(
                      selectedTab: selectedTab,
                      tabFlex: tabFlex,
                      lineColor: orangeColor,
                      scale: s(1),
                      verticalScale: v(1),
                    ),
                    child: Row(
                      children: List.generate(tabs.length, (index) {
                        bool isSelected = selectedTab == index;

                        return Expanded(
                          flex: tabFlex[index],
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (index == 1) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RefundPage(),
                                  ),
                                );
                              } else {
                                setState(() {
                                  selectedTab = index;
                                });
                              }
                            },
                            child: Container(
                              alignment: Alignment.center,
                              child: Text(
                                tabs[index],
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: s(14),
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? orangeColor
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),

            // SEARCH AND FILTER - FIXED
            Padding(
              padding: EdgeInsets.fromLTRB(
                s(15),
                v(15),
                s(15),
                v(15),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: v(45),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(s(10)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: s(8),
                            offset: Offset(0, v(2)),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: s(10)),
                          Icon(
                            Icons.search,
                            color: orangeColor,
                            size: s(25),
                          ),
                          SizedBox(width: s(10)),
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              onChanged: (value) {
                                setState(() {});
                              },
                              style: TextStyle(
                                fontSize: s(14),
                                color: Colors.black,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search ...',
                                hintStyle: TextStyle(
                                  fontSize: s(14),
                                  color: Colors.grey.shade500,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          Container(
                            height: v(25),
                            width: 1,
                            color: const Color(0xFFE6E6E6),
                          ),
                          SizedBox(
                            width: s(36),
                            child: Icon(
                              Icons.mic_none,
                              color: orangeColor,
                              size: s(25),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: s(10)),
                  GestureDetector(
                    onTap: showDateFilter,
                    child: Container(
                      height: v(45),
                      padding: EdgeInsets.symmetric(
                        horizontal: s(15),
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9E9ED),
                        borderRadius: BorderRadius.circular(s(10)),
                        border: Border.all(
                          color: const Color(0xFFD8D8DE),
                        ),
                      ),
                      child: Text(
                        selectedDate,
                        style: TextStyle(
                          fontSize: s(11),
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ONLY PRODUCT CARDS WILL SCROLL
            Expanded(
              child: filteredOrders.isEmpty
                  ? Center(
                child: Text(
                  'No orders found',
                  style: TextStyle(
                    fontSize: s(14),
                    color: Colors.grey,
                  ),
                ),
              )
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  s(17),
                  0,
                  s(17),
                  v(15),
                ),
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = filteredOrders[index];

                  return buildOrderCard(order);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // COMPLETED ORDER CARD
  Widget buildOrderCard(Map<String, dynamic> order) {
    return Container(
      margin: EdgeInsets.only(bottom: v(15)),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.09),
            blurRadius: s(8),
            offset: Offset(0, v(3)),
          ),
        ],
      ),
      child: Row(
        children: [
          // PRODUCT IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(s(8)),
            child: Image.asset(
              order['image'],
              width: s(64),
              height: v(64),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: s(64),
                  height: v(64),
                  color: const Color(0xFFF1E6E0),
                  child: Icon(
                    Icons.image_outlined,
                    color: Colors.grey,
                    size: s(25),
                  ),
                );
              },
            ),
          ),

          SizedBox(width: s(10)),

          // PRODUCT DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: v(10)),

                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Order Id: ',
                        style: TextStyle(
                          fontSize: s(13),
                          color: Colors.grey.shade600,
                        ),
                      ),
                      TextSpan(
                        text: order['orderId'],
                        style: TextStyle(
                          fontSize: s(13),
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: v(10)),

                Row(
                  children: [
                    Text(
                      'Refunded',
                      style: TextStyle(
                        fontSize: s(13),
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(width: s(10)),
                    Icon(
                      Icons.circle,
                      size: s(5),
                      color: Colors.grey.shade400,
                    ),
                    SizedBox(width: s(10)),
                    Flexible(
                      child: Text(
                        order['date'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: s(12),
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: s(5)),

          // STATUS AND PRICE
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(7),
                  vertical: v(3),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F5E6),
                  borderRadius: BorderRadius.circular(s(4)),
                ),
                child: Text(
                  'Completed',
                  style: TextStyle(
                    fontSize: s(9),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF23963B),
                  ),
                ),
              ),

              SizedBox(height: v(25)),

              Text(
                order['price'],
                style: TextStyle(
                  fontSize: s(15),
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // DATE FILTER BOTTOM SHEET
  void showDateFilter() {
    final List<String> dateOptions = [
      'Last 7 Days',
      'Last 30 Days',
      'Last 3 Months',
      'Last 6 Months',
      'This Year',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(s(20)),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(s(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Date Range',
                style: TextStyle(
                  fontSize: s(16),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: v(12)),
              ...dateOptions.map((date) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    date,
                    style: TextStyle(fontSize: s(13)),
                  ),
                  trailing: selectedDate == date
                      ? Icon(
                    Icons.check,
                    color: orangeColor,
                    size: s(20),
                  )
                      : null,
                  onTap: () {
                    setState(() {
                      selectedDate = date;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
              SizedBox(height: v(10)),
            ],
          ),
        );
      },
    );
  }
}

// TAB BORDER PAINTER

class TabLinePainter extends CustomPainter {
  final int selectedTab;
  final List<int> tabFlex;
  final Color lineColor;
  final double scale;
  final double verticalScale;

  TabLinePainter({
    required this.selectedTab,
    required this.tabFlex,
    required this.lineColor,
    required this.scale,
    required this.verticalScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (tabFlex.isEmpty ||
        selectedTab < 0 ||
        selectedTab >= tabFlex.length) {
      return;
    }

    int total = tabFlex.fold(0, (sum, value) => sum + value);

    int before = 0;

    for (int i = 0; i < selectedTab; i++) {
      before += tabFlex[i];
    }

    double left = size.width * before / total;

    double right =
        size.width * (before + tabFlex[selectedTab]) / total;

    double top = 2 * verticalScale;
    double bottom = size.height - verticalScale;

    // SELECTED TAB CURVED BACKGROUND
    Path fillPath = Path();

    fillPath.moveTo(left - 8 * scale, bottom);

    fillPath.cubicTo(
      left + 4 * scale,
      bottom,
      left + 6 * scale,
      top + 24 * verticalScale,
      left + 12 * scale,
      top + 10 * verticalScale,
    );

    fillPath.quadraticBezierTo(
      left + 16 * scale,
      top,
      left + 30 * scale,
      top,
    );

    fillPath.lineTo(right - 30 * scale, top);

    fillPath.quadraticBezierTo(
      right - 16 * scale,
      top,
      right - 12 * scale,
      top + 10 * verticalScale,
    );

    fillPath.cubicTo(
      right - 6 * scale,
      top + 24 * verticalScale,
      right - 4 * scale,
      bottom,
      right + 8 * scale,
      bottom,
    );

    fillPath.close();

    // GRADIENT BACKGROUND
    Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withOpacity(0.2),
          lineColor.withOpacity(0),
        ],
      ).createShader(
        Rect.fromLTRB(
          left - 10 * scale,
          top,
          right + 10 * scale,
          bottom,
        ),
      );

    canvas.drawPath(fillPath, fillPaint);

    // CURVED ORANGE OUTLINE
    Path linePath = Path();

    linePath.moveTo(-14 * scale, bottom);
    linePath.lineTo(left - 8 * scale, bottom);

    linePath.cubicTo(
      left + 4 * scale,
      bottom,
      left + 6 * scale,
      top + 24 * verticalScale,
      left + 12 * scale,
      top + 10 * verticalScale,
    );

    linePath.quadraticBezierTo(
      left + 16 * scale,
      top,
      left + 30 * scale,
      top,
    );

    linePath.lineTo(right - 30 * scale, top);

    linePath.quadraticBezierTo(
      right - 16 * scale,
      top,
      right - 12 * scale,
      top + 10 * verticalScale,
    );

    linePath.cubicTo(
      right - 6 * scale,
      top + 24 * verticalScale,
      right - 4 * scale,
      bottom,
      right + 8 * scale,
      bottom,
    );

    linePath.lineTo(size.width + 14 * scale, bottom);

    Paint linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant TabLinePainter oldDelegate) {
    return oldDelegate.selectedTab != selectedTab ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.scale != scale ||
        oldDelegate.verticalScale != verticalScale ||
        oldDelegate.tabFlex != tabFlex;
  }
}

