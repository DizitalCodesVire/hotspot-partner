import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RefundInformationScreen extends StatelessWidget {
  const RefundInformationScreen({super.key});

  static const Color orangeColor = Color(0xFFFF6D00);
  static const Color backgroundColor = Color(0xFFF2F2F7);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double screenWidth = media.size.width;
    final double screenHeight = media.size.height;

    double s(double value) =>
        value * (screenWidth / 411).clamp(0.85, 1.25);

    double v(double value) =>
        value * (screenHeight / 890).clamp(0.80, 1.20);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: backgroundColor,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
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
                  'Refund Details',
                  style: TextStyle(
                    fontSize: s(16),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),

        body: Container(
          width: double.infinity,
          color: backgroundColor,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              s(15),
              v(13),
              s(15),
              v(20),
            ),
                  child: Column(
                    children: [
                      // PRODUCT + REFUND INFORMATION CARD
                      Container(
                        width: double.infinity,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // PRODUCT DETAILS
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius:
                                  BorderRadius.circular(s(10)),
                                  child: Image.asset(
                                    'assets/images/r&r (8).png',
                                    width: s(80),
                                    height: v(100),
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return Container(
                                        width: s(80),
                                        height: v(107),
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

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Floral Women Kurti',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: s(13),
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),

                                      SizedBox(height: v(8)),

                                      Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text: 'Order Id: ',
                                              style: TextStyle(
                                                fontSize: s(11),
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                            TextSpan(
                                              text: '#HSD1028e6',
                                              style: TextStyle(
                                                fontSize: s(11),
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      SizedBox(height: v(8)),

                                      Wrap(
                                        crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                        spacing: s(7),
                                        children: [
                                          Text(
                                            '₹2,499',
                                            style: TextStyle(
                                              fontSize: s(13),
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black,
                                            ),
                                          ),
                                          Text(
                                            '₹3,499',
                                            style: TextStyle(
                                              fontSize: s(11),
                                              color: Colors.grey,
                                              decoration:
                                              TextDecoration.lineThrough,
                                            ),
                                          ),
                                          Text(
                                            '43% OFF',
                                            style: TextStyle(
                                              fontSize: s(13),
                                              fontWeight: FontWeight.w600,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: v(8)),

                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: s(6),
                                          vertical: v(2),
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0x1AFF0004),
                                          borderRadius:
                                          BorderRadius.circular(s(3)),
                                        ),
                                        child: Text(
                                          'Processing',
                                          style: TextStyle(
                                            fontSize: s(9),
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFFFF0004),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: v(15)),

                            // REFUND INFORMATION HEADING
                            _sectionHeading('Refund Information', s, v),

                            SizedBox(height: v(15)),

                            _detailRow(
                              'Refund Amount',
                              '₹1,999',
                              s,
                              v,
                            ),

                            SizedBox(height: v(15)),

                            _detailRow(
                              'Refund Method',
                              'UPI(Google Pay)',
                              s,
                              v,
                            ),

                            SizedBox(height: v(15)),

                            _detailRow(
                              'Expected Date',
                              '30 Oct 2026',
                              s,
                              v,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: v(10)),

                      // CUSTOMER DETAILS CARD
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          s(10),
                          v(15),
                          s(10),
                          v(15),
                        ),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionHeading('Customer Details', s, v),

                            SizedBox(height: v(15)),

                            Row(
                              children: [
                                ClipOval(
                                  child: Image.asset(
                                    'assets/images/r&r (8).png',
                                    width: s(50),
                                    height: s(50),
                                    alignment: Alignment.topCenter,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return Container(
                                        width: s(50),
                                        height: s(50),
                                        color: const Color(0xFFF1E6E0),
                                        child: Icon(
                                          Icons.person,
                                          color: Colors.grey,
                                          size: s(25),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                SizedBox(width: s(10)),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Priya Sharma',
                                        style: TextStyle(
                                          fontSize: s(13),
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),

                                      SizedBox(height: v(7)),

                                      Text(
                                        '+91 98765 43210',
                                        style: TextStyle(
                                          fontSize: s(12),
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),

                                      SizedBox(height: v(7)),

                                      Text(
                                        '123, Green Park Lucknow - 226001',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: s(12),
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: v(10)),

                      // PAYOUT SCHEDULE CARD
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(s(15)),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionHeading('Payout Schedule', s, v),

                            SizedBox(height: v(15)),

                            _timelineItem(
                              title: 'Return Approved',
                              date: '26 Oct 2026, 11:32 AM',
                              subtitle: 'Refund Initiate',
                              active: true,
                              isLast: false,
                              s: s,
                              v: v,
                            ),

                            _timelineItem(
                              title: 'Return Approved',
                              date: '26 Oct 2026, 11:32 AM',
                              subtitle: 'Refund',
                              active: false,
                              isLast: false,
                              s: s,
                              v: v,
                            ),

                            _timelineItem(
                              title: 'Refund Processing',
                              date: '26 Oct 2026, 11:32 AM',
                              subtitle: 'Expected',
                              active: false,
                              isLast: true,
                              s: s,
                              v: v,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
      ),
    );
  }

  // SECTION HEADING
  Widget _sectionHeading(
      String title,
      double Function(double) s,
      double Function(double) v,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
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
            color: orangeColor,
            borderRadius: BorderRadius.circular(s(20)),
          ),
        ),
      ],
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

  // PAYOUT TIMELINE ITEM
  Widget _timelineItem({
    required String title,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: s(12),
                      fontWeight: FontWeight.w600,
                      color: itemColor,
                    ),
                  ),

                  SizedBox(height: v(7)),

                  Text(
                    date,
                    style: TextStyle(
                      fontSize: s(11),
                      color: Colors.grey.shade500,
                    ),
                  ),

                  SizedBox(height: v(7)),

                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: s(11),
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
