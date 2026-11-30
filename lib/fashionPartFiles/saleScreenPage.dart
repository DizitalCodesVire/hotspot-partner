import 'package:fashion_partner/fashionPartFiles/commissionOverview.dart';
import 'package:fashion_partner/fashionPartFiles/orderDetailScreen.dart';
import 'package:flutter/material.dart';
import 'saleOrderScreen.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color bgColor = const Color(0xFFF2F2F7);

  // ---------- MediaQuery Responsive Helpers ----------
  double get screenWidth => MediaQuery.of(context).size.width;

  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25).toDouble();

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20).toDouble();

  final List<double> greenValues = [
    65, 78, 80, 80, 95, 95, 100
  ];

  final List<double> pinkValues = [
    48, 58, 63, 63, 78, 78, 83
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: const Color(0xFF333333),
            size: s(24),
          ),
        ),
        title: Text(
          "Sales",
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF333333),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(s(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ---------- Dashboard Heading ----------
            Text(
              "Dashboard",
              style: TextStyle(
                fontSize: s(17),
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),

            SizedBox(height: v(5)),

            Text(
              "Track your Sales, Orders and earnings",
              style: TextStyle(
                fontSize: s(14),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF777777),
              ),
            ),

            SizedBox(height: v(5)),

            SizedBox(
              width: s(50),
              child: Divider(
                height: v(3),
                thickness: v(3),
                color: orange,
              ),
            ),

            SizedBox(height: v(25)),

            // ---------- Dashboard Cards ----------
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: s(10),
              mainAxisSpacing: v(9),
              childAspectRatio: 1.55,

              children: [

                salesCard(
                  title: "Total Sales",
                  amount: "₹248453",
                  icon: Icons.inventory_2_outlined,
                  color: const Color(0xFF3215B8),
                  lastMonth: "Last Month",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SaleOrderScreen(),
                      ),
                    );
                  },
                ),

                salesCard(
                  title: "Total Orders",
                  amount: "2484",
                  icon: Icons.shopping_bag_outlined,
                  color: const Color(0xFFE90091),
                  lastMonth: "Last Month",
                  onTap: () {
                    // Navigator
                  },
                ),

                salesCard(
                  title: "Your Commission",
                  amount: "₹248453",
                  icon: Icons.inventory_2_outlined,
                  color: const Color(0xFF65B900),
                  lastMonth: "Last Month",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CommissionPage(),
                      ),
                    );
                  },
                ),

                salesCard(
                  title: "Pending Pay Out",
                  amount: "₹248453",
                  icon: Icons.account_balance_wallet_outlined,
                  color: const Color(0xFFD6D900),
                  lastMonth: "Will be credited soon",
                ),
              ],
            ),

            SizedBox(height: v(5)),

            // ---------- Sales Overview ----------
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(s(10)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: s(8),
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

                      Text(
                        "Sales Overview",
                        style: TextStyle(
                          fontSize: s(16),
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          Text(
                            "₹248453",
                            style: TextStyle(
                              fontSize: s(15),
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          SizedBox(width: s(10)),

                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: s(6),
                              vertical: v(3),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F8E8),
                              borderRadius: BorderRadius.circular(s(10)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_upward,
                                  size: s(15),
                                  color: Colors.green,
                                ),
                                Text(
                                  "12%",
                                  style: TextStyle(
                                    fontSize: s(15),
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: v(5)),

                  SizedBox(
                    width: s(50),
                    child: Divider(
                      height: v(3),
                      thickness: v(3),
                      color: orange,
                    ),
                  ),

                  SizedBox(height: v(25)),

                  salesChart(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Sales Card Widget ----------
  Widget salesCard({
    required String title,
    required String amount,
    required IconData icon,
    required Color color,
    required String lastMonth,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(s(12)),
      child: Container(
        padding: EdgeInsets.all(s(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: s(7),
              offset: Offset(0, v(2)),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            // Icon and Title
            Row(
              children: [
                Container(
                  height: s(30),
                  width: s(30),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(s(5)),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.40),
                        blurRadius: s(6),
                        offset: Offset(0, v(3)),
                      ),
                    ],
                  ),

                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: s(20),
                  ),
                ),

                SizedBox(width: s(10)),

                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),

            // Amount
            Text(
              amount,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: s(17),
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),

            // Percentage and Last Month
            Row(
              children: [
                Icon(
                  Icons.arrow_upward,
                  color: Colors.green,
                  size: s(14),
                ),

                Text(
                  "12%",
                  style: TextStyle(
                    fontSize: s(14),
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(width: s(10)),

                Expanded(
                  child: Text(
                    lastMonth,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: s(12),
                      color: const Color(0xFF888888),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Sales Chart Widget ----------
  Widget salesChart() {
    return Column(
      children: [

        SizedBox(
          height: v(156),
          child: Row(
            children: [

              // Left Side Labels
              SizedBox(
                width: s(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "2.5 L",
                      style: TextStyle(
                        fontSize: s(11),
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "2 L",
                      style: TextStyle(
                        fontSize: s(11),
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "1.5 L",
                      style: TextStyle(
                        fontSize: s(11),
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "1 L",
                      style: TextStyle(
                        fontSize: s(11),
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "50 k",
                      style: TextStyle(
                        fontSize: s(11),
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "0",
                      style: TextStyle(
                        fontSize: s(11),
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: s(5)),

              // Bar Graph
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [

                          // Horizontal Lines
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              6,
                                  (index) => Container(
                                height: v(1),
                                color: const Color(0xFFEAEAEA),
                              ),
                            ),
                          ),

                          // Bars
                          Positioned.fill(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: s(2),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: List.generate(
                                  greenValues.length,
                                      (index) {
                                    return Expanded(
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                        children: [

                                          // Green Bar
                                          Container(
                                            width: s(8),
                                            height: v(greenValues[index]),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Color(0xFF90CD00),
                                                  Color(0xFF006800),
                                                ],
                                              ),
                                              borderRadius:
                                              BorderRadius.vertical(
                                                top: Radius.circular(s(5)),
                                              ),
                                            ),
                                          ),

                                          SizedBox(width: s(5)),

                                          // Pink Bar
                                          Container(
                                            width: s(8),
                                            height: v(pinkValues[index]),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Color(0xFFFB009F),
                                                  Color(0xFF7B0144),
                                                ],
                                              ),
                                              borderRadius:
                                              BorderRadius.vertical(
                                                top: Radius.circular(s(5)),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: v(5)),

        // ---------- Bottom Labels ----------
        Row(
          children: List.generate(
            7,
                (index) => Expanded(
              child: Center(
                child: Text(
                  "01 Apr",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(11),
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF555555),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
