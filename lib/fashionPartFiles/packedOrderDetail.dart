import 'package:fashion_partner/fashionPartFiles/shippedOrderManager.dart';
import 'package:flutter/material.dart';

class PackedOrderDetailScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  const PackedOrderDetailScreen({super.key, this.order = const {}});

  @override
  State<PackedOrderDetailScreen> createState() => _PackedOrderDetailScreenState();
}

class _PackedOrderDetailScreenState extends State<PackedOrderDetailScreen> {
  final TextEditingController otpController = TextEditingController();

  static const Color orange = Color(0xFFF58220);
  static const Color pageBg = Color(0xFFF5F5F7);
  static const Color borderColor = Color(0xFFEAEAEA);
  static const Color green = Color(0xFF16852D);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  // RESPONSIVE WIDTH
  double s(double value) {
    return (value * (screenWidth / 393))
        .clamp(value * 0.80, value * 1.25)
        .toDouble();
  }

  // RESPONSIVE HEIGHT
  double v(double value) {
    return (value * (screenHeight / 852))
        .clamp(value * 0.80, value * 1.20)
        .toDouble();
  }

  // RESPONSIVE TEXT
  double t(double value) {
    return (value * (screenWidth / 393))
        .clamp(value * 0.85, value * 1.15)
        .toDouble();
  }

