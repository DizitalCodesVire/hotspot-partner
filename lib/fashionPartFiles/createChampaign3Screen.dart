import 'package:flutter/material.dart';

class CreateChampaign3Screen extends StatefulWidget {
  const CreateChampaign3Screen({super.key});

  @override
  State<CreateChampaign3Screen> createState() => _CreateChampaign3ScreenState();
}

class _CreateChampaign3ScreenState extends State<CreateChampaign3Screen> {

  bool showNotification = true;
  bool termsExpanded = false;
  bool acceptTerms = false;

  final Color primaryOrange = const Color(0xFFF58220);
  final Color backgroundColor = const Color(0xFFF3F3F7);
  final Color borderColor = const Color(0xFFE5E5E5);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25).toDouble();

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20).toDouble();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(25),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Create Campaign',
          style: TextStyle(
            color: Colors.black,
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFEAEAEA),
          ),
        ),
      ),

      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                // MAIN SCROLLABLE CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [

                        SizedBox(height: v(15)),

                        // STEP INDICATOR
                        stepIndicator(),

                        SizedBox(height: v(20)),

                        // CAMPAIGN SUMMARY CARD
                        buildCampaignSummary(context),

                        SizedBox(height: v(15)),

                        // NOTIFY CUSTOMERS CARD
                        buildNotifyCard(context),

                        SizedBox(height: v(20)),
                      ],
                    ),
                  ),
                ),
                // FIXED BOTTOM BUTTON
                Container(
                  width: double.infinity,
                  color: backgroundColor,
                  padding: EdgeInsets.fromLTRB(
                    s(15),
                    v(12),
                    s(15),
                    v(15),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: v(45),
                    child: ElevatedButton(
                      onPressed: submitCampaign,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            s(10),
                          ),
                        ),
                      ),
                      child: Text(
                        'SUBMIT CAMPAIGN',
                        style: TextStyle(
                          fontSize: s(16),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: v(45)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // STEP INDICATOR
  Widget stepIndicator() {
    final List<String> labels = [
      'Basic Details',
      'Offer Details',
      'Publish',
    ];
    return Center(
      child: SizedBox(
        width: s(300),
        height: v(48),
        child: Stack(
          children: [

            // FIRST CONNECTING LINE - ORANGE
            Positioned(
              left: s(62.5),
              top: v(12),
              child: Container(
                width: s(75),
                height: v(2),
                color: const Color(0xFFED8023),
              ),
            ),

            // SECOND CONNECTING LINE - ORANGE
            Positioned(
              left: s(162.5),
              top: v(12),
              child: Container(
                width: s(75),
                height: v(2),
                color: const Color(0xFFED8023),
              ),
            ),

            // ALL THREE STEPS ORANGE
            Row(
              children: List.generate(3, (index) {
                int step = index + 1;
                bool active = true;

                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Container(
                        width: s(25),
                        height: v(25),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFED8023)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(s(10)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x1A000000),
                              offset: Offset(0, v(5)),
                              blurRadius: s(5),
                            ),
                          ],
                        ),
                        child: Text(
                          '$step',
                          style: TextStyle(
                            fontSize: s(11),
                            fontWeight: FontWeight.w600,
                            color: active
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),

                      SizedBox(height: v(10)),

                      Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: s(12),
                          height: 1,
                          fontWeight: active
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // COMMON CARD HEADING
  Widget buildSectionHeading(
      BuildContext context,
      String title,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),

        SizedBox(height: v(5)),

        Container(
          width: s(50),
          height: 3,
          decoration: BoxDecoration(
            color: primaryOrange,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ],
    );
  }

  // CAMPAIGN SUMMARY
  Widget buildCampaignSummary(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: s(15),
      ),
      padding: EdgeInsets.fromLTRB(
        s(10),  // Left
        v(10),  // Top
        s(10),  // Right
        v(20),  // Bottom
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          s(10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: s(0),
              top: v(0),
            ),
            child: buildSectionHeading(
              context,
              'Campaign Summary',
            ),
          ),

          SizedBox(height: v(20)),

          // INNER CAMPAIGN DETAILS CARD
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(10)),
              border: Border.all(
                color: borderColor,
                width: s(1),
              ),
            ),
    child: ClipRRect(
    borderRadius: BorderRadius.circular(s(10)),
            child: Column(
              children: [
                // CAMPAIGN HEADER
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(
                    s(10),
                  ),
                  color: const Color(0xFFF7F5F0),
                  child: Row(
                    children: [
                      // DUMMY IMAGE
                      Container(
                        width: s(80),
                        height: v(80),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9B3D8),
                          borderRadius: BorderRadius.circular(
                            s(8),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            s(8),
                          ),
                          child: Image.asset(
                            'assets/images/offer4.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.shopping_bag_outlined,
                                color: primaryOrange,
                                size: s(25),
                              );
                            },
                          ),
                        ),
                      ),

                      SizedBox(width: s(10)),

                      // CAMPAIGN NAME
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: s(16),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                                children: const [

                                  TextSpan(text: 'Flat '),

                                  TextSpan(
                                    text: '50% Off',
                                    style: TextStyle(
                                      color: Color(0xFFE91E63),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: v(5)),

                            Text(
                              "on Women's Wear",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: s(14),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: s(5)),

                      // ACTIVE BADGE
                      Transform.translate(
                        offset: Offset(0, -v(15)),
                        child: Container(
                          height: v(21),
                          width: s(51),
                          padding: EdgeInsets.fromLTRB(
                            s(6),
                            v(3),
                            s(6),
                            v(3),
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3F4E3),
                            borderRadius: BorderRadius.circular(s(5)),
                          ),
                          child: Text(
                            'Active',
                            style: TextStyle(
                              color: const Color(0xFF279447),
                              fontSize: s(12),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // CAMPAIGN INFORMATION
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    s(15),  // Left
                    v(10),  // Top
                    s(15),  // Right
                    v(15),  // Bottom
                  ),
                  child: Column(
                    children: [

                      buildDetailRow(
                        context,
                        'Type',
                        'Percentage Discount',
                      ),

                      buildDetailRow(
                        context,
                        'Value',
                        '50% OFF',
                      ),

                      buildDetailRow(
                        context,
                        'Apply on',
                        'Select Products',
                      ),

                      buildDetailRow(
                        context,
                        'Category',
                        'Women wear',
                      ),

                      buildDetailRow(
                        context,
                        'Start Date',
                        '20 Oct 2026',
                      ),

                      buildDetailRow(
                        context,
                        'End Date',
                        '30 Oct 2026',
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    ),
          ),
          SizedBox(height: v(10)),
        ],
      ),
    );
  }

  // DETAIL ROW
  Widget buildDetailRow(
      BuildContext context,
      String label,
      String value, {
        bool isLast = false,
      }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: isLast ? 0 : v(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: s(80),
            child: Text(
              label,
              style: TextStyle(
                color: const Color(0xFF444444),
                fontSize: s(14),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.black,
                fontSize: s(14),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // NOTIFY CUSTOMERS
  Widget buildNotifyCard(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: s(15),
      ),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionHeading(
            context,
            'Notify Customers',
          ),

          SizedBox(height: v(15)),

          // NOTIFICATION SWITCH
          Row(
            children: [
              Expanded(
                child: Text(
                  'Show notification to customers',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),

              GestureDetector(
                onTap: () {
                  setState(() {
                    showNotification = !showNotification;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: s(37),
                  height: v(20),
                  padding: EdgeInsets.all(s(2)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(s(20)),
                    border: Border.all(
                      color: showNotification
                          ? primaryOrange
                          : const Color(0xFFBDBDBD),
                      width: s(1),
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeInOut,
                    alignment: showNotification
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: s(14),
                      height: s(14),
                      decoration: BoxDecoration(
                        color: showNotification
                            ? primaryOrange
                            : const Color(0xFFBDBDBD),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: v(10)),

          // NOTIFICATION DESCRIPTION
          Text(
            'Your offers will be visible in app\n'
                'notification and on home page',
            style: TextStyle(
              fontSize: s(12),
              color: const Color(0xFF777777),
              height: 1.3,
            ),
          ),

          SizedBox(height: v(20)),

          // TERMS & CONDITIONS DROPDOWN
          SizedBox(
            width: double.infinity,
            height: v(54),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              TextField(
                readOnly: true,
                onTap: () {
                  setState(() {
                    termsExpanded = !termsExpanded;
                  });
                },
                decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Terms & Conditions ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: s(14),
                        fontWeight: FontWeight.w500,
                      ),
                      children: const [
                        TextSpan(
                          text: '(Optional)',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  hintText: 'Add terms & Conditions',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: s(14),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: s(17),
                    vertical: v(18),
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        termsExpanded = !termsExpanded;
                      });
                    },
                    icon: Icon(
                      termsExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.grey,
                      size: s(25),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                    borderSide: BorderSide(
                      color: borderColor,
                      width: s(1),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                    borderSide: BorderSide(
                      color: primaryOrange,
                      width: s(1),
                    ),
                  ),
                ),
              ),

              if (termsExpanded)
                Positioned(
                  top: v(65),
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(s(12)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: borderColor),
                      borderRadius: BorderRadius.circular(s(10)),
                    ),
                    child: Text(
                      'Terms and conditions will be displayed here.',
                      style: TextStyle(
                        fontSize: s(12),
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          ),
          SizedBox(height: v(5)),
        ],
      ),
    );
  }

  // SUBMIT CAMPAIGN
  void submitCampaign() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Campaign submitted successfully!'),
        backgroundColor: Color(0xFF4CAF70),
      ),
    );
  }
}

