import 'package:fashion_partner/fashionPartFiles/commissionOverview.dart';
import 'package:fashion_partner/fashionPartFiles/salesAnalytics.dart';
import 'package:fashion_partner/fashionPartFiles/topProducts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CommissionHistoryPage extends StatefulWidget {
  const CommissionHistoryPage({super.key});

  @override
  State<CommissionHistoryPage> createState() => _CommissionHistoryPageState();
}

class _CommissionHistoryPageState extends State<CommissionHistoryPage> {

  static const Color orangeColor = Color(0xFFFF6D00);
  int selectedTab = 1;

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

                // TOTAL COMMISSION CARD
                _buildTotalCommissionCard(),

                SizedBox(height: v(15)),

                // BUILD PAYOUT DETAILS
                _buildPayoutDetail(),

                SizedBox(height: v(15)),

                // PAYOUT SCHEDULE
                _buildPayoutSchedule(),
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
        if (index == 1) {
          setState(() {
            selectedTab = 1;
          });
          return;
        }

        late Widget page;

        switch (index) {
          case 0:
            page = const CommissionPage();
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
      height: v(133),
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
                  'Pending Amount',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                Text(
                  '₹ 7,812',
                  style: TextStyle(
                    fontSize: s(25),
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                Text("Will be credited within 2 or 3\nbusiness days",
                style: TextStyle(
                  fontSize: s(13),
                  fontWeight: FontWeight.w500,
                ),),
              ],
            ),
          ),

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

  // REFUND DETAIL ROW
  Widget _detailRow(
      String title,
      String value,
      double Function(double) s,
      double Function(double) v,
      ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: s(12),
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: s(12),
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }

  // BUILD PAYOUT DETAILS
  Widget _buildPayoutDetail() {
    return Container(
      width: double.infinity,
      height: v(176),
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
            'Payout Details',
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

          SizedBox(height: v(15)),

          _detailRow(
            'Total Commission',
            '₹23,549',
            s,
            v,
          ),

          SizedBox(height: v(15)),

          _detailRow(
            'Already Paid',
            '₹23,549',
            s,
            v,
          ),

          SizedBox(height: v(15)),

          _detailRow(
            'Pending Amounts',
            '₹23,549',
            s,
            v,
          ),
        ],
      ),
    );
  }

  // BUILD PAYOUT SCHEDULE
Widget _buildPayoutSchedule() {
    return Container(
      width: double.infinity,
      height: v(160),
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
        'Payout Schedule',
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

          SizedBox(height: v(15)),

          _timelineItem(
            date: '25 Apr 2026',
            subtitle: 'Payment Processed',
            active: true,
            isLast: false,
            s: s,
            v: v,
          ),

          _timelineItem(
            date: '25 Apr 2026',
            subtitle: 'Expected Credit',
            active: true,
            isLast: false,
            s: s,
            v: v,
          ),

          _timelineItem(
            date: '25 Apr 2026',
            subtitle: 'Payment Processed',
            active: true,
            isLast: true,
            s: s,
            v: v,
          ),
      ],
    ),
    );
}

  Widget _timelineItem({
    required String date,
    required String subtitle,
    required bool active,
    required bool isLast,
    required double Function(double) s,
    required double Function(double) v,
  }) {
    final Color itemColor =
    active ? Colors.black : Colors.grey.shade400;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: s(22),
            child: Column(
              children: [
                Container(
                  width: s(10),
                  height: s(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? orangeColor
                        : Colors.grey.shade300,
                  ),
                ),

                if (!isLast)
                  Expanded(
                    child: Container(
                      width: s(2),
                      color: active
                          ? orangeColor
                          : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(width: s(8)),

          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: v(12)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    date,
                    style: TextStyle(
                      fontSize: s(12),
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(width: s(38)),

                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: s(12),
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