  final List<Map<String, dynamic>> orderItems = [
    {
      'name': 'Women Solid Kurti',
      'size': 'M',
      'qty': '1',
      'price': '₹2,499',
      'image': 'assets/images/girl1.png',
    },
    {
      'name': 'Women Casual Shoes',
      'size': 'M',
      'qty': '1',
      'price': '₹2,499',
      'image': 'assets/images/shoes.png',
    },
    {
      'name': 'Women Solid Kurti',
      'size': 'M',
      'qty': '1',
      'price': '₹2,499',
      'image': 'assets/images/girl2.png',
    },
  ];

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  // COMMON CARD
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(15)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: s(7),
            offset: Offset(0, v(2)),
          ),
        ],
      ),
      child: child,
    );
  }

  // SECTION TITLE + ORANGE DIVIDER
  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: t(16),
            fontWeight: FontWeight.w700,
            color: Colors.black,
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
      ],
    );
  }

  // SMALL LABEL AND VALUE
  Widget _buildSummaryRow(
      String title,
      String value, {
        Color? valueColor,
        bool isBold = false,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(5)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: t(14),
              color: valueColor ?? Colors.black87,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: t(14),
              color: valueColor ?? Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // DELIVERY PARTNER CARD
  Widget _buildDeliveryPartnerCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Delivery Partner Details'),

          SizedBox(height: v(10)),

          Row(
            children: [
              Text(
                'Order Status',
                style: TextStyle(
                  fontSize: t(14),
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(width: s(5)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(13),
                  vertical: v(3),
                ),
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(s(6)),
                ),
                child: Text(
                  'Packed',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: t(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const Spacer(),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(13),
                  vertical: v(5),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E8),
                  border: Border.all(color: orange),
                  borderRadius: BorderRadius.circular(s(5)),
                ),
                child: Column(
                  children: [
                    Text(
                      '74 x x',
                      style: TextStyle(
                        fontSize: t(18),
                        fontWeight: FontWeight.w800,
                        letterSpacing: s(2),
                      ),
                    ),
                    Text(
                      'Pickup OTP',
                      style: TextStyle(fontSize: t(12)),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: v(10)),

          Row(
            children: [
              CircleAvatar(
                radius: s(20),
                backgroundColor: Colors.grey.shade200,
                backgroundImage: const AssetImage(
                  'assets/images/boy.png',
                ),
              ),

              SizedBox(width: s(10)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery Partner Name',
                      style: TextStyle(
                        fontSize: t(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: v(5)),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: s(15),
                          color: Colors.amber,
                        ),
                        SizedBox(width: s(5)),
                        Text(
                          '4.3',
                          style: TextStyle(fontSize: t(14)),
                        ),
                        SizedBox(width: s(10)),
                        Text(
                          '(987 orders)',
                          style: TextStyle(
                            fontSize: t(12),
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              _buildContactButton(Icons.call_outlined, 'Call'),
              SizedBox(width: s(20)),
              _buildContactButton(Icons.chat_bubble_outline, 'Chat'),
            ],
          ),

          SizedBox(height: v(10)),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: v(42),
                  child: TextField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    style: TextStyle(fontSize: t(14)),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'Input Customer OTP',
                      hintStyle: TextStyle(fontSize: t(14)),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: s(10),
                        vertical: v(8),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(s(10)),
                        borderSide: const BorderSide(color: orange),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(s(10)),
                        borderSide: const BorderSide(color: orange),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(s(10)),
                        borderSide: const BorderSide(
                          color: orange,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: s(10)),

              SizedBox(
                height: v(42),
                child: ElevatedButton(
                  onPressed: () {
                    if (otpController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter customer OTP'),
                        ),
                      );
                      return;
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: EdgeInsets.symmetric(horizontal: s(20)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(s(10)),
                    ),
                  ),
                  child: Text(
                    'SUBMIT',
                    style: TextStyle(
                      fontSize: t(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CALL AND CHAT BUTTONS
  Widget _buildContactButton(IconData icon, String title) {
    return InkWell(
      onTap: () {},
      child: Column(
        children: [
          Icon(icon, size: s(22)),
          SizedBox(height: v(5)),
          Text(
            title,
            style: TextStyle(fontSize: t(12)),
          ),
        ],
      ),
    );
  }

  // ORDER INFORMATION + CUSTOMER DETAILS
  Widget _buildCustomerCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#HSD1028e6',
                      style: TextStyle(
                        fontSize: t(17),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: v(10)),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Order Date:  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: s(14),
                              height: 1,
                              letterSpacing: 0,
                              color: Colors.black,
                            ),
                          ),
                          TextSpan(
                            text: '10 Oct 2026, 09:16 am',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: s(14),
                              height: 1,
                              letterSpacing: 0,
                              color: const Color(0x99000000),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),

              Container(
                padding: EdgeInsets.all(s(8)),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E9),
                  borderRadius: BorderRadius.circular(s(10)),
                ),
                child: Column(
                  children: [
                    Text(
                      '₹2,499',
                      style: TextStyle(
                        fontSize: t(17),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '3 Items',
                      style: TextStyle(
                        fontSize: t(14),
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: v(10)),

          Row(
            children: [
              Container(
                width: s(159),
                height: v(25),
                padding: EdgeInsets.symmetric(
                  horizontal: s(10),
                  vertical: v(5),
                ),
                decoration: BoxDecoration(
                  color: const Color(0x262D74FF), // #2D74FF26
                  borderRadius: BorderRadius.circular(s(8)),
                ),
                child: Center(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Payment:  ',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: s(12),
                            height: 1,
                            letterSpacing: 0,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: 'Online (UPI)',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: s(12),
                            height: 1,
                            letterSpacing: 0,
                            color: const Color(0x99000000),
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: v(15)),
          Divider(color: borderColor, height: v(1)),
          SizedBox(height: v(15)),

          _buildSectionTitle('Customer Details'),

          SizedBox(height: v(10)),

          Row(
            children: [
              CircleAvatar(
                radius: s(25),
                backgroundColor: Colors.grey.shade200,
                backgroundImage: const AssetImage(
                  'assets/images/girl4.png',
                ),
              ),

              SizedBox(width: s(10)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Priya Sharma',
                      style: TextStyle(
                        fontSize: t(14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: v(5)),
                    Text(
                      '+91 98765 43210',
                      style: TextStyle(
                        fontSize: t(12),
                        color: Colors.grey.shade700,
                      ),
                    ),
                    SizedBox(height: v(5)),
                    Text(
                      '123, Green Park Lucknow - 226001',
                      style: TextStyle(
                        fontSize: t(12),
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ORDER ITEMS
  Widget _buildOrderItemsCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Order Items'),

          SizedBox(height: v(10)),

          ...List.generate(orderItems.length, (index) {
            final item = orderItems[index];

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: v(9)),
                  child: Row(
                    children: [
                      Container(
                        width: s(50),
                        height: s(60),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5E9E3),
                          borderRadius: BorderRadius.circular(s(8)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          item['image'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.shopping_bag_outlined,
                              size: s(28),
                              color: orange,
                            );
                          },
                        ),
                      ),

                      SizedBox(width: s(10)),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: t(14),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: v(5)),
                            Text(
                              'Size: ${item['size']}  •  Qty: ${item['qty']}',
                              style: TextStyle(
                                fontSize: t(14),
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: s(5)),

                      Text(
                        item['price'],
                        style: TextStyle(
                          fontSize: t(15),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                if (index != orderItems.length - 1)
                  Divider(
                    color: borderColor,
                    height: v(1),
                    thickness: v(1),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ORDER SUMMARY
  Widget _buildOrderSummaryCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Order Summary'),

          SizedBox(height: v(10)),

          _buildSummaryRow('Sub Total', '₹299'),
          _buildSummaryRow('Shipping', '₹299'),
          _buildSummaryRow(
            'Discount',
            '50%',
            valueColor: green,
          ),
          _buildSummaryRow('GST', '₹180'),

          SizedBox(height: v(5)),

          Container(
            padding: EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE4F3E6),
              borderRadius: BorderRadius.circular(s(10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: t(14),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '₹299',
                  style: TextStyle(
                    fontSize: t(14),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          'Order Details',
          style: TextStyle(
            fontSize: t(16),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: s(10)),
            child: Center(
              child: Material(
                color: const Color(0xFFED8023),
                borderRadius: BorderRadius.circular(s(10)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(s(10)),
                  onTap: () {
                    // TODO: support page / call
                  },
                  child: Container(
                    width: s(91),
                    height: v(26),
                    padding: EdgeInsets.symmetric(horizontal: s(10), vertical: v(5)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.headset_mic_outlined,
                            size: s(14),
                            color: Colors.white,
                          ),
                          SizedBox(width: s(5)), // gap: 5
                          Text(
                            'Support',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: s(12),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          s(10),
          v(10),
          s(10),
          v(15),
        ),
        child: Column(
          children: [
            _buildDeliveryPartnerCard(),

            SizedBox(height: v(15)),

            _buildCustomerCard(),

            SizedBox(height: v(15)),

            _buildOrderItemsCard(),

            SizedBox(height: v(15)),

            _buildOrderSummaryCard(),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: pageBg,
          padding: EdgeInsets.fromLTRB(
            s(10),
            v(8),
            s(10),
            v(12),
          ),
          child: SizedBox(
            width: double.infinity,
            height: v(45),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ShippedOrderManageScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(s(10)),
                ),
              ),
              child: Text(
                'DISPATCH',
                style: TextStyle(
                  fontSize: t(14),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
