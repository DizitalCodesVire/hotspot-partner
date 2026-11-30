import 'package:fashion_partner/fashionPartFiles/commissionHistory.dart';
import 'package:fashion_partner/fashionPartFiles/salesAnalytics.dart';
import 'package:fashion_partner/fashionPartFiles/topProducts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CommissionPage extends StatefulWidget {
  const CommissionPage({super.key});

  @override
  State<CommissionPage> createState() => _CommissionPageState();
}

class _CommissionPageState extends State<CommissionPage> {
  int selectedTab = 0;

  late double screenWidth;
  late double screenHeight;

  double s(double value) =>
      value * (screenWidth / 360).clamp(0.85, 1.20);

  double v(double value) =>
      value * (screenHeight / 800).clamp(0.85, 1.20);

  final List<Map<String, dynamic>> commissionData = [
    {
      'title': 'Fashion',
      'percentage': '60%',
      'amount': '₹23,549',
      'icon': Icons.checkroom,
      'colors': [
        const Color(0xFFFB009F),
        const Color(0xFF7B0144),
      ],
    },
    {
      'title': 'Accessories',
      'percentage': '60%',
      'amount': '₹23,549',
      'icon': Icons.watch,
      'colors': [
        const Color(0xFF2600FB),
        const Color(0xFF01077B),
      ],
    },
    {
      'title': 'Foot Wear',
      'percentage': '60%',
      'amount': '₹23,549',
      'icon': Icons.snowshoeing,
      'colors': [
        const Color(0xFF22CB00),
        const Color(0xFF017B01),
      ],
    },
    {
      'title': 'Home & Living',
      'percentage': '60%',
      'amount': '₹23,549',
      'icon': Icons.chair_alt,
      'colors': [
        const Color(0xFFFB0004),
        const Color(0xFF7B0103),
      ],
    },
    {
      'title': 'Other',
      'percentage': '60%',
      'amount': '₹23,549',
      'icon': Icons.category,
      'colors': [
        const Color(0xFFFBD500),
        const Color(0xFF7B6901),
      ],
    },
  ];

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

                // TOTAL COMMISSION CARD
                _buildTotalCommissionCard(),

                SizedBox(height: v(15)),

                // COMMISSION BREAKDOWN CARD
                _buildCommissionBreakdown(),

                SizedBox(height: v(15)),

                // REQUEST PAYOUT BUTTON
                _buildPayoutButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TOP TAB
  Widget _buildTab(String title, int index) {
    final bool isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        if (index == 0) {
          setState(() {
            selectedTab = 0;
          });
          return;
        }

        late Widget page;

        switch (index) {
          case 1:
            page = const CommissionHistoryPage();
            break;

          case 2:
            page = const TopProductsPage();
            break;

          case 3:
            // page = const LowStockPage();
            break;

          case 4:
            // page = const OutOfStockPage();
            break;

          case 5:
            page = const SalesAnalyticsPage();
            break;

          case 6:
            // page = const CustomerAnalyticsPage();
            break;

          default:
            return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => page,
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
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontSize: s(11),
            fontWeight: isSelected
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // TOTAL COMMISSION CARD
  Widget _buildTotalCommissionCard() {
    return Container(
      width: double.infinity,
      height: v(118),
      padding: EdgeInsets.all(s(15)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFE3DED0),
            Color(0xFFFDFDFD),
          ],
          stops: [0.0, 1.0],
        ),
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(
          color: Colors.white,
          width: s(2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(0.10),
            blurRadius: s(10),
            offset: Offset(0, v(5)),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          // LEFT CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Commission',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                Text(
                  '₹ 37,812',
                  style: TextStyle(
                    fontSize: s(25),
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                Row(
                  children: [
                    Icon(
                      Icons.arrow_upward,
                      color: const Color(0xFF079A20),
                      size: s(20),
                    ),
                    SizedBox(width: s(2)),
                    Text(
                      '12%',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF079A20),
                      ),
                    ),
                    SizedBox(width: s(10)),
                    Text(
                      'Last Month',
                      style: TextStyle(
                        fontSize: s(13),
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: s(10)),

          // RUPEE BAG BOX
          Container(
            width: s(69),
            height: s(69),
            padding: EdgeInsets.all(s(2)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s(15)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFED8023),
                  Color(0x00ED8023),
                  Color(0x66ED8023),
                ],
                stops: [0.0649, 0.4939, 0.9277],
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x33ED8023),
                borderRadius: BorderRadius.circular(s(13)),
              ),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag,
                      size: s(35),
                      color: const Color(0xFFED8023),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: v(4)),
                      child: Icon(
                        Icons.currency_rupee,
                        size: s(17),
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // COMMISSION BREAKDOWN CARD
  Widget _buildCommissionBreakdown() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        s(15),
        v(12),
        s(15),
        v(11),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: s(9),
            offset: Offset(0, v(4)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            'Commission Breakdown',
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF222222),
            ),
          ),

          SizedBox(height: v(5)),

          Container(
            width: s(50),
            height: v(3),
            decoration: BoxDecoration(
              color: const Color(0xFFED8023),
              borderRadius: BorderRadius.circular(s(20)),
            ),
          ),

          SizedBox(height: v(10)),

          ...List.generate(
            commissionData.length,
                (index) => _buildCommissionRow(
              commissionData[index],
            ),
          ),
        ],
      ),
    );
  }

  // BREAKDOWN ROW
  Widget _buildCommissionRow(Map<String, dynamic> item) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(6)),
      child: Row(
        children: [

          // GRADIENT ICON BOX
          Container(
            width: s(25),
            height: s(25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: item['colors'],
              ),
              borderRadius: BorderRadius.circular(s(10)),
            ),
            child: Icon(
              item['icon'],
              size: s(15),
              color: Colors.white,
            ),
          ),

          SizedBox(width: s(10)),

          // CATEGORY NAME
          Expanded(
            flex: 5,
            child: Text(
              item['title'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: s(12),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF222222),
              ),
            ),
          ),

          // PERCENTAGE
          Expanded(
            flex: 2,
            child: Text(
              item['percentage'],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: s(12),
                color: const Color(0xFF888888),
              ),
            ),
          ),

          // AMOUNT
          Expanded(
            flex: 3,
            child: Text(
              item['amount'],
              textAlign: TextAlign.end,
              maxLines: 1,
              style: TextStyle(
                fontSize: s(12),
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // REQUEST PAYOUT BUTTON
  Widget _buildPayoutButton() {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payout request submitted'),
            backgroundColor: Color(0xFFED8023),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: v(45),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          border: Border.all(
            color: const Color(0xFFED8023),
            width: s(1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: s(5),
              offset: Offset(0, v(5)),
            ),
          ],
        ),
        child: Text(
          'Request Payout',
          style: TextStyle(
            fontSize: s(14),
            fontWeight: FontWeight.w700,
            color: const Color(0xFFED8023),
          ),
        ),
      ),
    );
  }
}
