
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================
// COLORS
// ============================================================

const Color orangeColor = Color(0xFFF08A24);
const Color darkText = Color(0xFF222222);
const Color greyText = Color(0xFF888888);
const Color pageBgColor = Colors.white;

// ============================================================
// SUBMITION PAGE
// ============================================================

class SubmitionPage extends StatelessWidget {
  const SubmitionPage({super.key});

  @override
  Widget build(BuildContext context) {

    // MEDIA QUERY
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),

      child: Scaffold(
        backgroundColor: pageBgColor,

        body: SafeArea(
          child: Column(
            children: [

              // =================================================
              // BACK ARROW
              // =================================================

              Align(
                alignment: Alignment.centerLeft,

                child: Padding(
                  padding: EdgeInsets.only(
                    left: width * 0.045,
                    top: height * 0.012,
                  ),

                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Icon(
                      Icons.arrow_back,
                      color: darkText,
                      size: width * 0.065,
                    ),
                  ),
                ),
              ),

              // =================================================
              // MAIN CONTENT
              // =================================================

              Expanded(
                child: Column(
                  children: [

                    // IMAGE
                    SizedBox(
                      height: height * 0.10,
                    ),

                    Image.asset(
                      'assets/images2/submit.png',

                      width: width * 0.43,
                      height: height * 0.20,

                      fit: BoxFit.contain,

                      errorBuilder: (context, error, stackTrace) {
                        return SizedBox(
                          width: width * 0.43,
                          height: height * 0.20,

                          child: Icon(
                            Icons.task_alt,
                            color: orangeColor,
                            size: width * 0.22,
                          ),
                        );
                      },
                    ),

                    SizedBox(
                      height: height * 0.055,
                    ),

                    // =================================================
                    // SUCCESS HEADING
                    // =================================================

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.08,
                      ),

                      child: Text(
                        'Your Documents are submitted\nsuccessfully',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: width * 0.039,
                          fontWeight: FontWeight.w700,
                          color: darkText,
                          height: 1.35,
                        ),
                      ),
                    ),

                    SizedBox(
                      height: height * 0.035,
                    ),

                    // =================================================
                    // WAITING FOR APPROVAL
                    // =================================================

                    Text(
                      'Waiting for Approval',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: width * 0.034,
                        fontWeight: FontWeight.w400,
                        color: greyText,
                      ),
                    ),
                  ],
                ),
              ),

              // =================================================
              // BACK TO LOGIN BUTTON
              // =================================================

              Padding(
                padding: EdgeInsets.fromLTRB(
                  width * 0.045,
                  height * 0.012,
                  width * 0.045,
                  height * 0.025,
                ),

                child: SizedBox(
                  width: double.infinity,
                  height: height * 0.058,

                  child: ElevatedButton(

                    onPressed: () {

                      // Login page par wapas jana
                      Navigator.popUntil(
                        context,
                            (route) => route.isFirst,
                      );
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: orangeColor,
                      foregroundColor: Colors.white,

                      elevation: 4,
                      shadowColor: Colors.black26,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          width * 0.018,
                        ),
                      ),
                    ),

                    child: Text(
                      'BACK TO LOGIN',

                      style: TextStyle(
                        fontSize: width * 0.034,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.3,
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
}
