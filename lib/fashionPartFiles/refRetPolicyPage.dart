import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RefundReturnPolicyPage extends StatelessWidget {
  const RefundReturnPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    final double screenWidth = media.size.width;
    final double screenHeight = media.size.height;

    double s(double value) =>
        value * (screenWidth / 411).clamp(0.85, 1.25);

    double v(double value) =>
        value * (screenHeight / 890).clamp(0.80, 1.20);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.10),
        toolbarHeight: v(56),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leadingWidth: s(45),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(25),
          ),
        ),

        titleSpacing: 0,
        title: Text(
          'Refund & Return Policy',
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
          padding: EdgeInsets.fromLTRB(
            s(15),
            v(15),
            s(15),
            v(25),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // BANNER OUTER AREA
              SizedBox(
                width: double.infinity,
                height: v(166),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // BANNER RECTANGLE
                    Positioned(
                      top: v(16),
                      left: 0,
                      right: 0,
                      child: Container(
                        height: v(150),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(s(10)),
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFF634D58),
                              Color(0xFF92726A),
                              Color(0xFF57382F),
                            ],
                            stops: [0.0, 0.5981, 1.0],
                          ),
                          image: const DecorationImage(
                            image: AssetImage(
                              'assets/images/PolicyImage.png',
                            ),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.10),
                              blurRadius: s(10),
                              offset: Offset(0, v(5)),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // BANNER TEXT
                            Positioned(
                              left: s(36),
                              top: v(27),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Easy to Return\nHassle Free',
                                    style: TextStyle(
                                      fontSize: s(18),
                                      height: 1.2,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),

                                  SizedBox(height: v(30)),

                                  Text(
                                    'Shop with Confidence',
                                    style: TextStyle(
                                      fontSize: s(13),
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // GIRL IMAGE
                    Positioned(
                      right: s(2),
                      top: 0,
                      width: s(145),
                      height: v(166),
                      child: Image.asset(
                        'assets/images/r&r (3).png',
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: v(15)),

              // RETURN WINDOW + CONDITIONS CARD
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
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: s(9),
                      offset: Offset(0, v(4)),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // RETURN WINDOW ROW
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: s(42),
                          width: s(42),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF5ED),
                            borderRadius: BorderRadius.circular(s(10)),
                            border: Border.all(
                              color: const Color(0xFFFFD4B5),
                              width: s(1),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: s(5),
                                offset: Offset(0, v(2)),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            color: const Color(0xFFFF7900),
                            size: s(20),
                          ),
                        ),

                        SizedBox(width: s(10)),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Return Window',
                                style: TextStyle(
                                  fontSize: s(14),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),

                              SizedBox(height: v(5)),

                              Text(
                                'Return within 7 days of delivery',
                                style: TextStyle(
                                  fontSize: s(12),
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: v(10)),

                    // DASHED DIVIDER
                    CustomPaint(
                      size: Size(double.infinity, v(1)),
                      painter: DashedLinePainter(),
                    ),

                    SizedBox(height: v(10)),

                    // RETURN CONDITIONS HEADING
                    Text(
                      'Return Conditions',
                      style: TextStyle(
                        fontSize: s(15),
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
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

                    SizedBox(height: v(10)),

                    // CONDITION ITEMS
                    _conditionRow(
                      icon: Icons.check_circle_outline,
                      text: 'Product must be unused and in original condition.',
                      s: s,
                      v: v,
                    ),

                    SizedBox(height: v(10)),

                    _conditionRow(
                      icon: Icons.check_circle_outline,
                      text: 'Tags and labels must be intact',
                      s: s,
                      v: v,
                    ),

                    SizedBox(height: v(10)),

                    _conditionRow(
                      icon: Icons.check_circle_outline,
                      text: 'Original Packaging must be available',
                      s: s,
                      v: v,
                    ),
                  ],
                ),
              ),

              SizedBox(height: v(15)),

              // NON RETURNABLE ITEMS HEADING
              Text(
                'Non Returnable Items',
                style: TextStyle(
                  fontSize: s(15),
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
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

              SizedBox(height: v(10)),

              // NON RETURNABLE LIST
              _nonReturnableRow(
                'Inner-wear, Swimwear and Lingerie.',
                s,
                v,
              ),

              SizedBox(height: v(10)),

              _nonReturnableRow(
                'Personal care and beauty products.',
                s,
                v,
              ),

              SizedBox(height: v(10)),

              _nonReturnableRow(
                'Customised or made to order items.',
                s,
                v,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // RETURN CONDITION ROW
  Widget _conditionRow({
    required IconData icon,
    required String text,
    required double Function(double) s,
    required double Function(double) v,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: s(20),
          color: const Color(0xFFFF7900),
        ),

        SizedBox(width: s(10)),

        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: s(13),
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // NON RETURNABLE ROW
  Widget _nonReturnableRow(
      String text,
      double Function(double) s,
      double Function(double) v,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.cancel_outlined,
          color: const Color(0xFFFF2929),
          size: s(20),
        ),

        SizedBox(width: s(10)),

        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: s(13),
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

// DASHED DIVIDER PAINTER
class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD9D9D9)
      ..strokeWidth = 1;

    const double dashWidth = 3;
    const double dashSpace = 3;

    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );

      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
