import 'package:fashion_partner/fashionPartFiles/commissionHistory.dart';
import 'package:fashion_partner/fashionPartFiles/commissionOverview.dart';
import 'package:fashion_partner/fashionPartFiles/topProducts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SalesAnalyticsPage extends StatefulWidget {
  const SalesAnalyticsPage({super.key});

  @override
  State<SalesAnalyticsPage> createState() => _SalesAnalyticsPageState();
}

class _SalesAnalyticsPageState extends State<SalesAnalyticsPage> {

  int selectedTab = 5;
  int selectedPeriod = 0;

  late double screenWidth;
  late double screenHeight;

  double s(double value) =>
      value * (screenWidth / 360).clamp(0.85, 1.20);

  double v(double value) =>
      value * (screenHeight / 800).clamp(0.85, 1.20);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    screenWidth = media.size.width;
    screenHeight = media.size.height;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F7),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(v(56)),
          child: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            title: Row(
              children: [
                SizedBox(width: s(14)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back,
                    size: s(25),
                    color: const Color(0xFF333333),
                  ),
                ),
                SizedBox(width: s(17)),
                Text(
                  'Commissions',
                  style: TextStyle(
                    fontSize: s(16),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        ),

        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              s(15),
              v(21),
              s(15),
              v(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOP TABS
                SizedBox(
                  height: v(45),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: s(1)),
                    itemCount: 7,
                    separatorBuilder: (context, index) =>
                        SizedBox(width: s(9)),
                    itemBuilder: (context, index) {
                      final List<String> tabTitles = [
                        'Commission Overview',
                        'Commission History',
                        'Top Products',
                        'Low Stock',
                        'Out of Stock',
                        'Sales Analytics',
                        'Customer Analytics',
                      ];

                      return _buildTab(
                        tabTitles[index],
                        index,
                      );
                    },
                  ),
                ),

                SizedBox(height: v(20)),

                // DAILY WEEKLY MONTHLY BUTTONS
                Row(
                  children: [
                    _buildPeriodButton('Daily', 0),
                    SizedBox(width: s(10)),
                    _buildPeriodButton('Weekly', 1),
                    SizedBox(width: s(10)),
                    _buildPeriodButton('Monthly', 2),
                  ],
                ),

                SizedBox(height: v(14)),

// TOTAL SALES AND TOTAL ORDERS CARDS
                Row(
                  children: [
                    Expanded(
                      child: _buildAnalyticsCard(
                        title: 'Total Sales',
                        value: '₹24,8453',
                        icon: Icons.inventory_2_outlined,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF311DB8),
                            Color(0xFF10007E),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(width: s(10)),

                    Expanded(
                      child: _buildAnalyticsCard(
                        title: 'Total Orders',
                        value: '2484',
                        icon: Icons.shopping_bag_outlined,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFB009F),
                            Color(0xFF7B0144),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: v(16)),

// SALES TREND GRAPH
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    s(15),
                    v(10),
                    s(15),
                    v(10),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(s(10)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: s(7),
                        offset: Offset(0, v(3)),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sales Trend',
                                style: TextStyle(
                                  fontSize: s(16),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: v(5)),
                              Container(
                                width: s(50),
                                height: v(3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF58220),
                                  borderRadius: BorderRadius.circular(s(20)),
                                ),
                              ),
                            ],
                          ),

                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: s(6),
                              vertical: v(3),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5F7E8),
                              borderRadius: BorderRadius.circular(s(10)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.arrow_upward,
                                  size: s(10),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.green.shade700,
                                ),
                                SizedBox(width: s(2)),
                                Text(
                                  '12%',
                                  style: TextStyle(
                                    fontSize: s(9),
                                    fontWeight: FontWeight.w500,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: v(20)),

                      SizedBox(
                        width: double.infinity,
                        height: v(185),
                        child: CustomPaint(
                          painter: SalesTrendPainter(
                            textSize: s(9),
                            lineWidth: s(1.5),
                            pointRadius: s(2.3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: v(20)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // DAILY / WEEKLY / MONTHLY BUTTON
  Widget _buildPeriodButton(String title, int index) {
    final bool isSelected = selectedPeriod == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedPeriod = index;
          });
        },
        child: Container(
          height: v(38),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFED8023),
                Colors.white,
              ],
              stops: [0.08, 0.67],
            )
                : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(s(10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: s(10),
                offset: Offset(0, v(5)),
              ),
            ],
          ),
          padding: EdgeInsets.all(s(1.5)),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(8.5)),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontSize: s(11),
                fontWeight: isSelected
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: isSelected
                    ? const Color(0xFFED8023)
                    : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ),
    );
  }

