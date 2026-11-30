import 'package:fashion_partner/fashionPartFiles/refundPageScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'returnPageScreen.dart';

class ProductReturnRefundPage extends StatefulWidget {
  const ProductReturnRefundPage({super.key});

  @override
  State<ProductReturnRefundPage> createState() => _ProductReturnRefundPageState();
}

class _ProductReturnRefundPageState extends State<ProductReturnRefundPage> {
  int selectedTab = 0;

  final List<String> tabs = [
    'All (12)',
    'Returns (7)',
    'Refunds (4)',
  ];

  final Color orangeColor = const Color(0xFFED8023);

  // RESPONSIVE MEDIA QUERY
  late double screenWidth;
  late double screenHeight;

  double s(double value) {
    return value * (screenWidth / 411).clamp(0.85, 1.25);
  }

  double v(double value) {
    return value * (screenHeight / 890).clamp(0.80, 1.20);
  }

  // STATISTICS DATA
  final List<Map<String, dynamic>> statistics = [
    {
      'title': 'Total\nReturns',
      'count': '12',
      'icon': Icons.sync,
      'gradient': const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFB009F),
          Color(0xFF7B0144),
        ],
      ),
    },
    {
      'title': 'Refund\nProcessed',
      'count': '12',
      'icon': Icons.currency_rupee,
      'gradient': const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF90CD00),
          Color(0xFF006800),
        ],
      ),
    },
    {
      'title': 'Pending\nAction',
      'count': '12',
      'icon': Icons.access_time,
      'gradient': const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF311DB8),
          Color(0xFF10007E),
        ],
      ),
    },
  ];

  // RETURN REQUEST DATA
  final List<Map<String, String>> returnRequests = [
    {
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'status': 'Pending',
      'date': '10 Oct 2026',
      'time': '09:16 am',
    },
    {
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'status': 'Pending',
      'date': '10 Oct 2026',
      'time': '09:16 am',
    },
    {
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'status': 'Pending',
      'date': '10 Oct 2026',
      'time': '09:16 am',
    },
    {
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'status': 'Pending',
      'date': '10 Oct 2026',
      'time': '09:16 am',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    screenWidth = mediaQuery.size.width;
    screenHeight = mediaQuery.size.height;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F8),
      appBar: AppBar(
        toolbarHeight: v(56),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.25),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leading: const BackButton(
          color: Colors.black,
        ),
        title: Text(
          'Product return & refunds',
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            s(15),
            v(18),
            s(15),
            v(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADING SECTION
              Text(
                'Return & Refunds',
                style: TextStyle(
                  fontSize: s(18),
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              Text(
                'Manage return requests and refund status',
                style: TextStyle(
                  fontSize: s(14),
                  color: Colors.black54,
                ),
              ),

              SizedBox(height: v(5)),

              Container(
                height: v(3),
                width: s(50),
                decoration: BoxDecoration(
                  color: const Color(0xFFED8023),
                  borderRadius: BorderRadius.circular(s(20)),
                ),
              ),

              SizedBox(height: v(20)),

              // TABS SECTION
              Row(
                children: List.generate(tabs.length, (index) {
                  bool isSelected = selectedTab == index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (index == 1) {
                          // RETURNS (7)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ReturnRefundPage(),
                            ),
                          );
                        } else if (index == 2) {
                          // REFUNDS (4)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RefundPageScreen(),
                            ),
                          );
                        } else {
                          // ALL (12)
                          setState(() {
                            selectedTab = index;
                          });
                        }
                      },
                      child: Container(
                        height: v(42),
                        margin: EdgeInsets.symmetric(
                          horizontal: s(4),
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.black
                              : Colors.white,
                          borderRadius: BorderRadius.circular(s(10)),
                          border: Border.all(
                            color: isSelected
                                ? Colors.black
                                : const Color(0xFFE8E8E8),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.09),
                              blurRadius: s(7),
                              offset: Offset(0, v(3)),
                            ),
                          ],
                        ),
                        child: Text(
                          tabs[index],
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: s(13),
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : Colors.black54,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              SizedBox(height: v(25)),

              // STATISTICS CARDS
              Row(
                children: statistics.map((item) {
                  return Expanded(
                    child: Container(
                      height: v(140),
                      margin: EdgeInsets.symmetric(
                        horizontal: s(3),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: v(12),
                        horizontal: s(4),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAE7D4),
                        borderRadius: BorderRadius.circular(s(10)),
                        border: Border.all(
                          color: const Color(0xFFD7D3BA),
                          width: s(1),
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            blurRadius: s(7),
                            offset: Offset(0, v(4)),
                          ),
                        ],
                      ),

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          // ICON
                          Transform.translate(
                            offset: Offset(0, v(-10)),

                            child: Container(
                              height: v(33),
                              width: s(33),

                              decoration: BoxDecoration(
                                gradient: item['gradient'],

                                borderRadius:
                                BorderRadius.circular(s(5)),

                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.20),
                                    blurRadius: s(7),
                                    offset: Offset(0, v(3)),
                                  ),
                                ],
                              ),

                              child: Icon(
                                item['icon'],
                                color: Colors.white,
                                size: s(20),
                              ),
                            ),
                          ),

                          // TITLE
                          Text(
                            item['title'],
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontSize: s(12),
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                              height: 1.1,
                            ),
                          ),

                          SizedBox(height: v(8)),

                          // COUNT
                          Text(
                            item['count'],
                            style: TextStyle(
                              fontSize: s(22),
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              height: 1.1,
                            ),
                          ),

                          SizedBox(height: v(8)),

                          // BOTTOM TEXT
                          Text(
                            '+2 vs last 7 days',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: s(10),
                              color: Colors.black87,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: v(25)),

              // RECENT RETURN REQUEST HEADING
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Text(
                    'Recent Return Request',
                    style: TextStyle(
                      fontSize: s(17),
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  Text(
                    'View All',
                    style: TextStyle(
                      fontSize: s(13),
                      fontWeight: FontWeight.w600,
                      color: orangeColor,
                    ),
                  ),
                ],
              ),

              SizedBox(height: v(1)),

              Container(
                height: v(3),
                width: s(50),
                decoration: BoxDecoration(
                  color: const Color(0xFFED8023),
                  borderRadius: BorderRadius.circular(s(20)),
                ),
              ),

              SizedBox(height: v(15)),

              // RETURN REQUEST LIST
              ...returnRequests.map((request) {
                return _buildReturnCard(request);
              }),
            ],
          ),
        ),
      ),
    );
  }

  // RETURN REQUEST CARD
  Widget _buildReturnCard(Map<String, String> request) {
    return GestureDetector(
      onTap: () {
        // Navigator
      },
      child: Container(
        margin: EdgeInsets.only(bottom: v(15)),
        padding: EdgeInsets.all(s(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          border: Border.all(
            color: const Color(0xFFECECF0),
            width: s(0.8),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: s(9),
              offset: Offset(0, v(4)),
            ),
          ],
        ),
        child: Row(
          children: [
            // PRODUCT IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(s(10)),
              child: Image.asset(
                'assets/images/r&r (5).png',
                height: v(70),
                width: s(70),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),

            SizedBox(width: s(10)),

            // PRODUCT DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request['name']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: s(13),
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  SizedBox(height: v(8)),

                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: s(12),
                        color: Colors.black54,
                      ),
                      children: [
                        const TextSpan(text: 'Order Id: '),
                        TextSpan(
                          text: request['orderId'],
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: v(8)),

                  Text(
                    'Return Requested',
                    style: TextStyle(
                      fontSize: s(12),
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: s(5)),

            // STATUS TAG AND DATE
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: s(6),
                    vertical: v(3),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5E5),
                    borderRadius: BorderRadius.circular(s(5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.10),
                        blurRadius: s(4),
                        offset: Offset(0, v(2)),
                      ),
                    ],
                  ),
                  child: Text(
                    request['status']!,
                    style: TextStyle(
                      fontSize: s(10.5),
                      color: const Color(0xFFFF5252),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                SizedBox(height: v(25)),

                Text(
                  '${request['date']}\n${request['time']}',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: s(10),
                    height: 1.3,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
