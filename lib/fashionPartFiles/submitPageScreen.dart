import 'package:flutter/material.dart';

class SubmitPageScreen extends StatelessWidget {
  const SubmitPageScreen({super.key});

  static const Color orange = Color(0xFFF58220);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: Color(0xFF383838),
                  size: 25,
                ),
              ),
            ),

            // Center illustration and text
        Transform.translate(
          offset: const Offset(0, -110),
           child:  Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/images/finalSubmit.png",
                      width: 303,
                      height: 202,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                     "Your Documents are submitted\nsuccessfully",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF383838),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Waiting for Approval",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF999999),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ),

            // Back to Login button - bottom
            Positioned(
              left: 15,
              right: 15,
              bottom: 20,
              child: SizedBox(
                height: 45,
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
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "BACK TO LOGIN",
                    style: TextStyle(
                      fontSize: 16,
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
