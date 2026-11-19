
import 'package:flutter/material.dart';

const Color kOrange = Color(0xFFF58220);
const Color kGreen = Color(0xFF1B7F1B);
const Color kBg = Color(0xFFF5F5F5);

class OrderItem {
  final String name, sku, category, image;
  final int qty;
  final int price, oldPrice;
  final String off;

  const OrderItem({
    required this.name,
    required this.sku,
    required this.category,
    required this.qty,
    required this.price,
    required this.oldPrice,
    required this.off,
    required this.image,
  });
}

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25).toDouble();

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20).toDouble();

  // STATE VARIABLES
  bool isLoading = false;
  int selectedButton = 0;

  List<OrderItem> items = const [
    OrderItem(
      name: 'Women Floral Dress',
      sku: 'MD-206',
      category: "Men's Wear",
      qty: 1,
      price: 1499,
      oldPrice: 2999,
      off: '50% off',
      image:
      'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=200',
    ),
    OrderItem(
      name: 'Women Floral Dress',
      sku: 'MD-206',
      category: "Men's Wear",
      qty: 1,
      price: 1499,
      oldPrice: 2999,
      off: '50% off',
      image:
      'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=200',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // _fetchOrderDetails();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,

      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: v(56),
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black87,
            size: s(24),
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Order Details',
          style: TextStyle(
            fontSize: s(16),
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  s(15),
                  v(4),
                  s(14),
                  v(15),
                ),

                child: Container(
                  padding: EdgeInsets.all(s(10)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(s(10)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: s(8),
                        offset: Offset(0, v(2)),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOrderHeader(),

                      SizedBox(height: v(10)),

                      DashedDivider(
                        dashWidth: s(4),
                        dashGap: s(3),
                      ),

                      SizedBox(height: v(10)),

                      _buildCustomerRow(),

                      SizedBox(height: v(10)),

                      DashedDivider(
                        dashWidth: s(4),
                        dashGap: s(3),
                      ),

                      SizedBox(height: v(15)),

                      _buildSectionTitle('Order Items (${items.length})'),

                      SizedBox(height: v(15)),

                      ...items.map((e) => _buildItemCard(e)),

                      SizedBox(height: v(10)),

                      _buildSectionTitle('Price Summery'),

                      SizedBox(height: v(15)),

                      _buildPriceRow('Sub Total', '₹299'),

                      _buildPriceRow('Shipping', '₹299'),

                      _buildPriceRow(
                        'Discount',
                        '50%',
                        color: kGreen,
                      ),

                      _buildPriceRow('GST', '₹180'),

                      SizedBox(height: v(15)),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: s(8),
                          vertical: v(8),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F3E3),
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Amount',
                              style: TextStyle(
                                fontSize: s(14),
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            Text(
                              '₹299',
                              style: TextStyle(
                                fontSize: s(14),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: v(15)),

                      Center(
                        child: GestureDetector(
                          onTap: () {},
                          child: Text(
                            'View Invoice',
                            style: TextStyle(
                              fontSize: s(12),
                              color: kOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: v(10)),
                    ],
                  ),
                ),
              ),
            ),

            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  // ORDER HEADER
  Widget _buildOrderHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '#HSF12456',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: v(5)),

              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: s(6),
                children: [
                  Text(
                    '12 Apr 2026',
                    style: TextStyle(
                      fontSize: s(14),
                      color: Colors.grey,
                    ),
                  ),

                  Container(
                    width: s(6),
                    height: v(6),
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),

                  Text(
                    '11:36 am',
                    style: TextStyle(
                      fontSize: s(14),
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: s(8),
            vertical: v(2),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s(20)),
            border: Border.all(color: kGreen),
          ),
          child: Text(
            'Delivered',
            style: TextStyle(
              fontSize: s(12),
              color: kGreen,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // CUSTOMER DETAILS
  Widget _buildCustomerRow() {
    return Row(
      children: [
        CircleAvatar(
          radius: s(22),
          backgroundColor: const Color(0xFFE0E0E0),
          backgroundImage: const NetworkImage(
            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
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
                  fontSize: s(16),
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: v(5)),

              Text(
                '+91 98765 43210',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),

        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(s(10)),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: s(8),
              vertical: v(4),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(10)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: s(4),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.phone_in_talk_outlined,
                  size: s(22),
                ),

                Text(
                  'Call',
                  style: TextStyle(fontSize: s(12)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // SECTION TITLE
  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: s(14),
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: v(5)),

        SizedBox(
          width: s(50),
          child: Divider(
            height: v(3),
            thickness: v(3),
            color: kOrange,
          ),
        ),
      ],
    );
  }

  // ITEM CARD
  Widget _buildItemCard(OrderItem item) {
    return Container(
      margin: EdgeInsets.only(bottom: v(10)),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F1EB),
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(
          color: const Color(0xFFE2DFD6),
        ),
      ),

      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(s(10)),
            child: Image.network(
              item.image,
              width: s(56),
              height: v(56),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: s(56),
                height: v(56),
                color: Colors.grey.shade300,
                child: Icon(
                  Icons.image,
                  color: Colors.grey,
                  size: s(24),
                ),
              ),
            ),
          ),

          SizedBox(width: s(10)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: v(5)),

                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: s(5),
                  runSpacing: v(3),
                  children: [
                    Text(
                      'SKU: ${item.sku}',
                      style: TextStyle(
                        fontSize: s(14),
                        color: Colors.black54,
                      ),
                    ),

                    _dot(),

                    Text(
                      item.category,
                      style: TextStyle(
                        fontSize: s(14),
                        color: Colors.black54,
                      ),
                    ),

                    _dot(),

                    Text(
                      'Qty. ${item.qty}',
                      style: TextStyle(
                        fontSize: s(14),
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: v(5)),

                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: s(10),
                  runSpacing: v(5),
                  children: [
                    Text(
                      '₹${item.price}',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    Text(
                      '₹${item.oldPrice}',
                      style: TextStyle(
                        fontSize: s(14),
                        color: Colors.black54,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),

                    Container(
                      padding: EdgeInsets.only(
                        top: v(2),
                        right: s(7),
                        bottom: v(2),
                        left: s(7),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B5D0B),
                        borderRadius: BorderRadius.circular(s(5)),
                      ),
                      child: Text(
                        item.off,
                        style: TextStyle(
                          fontSize: s(13),
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SMALL DOT
  Widget _dot() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(5)),
      child: Container(
        width: s(5),
        height: v(5),
        decoration: const BoxDecoration(
          color: Colors.grey,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  // PRICE ROW
  Widget _buildPriceRow(
      String label,
      String value, {
        Color? color,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: s(8),
        vertical: v(7),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: s(14),
              color: color ?? Colors.black87,
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w600,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM BUTTONS
  Widget _buildBottomButtons() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        s(14),
        v(15),
        s(14),
        v(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: _bottomButton(
              label: 'TRACK ORDER',
              index: 0,
              onTap: () {
                setState(() => selectedButton = 0);
                // Track order
              },
            ),
          ),

          SizedBox(width: s(10)),

          Expanded(
            child: _bottomButton(
              label: 'DOWNLOAD',
              index: 1,
              onTap: () {
                setState(() => selectedButton = 1);
                // Download
              },
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM BUTTON
  Widget _bottomButton({
    required String label,
    required int index,
    required VoidCallback onTap,
  }) {
    final bool isSelected = selectedButton == index;

    return SizedBox(
      height: v(45),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? kOrange : Colors.white,
          foregroundColor: isSelected ? Colors.white : Colors.black54,
          elevation: isSelected ? 3 : 0,
          side: isSelected
              ? BorderSide.none
              : BorderSide(
            color: const Color(0xFFE0E0E0),
            width: s(1),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s(10)),
          ),
          padding: EdgeInsets.symmetric(horizontal: s(5)),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// DASHED LINE DIVIDER
class DashedDivider extends StatelessWidget {
  final Color color;
  final double dashWidth;
  final double dashGap;

  const DashedDivider({
    super.key,
    this.color = const Color(0xFFD0D0D0),
    this.dashWidth = 4,
    this.dashGap = 3,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;

        final scale =
        (screenWidth / 411).clamp(0.85, 1.25).toDouble();

        final responsiveDashWidth = dashWidth * scale;
        final responsiveDashGap = dashGap * scale;

        final count = (constraints.maxWidth /
            (responsiveDashWidth + responsiveDashGap))
            .floor();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
                (_) => SizedBox(
              width: responsiveDashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            ),
          ),
        );
      },
    );
  }
}
