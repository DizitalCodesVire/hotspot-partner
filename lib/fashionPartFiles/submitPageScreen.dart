import 'package:flutter/material.dart';

class SubmitPageScreen extends StatelessWidget {
  const SubmitPageScreen({super.key});

  static const Color orange = Color(0xFFF58220);

  double s(BuildContext context, double value) {
    final width = MediaQuery.of(context).size.width;
    return value * (width / 411).clamp(0.85, 1.25);
  }

  double v(BuildContext context, double value) {
    final height = MediaQuery.of(context).size.height;
    return value * (height / 890).clamp(0.80, 1.20);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Back button
            Positioned(
              top: v(context, 8),
              left: s(context, 8),
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(
                  Icons.arrow_back,
                  color: const Color(0xFF383838),
                  size: s(context, 25),
                ),
              ),
            ),

            // Center illustration and text
            Transform.translate(
              offset: Offset(0, -v(context, 110)),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: s(context, 24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        "assets/images/finalSubmit.png",
                        width: s(context, 303),
                        height: v(context, 202),
                        fit: BoxFit.contain,
                      ),

                      SizedBox(height: v(context, 15)),

                      Text(
                        "Your Documents are submitted\nsuccessfully",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: s(context, 18),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF383838),
                        ),
                      ),

                      SizedBox(height: v(context, 20)),

                      Text(
                        "Waiting for Approval",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: s(context, 16),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Back to Login button
            Positioned(
              left: s(context, 15),
              right: s(context, 15),
              bottom: v(context, 20),
              child: SizedBox(
                height: v(context, 45),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(
                      context,
                          (route) => route.isFirst,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        s(context, 10),
                      ),
                    ),
                  ),
                  child: Text(
                    "BACK TO LOGIN",
                    style: TextStyle(
                      fontSize: s(context, 16),
                      fontWeight: FontWeight.w700,
                    ),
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
