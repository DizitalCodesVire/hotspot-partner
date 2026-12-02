
import 'package:flutter/material.dart';
import 'submition.dart';
import 'package:flutter/services.dart';
// ============================================================
// COLORS
// ============================================================

const Color contractBg = Color(0xFFF3F3F3);
const Color contractText = Color(0xFF333333);
const Color contractGrey = Color(0xFF888888);
const Color contractOrange = Color(0xFFF08A24);

// ============================================================
// CONTRACT PAGE
// ============================================================

class ContractPage extends StatefulWidget {
  const ContractPage({super.key});

  @override
  State<ContractPage> createState() => _ContractPageState();
}

class _ContractPageState extends State<ContractPage> {

  bool isAgreed = false;

  double get width => MediaQuery.of(context).size.width;
  double get height => MediaQuery.of(context).size.height;

  // ==========================================================
  // MAIN BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {

    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),

        child: Scaffold(
      backgroundColor: contractBg,

          body: Container(
          width: double.infinity,
          height: double.infinity,
            margin: EdgeInsets.only(
              left: width * 0.035,
              right: width * 0.035,
              bottom: height * 0.008,
            ),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(width * 0.035),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: Column(
            children: [

              // TOP HANDLE
              SizedBox(height: height * 0.018),

              Container(
                width: width * 0.12,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDADADA),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              SizedBox(height: height * 0.018),

              // PAGE TITLE
              Text(
                'Partner Contract',
                style: TextStyle(
                  fontSize: width * 0.042,
                  fontWeight: FontWeight.w700,
                  color: contractText,
                ),
              ),

              SizedBox(height: height * 0.035),

              // CONTRACT CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.045,
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      buildParagraph(
                        'Lorem ipsum dolor sit amet, consectetur '
                            'adipiscing elit, sed do eiusmod tempor '
                            'incididunt ut labore et dolore magna aliqua. '
                            'Ut enim ad minim veniam, quis nostrud '
                            'exercitation ullamco laboris nisi ut aliquip '
                            'ex ea commodo consequat. Duis aute irure dolor '
                            'in reprehenderit in voluptate velit esse cillum '
                            'dolore eu fugiat nulla pariatur. Excepteur sint '
                            'occaecat cupidatat non proident, sunt in culpa '
                            'qui officia deserunt mollit anim id est laborum.',
                      ),

                      SizedBox(height: height * 0.035),

                      buildParagraph(
                        'Lorem ipsum dolor sit amet, consectetur '
                            'adipiscing elit, sed do eiusmod tempor '
                            'incididunt ut labore et dolore magna aliqua. '
                            'Ut enim ad minim veniam, quis nostrud '
                            'exercitation ullamco laboris nisi ut aliquip '
                            'ex ea commodo consequat. Duis aute irure dolor '
                            'in reprehenderit in voluptate velit esse cillum '
                            'dolore eu fugiat nulla pariatur. Excepteur sint '
                            'occaecat cupidatat non proident, sunt in culpa '
                            'qui officia deserunt mollit anim id est laborum.',
                      ),

                      SizedBox(height: height * 0.035),

                      buildParagraph(
                        'Lorem ipsum dolor sit amet, consectetur '
                            'adipiscing elit, sed do eiusmod tempor '
                            'incididunt ut labore et dolore magna aliqua.',
                      ),

                      SizedBox(height: height * 0.025),
                    ],
                  ),
                ),
              ),

              // BOTTOM LEFT CHECKBOX
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.035,
                  vertical: height * 0.015,
                ),

                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFFF0F0F0),
                    ),
                  ),
                ),

                child: Row(
                  children: [

                    SizedBox(
                      width: width * 0.065,
                      height: width * 0.065,

                      child: Checkbox(
                        value: isAgreed,

                        activeColor: contractOrange,
                        checkColor: Colors.white,

                        side: const BorderSide(
                          color: Color(0xFFBDBDBD),
                          width: 1.3,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3),
                        ),

                        materialTapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,

                        onChanged: (value) {

                          if (value == true) {

                            setState(() {
                              isAgreed = true;
                            });

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const SubmitionPage(),
                              ),
                            );
                          }
                        },
                      ),
                    ),

                    SizedBox(width: width * 0.015),

                    Expanded(
                      child: Text(
                        'I agree to the Partner Contract',
                        style: TextStyle(
                          fontSize: width * 0.031,
                          fontWeight: FontWeight.w500,
                          color: contractText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // CONTRACT PARAGRAPH
  // ==========================================================

  Widget buildParagraph(String text) {

    return Text(
      text,
      textAlign: TextAlign.left,

      style: TextStyle(
        fontSize: width * 0.032,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: contractText,
      ),
    );
  }
}
