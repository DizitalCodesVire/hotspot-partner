import 'package:flutter/material.dart';
import 'restaurentinformation.dart';
// ---------------------------------------------------------
// Colors - saare colors ek jagah
// ---------------------------------------------------------
const Color orangeColor = Color(0xFFF08A24);
const Color boxColor = Color(0xFFFEF0E6);
const Color darkText = Color(0xFF222222);
const Color greyText = Color(0xFF444444);

// ---------------------------------------------------------
// Font ko kitna badhana hai (sab fonts me ye add hoga)
// 1 ki jagah 2 kar do to aur bada ho jayega
// ---------------------------------------------------------
const double extraSize = 1.5;

class Registration extends StatelessWidget {
  const Registration({super.key});

  // Checklist ke items
  final List<String> items = const [
    'PAN Number',
    'GST Number',
    'Bank Details (Account & IFSC)',
    'FSSSAI Registration Number',
    'Restaurant Menu',
  ];

  @override
  Widget build(BuildContext context) {
    // Screen ki size yahan ek baar nikaal li
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          // left-right ka gap = screen ki chaudai ka 5%
          padding: EdgeInsets.symmetric(horizontal: width * 0.07),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: height * 0.07),

              // 1. Heading
              buildHeading(width, height),

              SizedBox(height: height * 0.045),

              // 2. Orange box (checklist)
              buildChecklistBox(width, height),

              SizedBox(height: height * 0.038),

              // 3. Links
              buildLinks(width, height),

              SizedBox(height: height * 0.03),

              // 4. FAQs line
              buildFaqLine(width),

              // Button ko neeche dhakel dega
              const Spacer(),

              // 5. Button
              // 5. Button
              buildButton(context, width, height),

              SizedBox(height: height * 0.035),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // 1. Heading
  // ---------------------------------------------------------
  Widget buildHeading(double width, double height) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Text(
            'Start your onboarding Process',
            style: TextStyle(
              fontSize: width * 0.035 + extraSize,
              color: greyText,
            ),
          ),
          SizedBox(height: height * 0.015),
          Text(
            'Make your Restaurant Delivery- Ready in\n24 Hours',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.038 + extraSize,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),
          SizedBox(height: height * 0.03),
          Text(
            'Fast Track Your Growth with HotSpot\nAccelerator',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.036 + extraSize,
              fontWeight: FontWeight.w700,
              color: orangeColor,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 2. Orange box
  // ---------------------------------------------------------
  Widget buildChecklistBox(double width, double height) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.05),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(width * 0.03),
        // Shadow se box ubhra hua dikhega
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Easy Form Filling Process',
            style: TextStyle(
              fontSize: width * 0.036 + extraSize,
              fontWeight: FontWeight.w800,
              color: darkText,
            ),
          ),
          SizedBox(height: height * 0.006),
          Text(
            'You can keep the Following hondy',
            style: TextStyle(
              fontSize: width * 0.032 + extraSize,
              color: greyText,
            ),
          ),

          // Chhoti orange line
          Container(
            width: width * 0.08,
            height: 2,
            color: orangeColor,
          ),
          SizedBox(height: height * 0.025),

          // Saare items
          for (String item in items) buildChecklistItem(item, width, height),
        ],
      ),
    );
  }

  // Ek checklist item
  Widget buildChecklistItem(String text, double width, double height) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.022),
      child: Row(
        children: [
          // Chhota orange square
          Container(
            width: width * 0.02,
            height: width * 0.02,
            color: orangeColor,
          ),
          SizedBox(width: width * 0.035),
          Text(
            text,
            style: TextStyle(
              fontSize: width * 0.034 + extraSize,
              color: greyText,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 3. Links
  // ---------------------------------------------------------
  Widget buildLinks(double width, double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildOrangeLink('Click here to know more', width),
        SizedBox(height: height * 0.007),
        buildOrangeLink('Subject to Terms & Conditions', width),
      ],
    );
  }

  Widget buildOrangeLink(String text, double width) {
    return GestureDetector(
      onTap: () {
        // TODO: click par kya hoga
      },
      child: Text(
        text,
        style: TextStyle(
          fontSize: width * 0.030 + extraSize,
          fontWeight: FontWeight.w600,
          color: orangeColor,
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // 4. FAQs line
  // ---------------------------------------------------------
  Widget buildFaqLine(double width) {
    return Row(
      children: [
        Text(
          'If You need any help ',
          style: TextStyle(
            fontSize: width * 0.028 + extraSize,
            color: greyText,
          ),
        ),
        GestureDetector(
          onTap: () {
            // TODO: FAQs page kholna
          },
          child: Text(
            'FAQs',
            style: TextStyle(
              fontSize: width * 0.030 + extraSize,
              fontWeight: FontWeight.w700,
              color: orangeColor,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // 5. LET'S BEGIN button
  // ---------------------------------------------------------
  Widget buildButton(BuildContext context, double width, double height) {
    return SizedBox(
      width: double.infinity,
      height: height * 0.06,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RestaurantInformation()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: orangeColor,
          elevation: 6,
          shadowColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(width * 0.02),
          ),
        ),
        child: Text(
          'LET\'S BEGIN',
          style: TextStyle(
            fontSize: width * 0.035 + extraSize,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}