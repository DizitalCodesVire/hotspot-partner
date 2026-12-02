import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ri.dart';
import 'documents.dart';
import 'contract.dart';
// ---------------------------------------------------------
// Colors - saare colors ek jagah
// ---------------------------------------------------------
const Color orangeColor = Color(0xFFF08A24);
const Color pageBgColor = Color(0xFFF3F3F3); // poore page ka grey background
const Color headerTopColor = Color(0xFFFDEBE0); // upar ka halka peach
const Color darkText = Color(0xFF222222);
const Color greyText = Color(0xFF555555);
const Color lightGrey = Color(0xFFD0D0D0);

class RestaurantInformation extends StatelessWidget {
  const RestaurantInformation({super.key});

  @override
  Widget build(BuildContext context) {
    // Screen ki size ek baar nikaal li
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar white aur icons dark
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: pageBgColor,
        appBar: buildAppBar(context, width),

        // Ab scroll nahi hai, seedha Column hai
        body: Column(
          children: [
            // 1. Image + piche ka design
            // Expanded = baaki bachi hui saari jagah le lega
            Expanded(
              child: buildHeader(width, height),
            ),

            SizedBox(height: height * 0.001),

            // 2. Heading + orange line
            buildHeading(width, height),

            SizedBox(height: height * 0.025),

            // 3. Steps
            buildSteps(width, height),

            SizedBox(height: height * 0.02),

            // 4. Neeche FAQ + SUBMIT
            buildBottomPart(width, height),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // AppBar (white, back arrow + title)
  // ---------------------------------------------------------
  PreferredSizeWidget buildAppBar(BuildContext context, double width) {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent, // Material 3 ka extra tint hata diya
      elevation: 4, // shadow kitna gehra hoga (badhao to shadow badhega)
      scrolledUnderElevation: 4,
      shadowColor: Colors.black38, // shadow ka color
      automaticallyImplyLeading: false,
      titleSpacing: 0,

      // Neeche ki patli border line
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: const Color(0xFFE0E0E0), // halki grey border
        ),
      ),

      title: Row(
        children: [
          SizedBox(width: width * 0.05),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(
              Icons.arrow_back,
              color: darkText,
              size: width * 0.065,
            ),
          ),
          SizedBox(width: width * 0.09),
          Text(
            'Restaurant Information',
            style: TextStyle(
              fontSize: width * 0.046,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),
        ],
      ),
    );
  }
  // ---------------------------------------------------------
  // 1. HEADER: peach gradient + wave lines + image
  // (height fixed nahi hai, Expanded se apne aap set hogi)
  // ---------------------------------------------------------
  Widget buildHeader(double width, double height) {
    return Container(
      width: double.infinity,
      // Upar peach se neeche grey tak halka gradient
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [headerTopColor, pageBgColor],
        ),
      ),
      child: Stack(
        children: [
          // Piche ki wave lines (design)
          Positioned.fill(
            child: CustomPaint(painter: WavePainter()),
          ),

          // Aage ki image
          Positioned.fill(
            child: Transform.scale(
              scale: 1.1, // 1.0 = abhi jitni, 1.25 = 25% badi, 1.4 = 40% badi
              child: Image.asset(
                'assets/images2/ri.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.image_outlined, size: 60, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 2. Heading + chhoti orange line
  // ---------------------------------------------------------
  Widget buildHeading(double width, double height) {
    return Column(
      children: [
        Text(
          'Add information & finish\nonboarding you',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: width * 0.046,
            fontWeight: FontWeight.w700,
            color: darkText,
            height: 1.3,
          ),
        ),
        SizedBox(height: height * 0.004),
        Container(
          width: width * 0.20,
          height: 3,
          decoration: BoxDecoration(
            color: orangeColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // 3. Teeno steps
  // ---------------------------------------------------------
  Widget buildSteps(double width, double height) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
      child: Column(
        children: [
          // Step 1: upar line nahi, neeche orange line
          buildStepRow(
            width: width,
            height: height,
            stepNo: 'Step 1',
            title: 'Restaurant Information',
            subtitle: 'Location, Owner, Open & Close time',
            showButton: true,
            isLast: false,
            squareColor: orangeColor,
            topLineColor: null,
            bottomLineColor: orangeColor,
          ),

          // Step 2: upar orange line (Step 1 se judi), neeche grey line
          buildStepRow(
            width: width,
            height: height,
            stepNo: 'Step 2',
            title: 'Restaurant Documents',
            subtitle: '',
            showButton: false,
            isLast: false,
            squareColor: lightGrey,
            topLineColor: orangeColor,
            bottomLineColor: lightGrey,
          ),

          // Step 3: upar grey line, neeche card ke end tak grey line
          buildStepRow(
            width: width,
            height: height,
            stepNo: 'Step 3',
            title: 'Partner Contract',
            subtitle: '',
            showButton: false,
            isLast: true,
            squareColor: lightGrey,
            topLineColor: lightGrey,
            bottomLineColor: lightGrey,
          ),
        ],
      ),
    );
  }

  // Ek step = left (line + square) aur right (card)
  Widget buildStepRow({
    required double width,
    required double height,
    required String stepNo,
    required String title,
    required String subtitle,
    required bool showButton,
    required bool isLast,
    required Color squareColor,
    required Color? topLineColor, // square ke upar ki line (null = nahi)
    required Color bottomLineColor, // square ke neeche ki line
  }) {
    // Line aur card ke beech ka gap (isse badha do to card aur door hoga)
    final double lineGap = width * 0.04;

    // Do cards ke beech ka gap (last card ke neeche nahi chahiye)
    final double cardGap = isLast ? 0 : height * 0.012;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // LEFT: line + square
          SizedBox(
            width: width * 0.05,
            child: Column(
              children: [
                // Square ke upar ki line
                Container(
                  width: 2,
                  height: height * 0.004,
                  color: topLineColor ?? Colors.transparent,
                ),

                // Chhota square
                Container(
                  width: width * 0.025,
                  height: width * 0.025,
                  color: squareColor,
                ),

                // Square ke neeche ki lambi line
                // (ye cards ke beech ke gap me bhi jaati hai, isliye line connected rehti hai)
                Expanded(
                  child: Container(
                    width: 2,
                    color: bottomLineColor,
                  ),
                ),
              ],
            ),
          ),

          // Line aur card ke beech ka gap
          SizedBox(width: lineGap),
// RIGHT: white card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: cardGap),

              child: Builder(
                builder: (context) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(width * 0.025),

                    onTap: stepNo == 'Step 2'
                        ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const DocumentsPage(),
                        ),
                      );
                    }
                        : stepNo == 'Step 3'
                        ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const ContractPage(),
                        ),
                      );
                    }
                        : null,

                    child: buildStepCard(
                      width: width,
                      height: height,
                      stepNo: stepNo,
                      title: title,
                      subtitle: subtitle,
                      showButton: showButton,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // White card (halka shadow = ubhra hua)
  Widget buildStepCard({
    required double width,
    required double height,
    required String stepNo,
    required String title,
    required String subtitle,
    required bool showButton,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.016,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(width * 0.025),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000), // halka black
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stepNo,
            style: TextStyle(
              fontSize: width * 0.034,
              color: greyText,
            ),
          ),
          SizedBox(height: height * 0.005),
          Text(
            title,
            style: TextStyle(
              fontSize: width * 0.039,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            SizedBox(height: height * 0.005),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: width * 0.033,
                color: greyText,
              ),
            ),
          ],
          if (showButton) ...[
            SizedBox(height: height * 0.012),
            buildProceedButton(width, height),
          ],
        ],
      ),
    );
  }

  // Black "Proceed >" button
  Widget buildProceedButton(double width, double height) {
    // Builder se is function ko apna context mil jata hai
    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RestaurantInfo()),
            );
          },
          child: Container(
            width: width * 0.42,
            height: height * 0.05,
            padding: EdgeInsets.symmetric(horizontal: width * 0.04),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(width * 0.020),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Proceed',
                  style: TextStyle(
                    fontSize: width * 0.037,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.white70,
                  size: width * 0.06,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------
  // 4. Neeche FAQ + SUBMIT
  // ---------------------------------------------------------
  Widget buildBottomPart(double width, double height) {
    return Container(
      color: pageBgColor,
      padding: EdgeInsets.fromLTRB(
        width * 0.05,
        height * 0.01,
        width * 0.05,
        height * 0.03,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'If You need any help ',
                  style: TextStyle(
                    fontSize: width * 0.03,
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
                      fontSize: width * 0.04,
                      fontWeight: FontWeight.w700,
                      color: orangeColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: height * 0.018),
            SizedBox(
              width: double.infinity,
              height: height * 0.06,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: submit par kya hoga
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: orangeColor,
                  elevation: 6,
                  shadowColor: Colors.black54,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(width * 0.025),
                  ),
                ),
                child: Text(
                  'SUBMIT',
                  style: TextStyle(
                    fontSize: width * 0.040,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// WAVE LINES - header ke piche ki design
// ---------------------------------------------------------
class WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Safed halki line
    final whitePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xB3FFFFFF);

    // Halki orange line
    final orangePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x33F08A24);

    // 4 curved lines, har ek thodi neeche shift hoti hai
    for (int i = 0; i < 4; i++) {
      final double shift = size.height * 0.07 * i;

      final path = Path();
      path.moveTo(0, size.height * 0.35 + shift);
      path.quadraticBezierTo(
        size.width * 0.30, size.height * 0.00 + shift,
        size.width * 0.60, size.height * 0.40 + shift,
      );
      path.quadraticBezierTo(
        size.width * 0.85, size.height * 0.65 + shift,
        size.width, size.height * 0.25 + shift,
      );

      canvas.drawPath(path, i.isEven ? whitePaint : orangePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}