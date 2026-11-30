import 'package:fashion_partner/fashionPartFiles/refDetailPage.dart';
import 'package:fashion_partner/fashionPartFiles/refRetPolicyPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReturnRequestPage extends StatefulWidget {
  const ReturnRequestPage({super.key});

  @override
  State<ReturnRequestPage> createState() => _ReturnRequestPageState();
}

class _ReturnRequestPageState extends State<ReturnRequestPage> {
  int selectedOption = 0;
  String? selectedReason;

  final TextEditingController noteController = TextEditingController();

  final Color orangeColor = const Color(0xFFED8023);

  late double screenWidth;
  late double screenHeight;

  // RESPONSIVE SIZES
  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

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
  };

  // Radio options ka data
  final List<Map<String, String>> options = [
    {
      'title': 'Approve Return',
      'subtitle': 'Customer can return the product',
    },
    {
      'title': 'Approve Return',
      'subtitle': 'Customer can return the product',
    },
  ];

  // Dropdown ke reasons
  final List<String> reasons = [
    'Product already used',
    'Return window expired',
    'Damaged by customer',
    'Wrong product claimed',
    'Other',
  ];

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    screenWidth = mediaQuery.size.width;
    screenHeight = mediaQuery.size.height;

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

        toolbarHeight: v(56),
        leadingWidth: s(56),

        leading: const BackButton(
          color: Colors.black,
        ),

        title: Text(
          'Return Request',
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            s(14),
            v(18),
            s(14),
            v(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // PRODUCT CARD
              _buildProductCard(),

              SizedBox(height: v(16)),

              // RETURN ACTION CARD
              _buildReturnActionCard(),

              // 15 GAP AFTER RETURN ACTION CARD
              SizedBox(height: v(15)),

              // REFUND & RETURN POLICY TEXT BUTTON
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(context, 
                    MaterialPageRoute(builder: (context) => const RefundReturnPolicyPage()));
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    minimumSize: Size(0, v(25)),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Refund & Return Policy',
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w600,
                      color: orangeColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // BOTTOM BUTTONS
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            s(14),
            v(8),
            s(14),
            v(14),
          ),
          child: Row(
            children: [

              // CANCEL BUTTON
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: v(45),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(9)),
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
                      'CANCEL',
                      style: TextStyle(
                        fontSize: s(13),
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: s(13)),

              // SUBMIT BUTTON
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RefundDetailsPage(),
                      ),
                    );
                  },
                  child: Container(
                    height: v(45),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: orangeColor,
                      borderRadius: BorderRadius.circular(s(9)),
                      boxShadow: [
                        BoxShadow(
                          color: orangeColor.withOpacity(0.35),
                          blurRadius: s(8),
                          offset: Offset(0, v(4)),
                        ),
                      ],
                    ),
                    child: Text(
                      'SUBMIT',
                      style: TextStyle(
                        fontSize: s(13),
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

  // SUBMIT REQUEST MESSAGE
  void _submitRequest() {
    String message = selectedOption == 0
        ? 'Return Approved'
        : 'Return Rejected';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            fontSize: s(13),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor:
        selectedOption == 0 ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s(10)),
        ),
      ),
    );

    Navigator.pop(context);
  }

  // COMMON CARD DESIGN
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(s(12)),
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
    );
  }

  // PRODUCT CARD
  Widget _buildProductCard() {
    return Container(
      padding: EdgeInsets.all(s(12)),
      decoration: _cardDecoration(),
      child: Column(
        children: [

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // PRODUCT IMAGE
              ClipRRect(
                borderRadius: BorderRadius.circular(s(10)),
                child: Image.asset(
                  'assets/images/r&r (5).png',
                  height: v(90),
                  width: s(70),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),

              SizedBox(width: s(12)),

              // PRODUCT DETAILS
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      product['name']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: s(15),
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    SizedBox(height: v(5)),

                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: s(11),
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

                    SizedBox(height: v(5)),

                    // SIZE, COLOUR, QTY
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: s(11),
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
                          const TextSpan(text: '    '),
                          const TextSpan(
                            text: '●',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const TextSpan(text: ' Colour: '),
                          TextSpan(
                            text: product['colour'],
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: '    '),
                          const TextSpan(
                            text: '●',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const TextSpan(text: ' Qty: '),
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

                    SizedBox(height: v(6)),

                    // PRICE ROW
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: s(8),
                      runSpacing: v(3),
                      children: [

                        Text(
                          product['price']!,
                          style: TextStyle(
                            fontSize: s(14),
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),

                        Text(
                          product['oldPrice']!,
                          style: TextStyle(
                            fontSize: s(11),
                            color: Colors.black45,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),

                        Text(
                          product['discount']!,
                          style: TextStyle(
                            fontSize: s(13),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1B9E2E),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: v(12)),

          // INFO BOX
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: s(10),
              vertical: v(10),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDEE),
              borderRadius: BorderRadius.circular(s(8)),
              border: Border.all(
                color: const Color(0xFFFFD6D8),
                width: s(0.8),
              ),
            ),
            child: Row(
              children: [

                Container(
                  height: s(30),
                  width: s(30),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD6D8),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFF5252),
                      width: s(0.8),
                    ),
                  ),
                  child: Icon(
                    Icons.fact_check_outlined,
                    color: const Color(0xFFFF5252),
                    size: s(18),
                  ),
                ),

                SizedBox(width: s(9)),

                Expanded(
                  child: Text(
                    'Please review the details and choose action. This will notify the customer',
                    style: TextStyle(
                      fontSize: s(11),
                      color: Colors.black87,
                      height: 1.3,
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

  // RETURN ACTION CARD
  Widget _buildReturnActionCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(14)),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // HEADING
          Text(
            'Return Action',
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          SizedBox(height: v(2)),

          Container(
            height: v(3),
            width: s(50),
            decoration: BoxDecoration(
              color: orangeColor,
              borderRadius: BorderRadius.circular(s(10)),
            ),
          ),

          SizedBox(height: v(20)),

          // RADIO OPTIONS
          ...List.generate(
            options.length,
                (index) => _buildRadioOption(index),
          ),

          SizedBox(height: v(10)),

          // REASON DROPDOWN
          DropdownButtonFormField<String>(
            value: selectedReason,
            isExpanded: true,
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: Colors.black54,
              size: s(24),
            ),
            hint: Text(
              'Select Reason',
              style: TextStyle(
                fontSize: s(13),
                color: Colors.black54,
              ),
            ),
            style: TextStyle(
              fontSize: s(13),
              color: Colors.black,
            ),
            decoration: InputDecoration(
              label: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Reason ',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    TextSpan(
                      text: '(If rejecting)',
                      style: TextStyle(
                        fontSize: s(12),
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: EdgeInsets.symmetric(
                horizontal: s(12),
                vertical: v(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(s(10)),
                borderSide: const BorderSide(
                  color: Color(0xFFD9D9DF),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(s(10)),
                borderSide: BorderSide(
                  color: orangeColor,
                ),
              ),
            ),
            items: reasons.map((reason) {
              return DropdownMenuItem<String>(
                value: reason,
                child: Text(
                  reason,
                  style: TextStyle(fontSize: s(13)),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedReason = value;
              });
            },
          ),

          SizedBox(height: v(20)),

          // ADDITIONAL NOTE
          TextField(
            controller: noteController,
            maxLines: 4,
            maxLength: 60,
            style: TextStyle(
              fontSize: s(14),
              color: Colors.black,
            ),
            onChanged: (value) {
              setState(() {});
            },
            decoration: InputDecoration(
              label: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Additional Note ',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    TextSpan(
                      text: '(Optional)',
                      style: TextStyle(
                        fontSize: s(12),
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              hintText: 'Add a note...',
              hintStyle: TextStyle(
                fontSize: s(13),
                color: Colors.black45,
              ),
              counterStyle: TextStyle(
                fontSize: s(12),
                color: const Color(0xFFFF5252),
              ),
              contentPadding: EdgeInsets.all(s(12)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(s(10)),
                borderSide: const BorderSide(
                  color: Color(0xFFD9D9DF),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(s(10)),
                borderSide: BorderSide(
                  color: orangeColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // RADIO OPTION
  Widget _buildRadioOption(int index) {
    bool isSelected = selectedOption == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          selectedOption = index;
        });
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: v(16),
          left: s(4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // RADIO CIRCLE
            Container(
              height: s(20),
              width: s(20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? orangeColor
                      : const Color(0xFFBDBDBD),
                  width: s(1.5),
                ),
              ),
              child: isSelected
                  ? Container(
                height: s(10),
                width: s(10),
                decoration: BoxDecoration(
                  color: orangeColor,
                  shape: BoxShape.circle,
                ),
              )
                  : null,
            ),

            SizedBox(width: s(12)),

            // TITLE + SUBTITLE
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    options[index]['title']!,
                    style: TextStyle(
                      fontSize: s(13),
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(height: v(3)),

                  Text(
                    options[index]['subtitle']!,
                    style: TextStyle(
                      fontSize: s(11),
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
