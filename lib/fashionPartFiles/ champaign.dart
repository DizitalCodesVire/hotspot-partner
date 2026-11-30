import 'package:flutter/material.dart';

class CampaignScreen extends StatefulWidget {
  const CampaignScreen({super.key});

  @override
  State<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends State<CampaignScreen> {
  bool showAllProducts = false;

  double get sw => MediaQuery.of(context).size.width;
  double get sh => MediaQuery.of(context).size.height;

  double s(double value) => value * (sw / 360);
  double v(double value) => value * (sh / 800);

  final Color background = const Color(0xFFF2F2F7);
  final Color primaryOrange = const Color(0xFFF58220);

  final List<Map<String, String>> products = [
    {
      'image': 'assets/images/one.png',
      'name': 'Women Dress',
      'price': '₹1499',
      'oldPrice': '₹2999',
    },
    {
      'image': 'assets/images/two.png',
      'name': 'Women Dress',
      'price': '₹1499',
      'oldPrice': '₹2999',
    },
    {
      'image': 'assets/images/three.png',
      'name': 'Women Dress',
      'price': '₹1499',
      'oldPrice': '₹2999',
    },
    {
      'image': 'assets/images/girl1.png',
      'name': 'Fashion Dress',
      'price': '₹1299',
      'oldPrice': '₹2499',
    },
    {
      'image': 'assets/images/girl2.png',
      'name': 'Party Wear',
      'price': '₹1799',
      'oldPrice': '₹3499',
    },
    {
      'image': 'assets/images/girl3.png',
      'name': 'Women Outfit',
      'price': '₹999',
      'oldPrice': '₹1999',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Campaign',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // CAMPAIGN BANNER
              Padding(
                padding: EdgeInsets.only(
                  left: s(15),
                  right: s(15),
                  top: v(15),
                ),
                child: campaignBanner(),
              ),

              SizedBox(height: v(10)),

              // STATISTICS
              Padding(
                padding: EdgeInsets.symmetric(horizontal: s(15)),
                child: Row(
                  children: [
                    Expanded(
                      child: statisticCard(
                        icon: Icons.visibility,
                        iconColor: Colors.deepPurple,
                        value: '12,480',
                        label: 'Views',
                      ),
                    ),
                    SizedBox(width: s(10)),
                    Expanded(
                      child: statisticCard(
                        icon: Icons.shopping_cart,
                        iconColor: Colors.pink,
                        value: '1250',
                        label: 'Orders',
                      ),
                    ),
                    SizedBox(width: s(10)),
                    Expanded(
                      child: statisticCard(
                        icon: Icons.money,
                        iconColor: Colors.green,
                        value: '₹3,72,600',
                        label: 'Revenue',
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: v(15)),

              // CAMPAIGN INFORMATION
              Padding(
                padding: EdgeInsets.symmetric(horizontal: s(15)),
                child: campaignInformation(),
              ),

              SizedBox(height: v(15)),

              // TOP PRODUCTS
              Padding(
                padding: EdgeInsets.symmetric(horizontal: s(15)),
                child: topProductsSection(),
              ),
              SizedBox(height: v(20)),
            ],
          ),
        ),
      ),
    );
  }

  // CAMPAIGN BANNER
  Widget campaignBanner() {
    return Container(
      width: s(330),
      height: v(160),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(10)),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFCC2A8C),
            Color(0xFFFAB0AC),
          ],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [

          // ELLIPSE 1 - BIGGEST
          Positioned(
            left: s(234),
            top: v(49),
            child: ellipseShape(
              width: 122,
              height: 122,
              opacity: 0.4,
            ),
          ),

          // ELLIPSE 2
          Positioned(
            left: s(198),
            top: v(60),
            child: ellipseShape(
              width: 75,
              height: 75,
              opacity: 0.5,
            ),
          ),

          // ELLIPSE 3
          Positioned(
            left: s(161),
            top: v(78),
            child: ellipseShape(
              width: 64,
              height: 64,
              opacity: 0.4,
            ),
          ),

          // ELLIPSE 4 - SMALLEST
          Positioned(
            left: s(141),
            top: v(115),
            child: ellipseShape(
              width: 62,
              height: 62,
              opacity: 0.5,
            ),
          ),

          // MODEL IMAGE
          Positioned(
            left: s(187),
            top: v(27),
            width: s(183),
            height: v(153),
            child: Image.asset(
              'assets/images/champaign.png',
              width: s(143),
              height: v(133),
              fit: BoxFit.contain,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => const SizedBox(),
            ),
          ),

          // ACTIVE BADGE
          Positioned(
            left: s(12),
            top: v(16),
            child: Container(
              width: s(51),
              height: v(21),
              padding: EdgeInsets.fromLTRB(
                s(6),  // left
                v(3),  // top
                s(6),  // right
                v(3),  // bottom
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(s(5)),
              ),
              alignment: Alignment.center,
              child: Text(
                'Active',
                style: TextStyle(
                  color: Colors.green.shade800,
                  fontSize: s(10),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // OFFER TEXT
          Positioned(
            left: s(12),
            top: v(58),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // FLAT 50% OFF
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: s(15),
                        fontWeight: FontWeight.w600,
                        height: 21 / 15,
                        shadows: const [
                          Shadow(
                            color: Color(0x80000000),
                            offset: Offset(1, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      children: [
                        const TextSpan(text: 'Flat '),
                        TextSpan(
                          text: '50%',
                          style: TextStyle(
                            fontSize: s(20),
                            fontWeight: FontWeight.w700,
                            height: 21 / 20,
                          ),
                        ),
                        const TextSpan(text: ' Off'),
                      ],
                    ),
                  ),

                  // ON WOMEN'S WEAR
                  Text(
                    'on Women’s Wear',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: s(15),
                      fontWeight: FontWeight.w600,
                      height: 21 / 15,
                      shadows: const [
                        Shadow(
                          color: Color(0x80000000),
                          offset: Offset(1, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: v(18)),

                  // DATE
                  Text(
                    '20 Oct - 30 Oct 2026',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: s(11),
                    ),
                  ),
                ],
              ),
          ),

          // COUPON / BURST BADGE
          Positioned(
            left: s(158.33),
            top: v(101.33),
            child: SizedBox(
              width: s(48.03),
              height: v(48.03),
              child: Stack(
                alignment: Alignment.center,
                children: [

                  // RECTANGLE 1
                  Transform.rotate(
                    angle: 0,
                    child: couponRectangle(),
                  ),

                  // RECTANGLE 2
                  Transform.rotate(
                    angle: 0.785398,
                    child: couponRectangle(),
                  ),

                  // RECTANGLE 3
                  Transform.rotate(
                    angle: -0.785398,
                    child: couponRectangle(),
                  ),

                  // COUPON TEXT
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Up to',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: s(9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '50%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: s(16),
                          height: 0.95,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'OFF',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: s(10),
                          height: 1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget ellipseShape({
    required double width,
    required double height,
    required double opacity,
  }) {
    return Container(
      width: s(width),
      height: v(height),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFCC2A8C).withOpacity(opacity),
            const Color(0xFFFAB0AC).withOpacity(opacity),
          ],
        ),
      ),
    );
  }

  Widget couponRectangle() {
    return Container(
      width: s(48.03),
      height: v(48.03),
      decoration: BoxDecoration(
        color: const Color(0xFFFF0D63),
        borderRadius: BorderRadius.circular(s(5)),
      ),
    );
  }

  // STATISTICS CARD
  Widget statisticCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      height: v(97),
      width: s(103),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: s(30),
            height: v(30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  iconColor,
                  iconColor == Colors.deepPurple
                      ? const Color(0xFF10007E)
                      : iconColor == Colors.pink
                      ? const Color(0xFF7B0144)
                      : const Color(0xFF006800),
                ],
              ),
              borderRadius: BorderRadius.circular(s(5)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4D000000),
                  offset: Offset(0, 3),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: s(20),
            ),
          ),
          SizedBox(height: v(5)),
          Text(
            value,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: s(11),
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // CAMPAIGN INFORMATION
  Widget campaignInformation() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Campaign Information',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: v(5)),
          Container(
            width: s(50),
            height: v(3),
            color: Color(0xFFF58220),
          ),
          SizedBox(height: v(15)),
          informationRow('Type', 'Percentage Discount'),
          informationRow('Value', '50% OFF'),
          informationRow('Apply on', 'Select Products'),
          informationRow('Category', 'Women wear'),
          informationRow('Start Date', '20 Oct 2026'),
          informationRow('End Date', '30 Oct 2026'),
        ],
      ),
    );
  }