// ANALYTICS CARD
  Widget _buildAnalyticsCard({
    required String title,
    required String value,
    required IconData icon,
    required Gradient gradient,
  }) {
    return Container(
      height: v(96),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: s(6),
            offset: Offset(0, v(3)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: s(30),
                height: v(30),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(s(5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: s(3),
                      offset: Offset(0, v(2)),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: s(18),
                ),
              ),

              SizedBox(width: s(10)),

              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(10),
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: v(7)),

          Text(
            value,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),

          const Spacer(),

          Row(
            children: [
              Icon(
                Icons.arrow_upward,
                size: s(10),
                color: Colors.green.shade700,
              ),
              SizedBox(width: s(2)),
              Text(
                '12%',
                style: TextStyle(
                  fontSize: s(9),
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: s(10)),
              Text(
                'Last Month',
                style: TextStyle(
                  fontSize: s(9),
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TOP TAB
  Widget _buildTab(String title, int index) {
    final bool isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        if (index == 5) {
          setState(() {
            selectedTab = 5;
          });
          return;
        }

        Widget? page;

        switch (index) {
          case 0:
            page = const CommissionPage();
            break;

          case 1:
            page = const CommissionHistoryPage();
            break;

        // In cases ko tab uncomment karna jab respective pages
        // aur imports project mein available hon.

        // case 3:
        //   page = const LowStockPage();
        //   break;

        // case 4:
        //   page = const OutOfStockPage();
        //   break;

        case 2:
          page = const TopProductsPage();
          break;

        // case 6:
        //   page = const CustomerAnalyticsPage();
        //   break;

          default:
            return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => page!,
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: s(145),
        height: v(41),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(s(9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: s(4),
              offset: Offset(0, v(2)),
            ),
          ],
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontSize: s(11),
            fontWeight:
            isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class SalesTrendPainter extends CustomPainter {
  final double textSize;
  final double lineWidth;
  final double pointRadius;

  SalesTrendPainter({
    required this.textSize,
    required this.lineWidth,
    required this.pointRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const Color orange = Color(0xFFF58220);

    final double left = size.width * 0.095;
    final double right = size.width - 3;
    final double top = 8;
    final double bottom = size.height - 23;

    final double chartWidth = right - left;
    final double chartHeight = bottom - top;

    // Y AXIS LABELS
    final List<String> yLabels = [
      '2.5 L',
      '2 L',
      '1.5 L',
      '1 L',
      '50 k',
      '0',
    ];

    final Paint gridPaint = Paint()
      ..color = const Color(0xFFE8E8E8)
      ..strokeWidth = 0.8;

    final Paint axisPaint = Paint()
      ..color = const Color(0xFFCCCCCC)
      ..strokeWidth = 0.8;

    for (int i = 0; i < 6; i++) {
      final double y = top + (chartHeight / 5) * i;

      canvas.drawLine(
        Offset(left, y),
        Offset(right, y),
        gridPaint,
      );

      _drawText(
        canvas,
        yLabels[i],
        Offset(0, y - textSize * 0.65),
        textSize,
        const Color(0xFF555555),
      );
    }

    // AXIS LINES
    canvas.drawLine(
      Offset(left, top),
      Offset(left, bottom),
      axisPaint,
    );

    // SALES DATA
    final List<double> values = [
      0.0,
      0.5,
      0.8,
      0.75,
      1.5,
      1.7,
      1.48,
      2.1,
    ];

    final List<String> dates = [
      '',
      '01 Apr',
      '02 Apr',
      '03 Apr',
      '04 Apr',
      '05 Apr',
      '06 Apr',
      '07 Apr',
    ];

    final List<Offset> points = [];

    for (int i = 0; i < values.length; i++) {
      final double x =
          left + (chartWidth / (values.length - 1)) * i;

      final double y =
          bottom - (values[i] / 2.5) * chartHeight;

      points.add(Offset(x, y));
    }

    // LINE PATH
    final Path linePath = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    // GRADIENT FILL
    final Path fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, bottom)
      ..lineTo(points.first.dx, bottom)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x33F58220),
          Color(0x00F58220),
        ],
      ).createShader(
        Rect.fromLTRB(left, top, right, bottom),
      );

    canvas.drawPath(fillPath, fillPaint);

    // ORANGE LINE
    final Paint linePaint = Paint()
      ..color = orange
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // DATA POINTS
    final Paint pointPaint = Paint()
      ..color = orange
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(
        point,
        pointRadius,
        pointPaint,
      );
    }

    // X AXIS DATES
    for (int i = 0; i < dates.length; i++) {
      final double x =
          left + (chartWidth / (dates.length - 1)) * i;

      _drawText(
        canvas,
        dates[i],
        Offset(x - 14, bottom + 12),
        textSize,
        const Color(0xFF555555),
        centered: true,
      );
    }

    // ORANGE VALUE TOOLTIP
    final Offset tooltipPoint = points[4];

    final Rect tooltipRect = Rect.fromCenter(
      center: Offset(
        tooltipPoint.dx - 14,
        tooltipPoint.dy - 17,
      ),
      width: 36,
      height: 17,
    );

    final Paint tooltipPaint = Paint()
      ..color = orange;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        tooltipRect,
        const Radius.circular(5),
      ),
      tooltipPaint,
    );

    _drawText(
      canvas,
      '₹2.5L',
      Offset(
        tooltipRect.center.dx,
        tooltipRect.center.dy,
      ),
      textSize + 1,
      Colors.white,
      centered: true,
      bold: true,
    );
  }

  void _drawText(
      Canvas canvas,
      String text,
      Offset position,
      double fontSize,
      Color color, {
        bool centered = false,
        bool bold = false,
      }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight:
          bold ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,
      Offset(
        centered ? position.dx - painter.width / 2 : position.dx,
        centered ? position.dy - painter.height / 2 : position.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant SalesTrendPainter oldDelegate) {
    return oldDelegate.textSize != textSize ||
        oldDelegate.lineWidth != lineWidth ||
        oldDelegate.pointRadius != pointRadius;
  }
}
