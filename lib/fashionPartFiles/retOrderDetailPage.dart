import 'package:fashion_partner/fashionPartFiles/retRequestPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReturnOrderPage extends StatefulWidget {
  const ReturnOrderPage({super.key});

  @override
  State<ReturnOrderPage> createState() => _ReturnOrderPageState();
}

class _ReturnOrderPageState extends State<ReturnOrderPage> {
  late double screenWidth;
  late double screenHeight;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  final Color orangeColor = const Color(0xFFED8023);

  // Product ka data
  final Map<String, String> product = {
    'name': 'Floral Women Kurti',
    'orderId': '#HSD1028e6',
    'size': 'M',
    'colour': 'Pink',
    'qty': '1',
    'price': '₹2,499',
    'oldPrice': '₹4,499',
    'discount': '43% OFF',
    'status': 'Return Requested',
  };

  // Return details ka data
  final List<Map<String, String>> returnDetails = [
    {
      'label': 'Reason',
      'value': 'Size too Small',
    },
    {
      'label': 'Customer Comment',
      'value': 'Doesn\'t fit well, please initiate return',
    },
    {
      'label': 'Return Method',
      'value': 'Pickup by courier',
    },
    {
      'label': 'Requested Details',
      'value': '26 Oct 2025, 10:27 am',
    },
  ];

  // Customer images
  final List<String> customerImages = [
    'assets/images/r&r (5).png',
    'assets/images/r&r (5).png',
    'assets/images/r&r (5).png',
    'assets/images/r&r (5).png',
  ];

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    screenWidth = media.size.width;
    screenHeight = media.size.height;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.25),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            size: s(25),
            color: Colors.black,
          ),
        ),

        title: Text(
          'Return Order Details',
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
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            s(15),
            v(18),
            s(15),
            v(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Product Card
              _buildProductCard(),

              SizedBox(height: v(15)),

              // Return Details Card
              _buildReturnDetailsCard(),

              SizedBox(height: v(15)),

              // Customer Images Card
              _buildCustomerImagesCard(),
            ],
          ),
        ),
      ),

      // Bottom Buttons
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            s(15),
            v(8),
            s(15),
            v(14),
          ),
          child: Row(
            children: [

              // Reject Button
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Return Rejected',
                          style: TextStyle(
                            fontSize: s(13),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: v(45),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(10)),
                      border: Border.all(
                        color: const Color(0xFFE8E8E8),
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
                      'REJECT RETURN',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: s(10)),

              // Approve Button
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(context,
                      MaterialPageRoute(builder: (context) => const ReturnRequestPage(),),
                    );
                  },
                  child: Container(
                    height: v(45),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: orangeColor,
                      borderRadius: BorderRadius.circular(s(10)),
                      boxShadow: [
                        BoxShadow(
                          color: orangeColor.withOpacity(0.35),
                          blurRadius: s(8),
                          offset: Offset(0, v(4)),
                        ),
                      ],
                    ),
                    child: Text(
                      'APPROVE RETURN',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // COMMON CARD DESIGN
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(s(10)),
      border: Border.all(
        color: const Color(0xFFECECF0),
        width: 0.8,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.10),
          blurRadius: s(9),
          offset: Offset(0, v(4)),
        ),
      ],
    );
  }

  // COMMON HEADING
  Widget _buildHeading(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        SizedBox(height: v(5)),

        Container(
          height: v(3),
          width: s(50),
          decoration: BoxDecoration(
            color: orangeColor,
            borderRadius: BorderRadius.circular(s(20)),
          ),
        ),
      ],
    );
  }

  // PRODUCT CARD
  Widget _buildProductCard() {
    return Container(
      padding: EdgeInsets.all(s(15)),
      decoration: _cardDecoration(),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(s(10)),
            child: Image.asset(
              'assets/images/r&r (5).png',
              height: v(105),
              width: s(79),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          SizedBox(width: s(10)),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  product['name']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                SizedBox(height: v(10)),

                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: s(13),
                      color: Colors.black54,
                    ),
                    children: [
                      const TextSpan(text: 'Order Id: '),
                      TextSpan(
                        text: product['orderId'],
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: v(10)),

                // Size, Colour, Qty
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: s(13),
                      color: Colors.black54,
                    ),
                    children: [
                      const TextSpan(text: 'Size: '),
                      TextSpan(
                        text: product['size'],
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: '  |  Colour: '),
                      TextSpan(
                        text: product['colour'],
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: '  |  Qty: '),
                      TextSpan(
                        text: product['qty'],
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: v(10)),

                // Price Row
                Row(
                  children: [

                    Text(
                      product['price']!,
                      style: TextStyle(
                        fontSize: s(15),
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    SizedBox(width: s(10)),

                    Text(
                      product['oldPrice']!,
                      style: TextStyle(
                        fontSize: s(13),
                        color: Colors.black45,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),

                    SizedBox(width: s(10)),

                    Text(
                      product['discount']!,
                      style: TextStyle(
                        fontSize: s(12),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1B9E2E),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: v(10)),

                // Status Tag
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
                    product['status']!,
                    style: TextStyle(
                      fontSize: s(10.5),
                      color: const Color(0xFFFF5252),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // RETURN DETAILS CARD
  Widget _buildReturnDetailsCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(14)),
      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _buildHeading('Return Details'),

          SizedBox(height: v(16)),

          // Details List
          ...returnDetails.map((item) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: v(14),
                left: s(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    item['label']!,
                    style: TextStyle(
                      fontSize: s(11),
                      color: Colors.black54,
                    ),
                  ),

                  SizedBox(height: v(4)),

                  Text(
                    item['value']!,
                    style: TextStyle(
                      fontSize: s(13),
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // CUSTOMER IMAGES CARD
  Widget _buildCustomerImagesCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(14)),
      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _buildHeading('Customer Images'),

          SizedBox(height: v(14)),

          // 4 Images in a Row
          Row(
            children: customerImages.map((imagePath) {
              return Expanded(
                child: Container(
                  height: v(80),
                  margin: EdgeInsets.symmetric(
                    horizontal: s(3),
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(s(8)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: s(6),
                        offset: Offset(0, v(3)),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(s(8)),
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