  Widget informationRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.only(
        left: s(5),
        right: s(5),
        bottom: v(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: s(80),
            child: Text(
              title,
              style: TextStyle(
                fontSize: s(14),
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: s(14),
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

// TOP PRODUCTS SECTION
  Widget topProductsSection() {
    final visibleProducts =
    showAllProducts ? products : products.take(3).toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        s(10),
        v(10),
        s(10),
        v(15),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADING + SEE ALL
          Row(
            children: [
              Expanded(
                child: Text(
                  'Top Products in this Campaign',
                  style: TextStyle(
                    fontSize: s(17),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    showAllProducts = !showAllProducts;
                  });
                },
                child: Text(
                  showAllProducts ? 'See Less' : 'See All',
                  style: TextStyle(
                    color: primaryOrange,
                    fontSize: s(12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: v(5)),

          // ORANGE UNDERLINE
          Container(
            width: s(50),
            height: v(3),
            color: primaryOrange,
          ),

          SizedBox(height: v(15)),

          // RESPONSIVE PRODUCT GRID
          LayoutBuilder(
            builder: (context, constraints) {
              // See All = 3 columns
              // See Less = 2 columns
              final int columns = showAllProducts ? 2 : 3;

              final double gap = s(12);

              final double cardWidth =
                  (constraints.maxWidth - (gap * (columns - 1))) /
                      columns;

              return Wrap(
                spacing: gap,
                runSpacing: v(18),
                children: visibleProducts.map((product) {
                  return productItem(
                    product,
                    cardWidth: cardWidth,
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

// SINGLE PRODUCT ITEM
  Widget productItem(
      Map<String, String> product, {
        required double cardWidth,
      }) {
    return SizedBox(
      width: cardWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PRODUCT IMAGE + CURVED BADGE
          SizedBox(
            width: cardWidth,
            height: cardWidth,
            child: Stack(
              children: [
                // PRODUCT IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(s(10)),
                  child: Image.asset(
                    product['image']!,
                    width: cardWidth,
                    height: cardWidth,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        width: cardWidth,
                        height: cardWidth,
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.image,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),

                // 50% OFF WHITE BADGE
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: ClipPath(
                    clipper: DiscountBadgeClipper(),
                    child: Container(
                      width: s(75),
                      height: v(25),
                      padding: EdgeInsets.only(left: s(8), right: s(18)),
                      color: Colors.white,
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '50% OFF',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: const Color(0xFF006800),
                            fontSize: s(10),
                            fontWeight: FontWeight.w600,
                            height: 1.0,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: v(10)),

          // PRODUCT NAME
          Text(
            product['name']!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: s(13),
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),

          SizedBox(height: v(8)),

          // CURRENT PRICE
          Text(
            product['price']!,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          SizedBox(height: v(3)),

          // OLD PRICE
          Text(
            product['oldPrice']!,
            style: TextStyle(
              fontSize: s(12),
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ),
    );
  }
}

class DiscountBadgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;

    final r1 = h * 0.5;
    final r2y = h - r1;
    final r2x = h * 0.9;

    final startX = w - r1 - r2x;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(startX, 0);

    // 1) convex: top-right round corner
    path.arcToPoint(
      Offset(startX + r1, r1),
      radius: Radius.circular(r1),
      clockwise: true,
    );

    // 2) concave: right me flare
    path.arcToPoint(
      Offset(w, h),
      radius: Radius.elliptical(r2x, r2y),
      clockwise: false,
    );

    path.lineTo(0, h);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

