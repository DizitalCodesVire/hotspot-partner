import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'verifyOtp.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static const Color bgColor = Color(0xFFFFF7F0);
  static const Color orange = Color(0xFFF07F1D);
  static const Color borderColor = Color(0xFFE6E0DA);

  final TextEditingController phoneController = TextEditingController();
  final List<TextEditingController> otpControllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(4, (_) => FocusNode());

  bool agreeTerms = true;
  bool isLoading = false;

  bool get canVerify => agreeTerms && otpControllers.every((c) => c.text.isNotEmpty);

  String maskedNumber = "xxxx";

  @override
  void dispose() {
    phoneController.dispose();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final node in otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  Future<void> sendOTP() async {
    final String number = phoneController.text.trim();

    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(number)) {
      showMessage('Enter a valid 10-digit mobile number.');
      return;
    }

    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/sign-up',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contact': int.parse(number),
          'role_id': 11,
        }),
      );
      debugPrint('SIGNUP RESPONSE: ${response.body}');
      debugPrint('SIGNUP URL: /api/v1/fashion/sign-up');
      debugPrint('SIGNUP STATUS: ${response.statusCode}');

      final dynamic result = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result is Map &&
          result['success'] == true &&
          result['data'] is Map) {
        final data = result['data'];

        final String? receivedOTP =
        data['otp']?.toString().trim();

        final int? signupId =
        int.tryParse(data['id']?.toString() ?? '');

        final String? roleId =
        data['role_id']?.toString();

        if (signupId == null) {
          showMessage('Signup ID missing in API response.');
          return;
        }

        if (receivedOTP == null ||
            !RegExp(r'^\d{4}$').hasMatch(receivedOTP)) {
          showMessage('Valid OTP missing in API response.');
          return;
        }

        debugPrint('SIGNUP ID: $signupId');
        debugPrint('ROLE ID: $roleId');
        debugPrint('SIGNUP OTP LENGTH: ${receivedOTP.length}');
        debugPrint('SIGNUP OTP RECEIVED: true');

        setState(() {
          maskedNumber = number.substring(6);
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyOtpScreen(
              contactNumber: number,
              receivedOTP: receivedOTP,
              signupId: signupId,
              roleId: roleId,
            ),
          ),
        );
      } else {
        final String message =
        result is Map && result['message'] != null
            ? result['message'].toString()
            : 'Unable to send OTP.';

        showMessage(message);
      }
    } catch (e) {
      debugPrint('Sign-up API error: $e');

      if (!mounted) return;

      showMessage('Network error. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.35,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: 0.25,
                    child: Image.asset(
                      "assets/images/map.png",
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00FFF7F0),
                          Color(0x66FFF7F0),
                          Color(0xFFFFF7F0),
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 15),
                        Center(
                          child: SizedBox(
                            height: 165,
                            width: 165,
                            child: ClipOval(
                              child: Image.asset(
                                "assets/images/otp_image.png",
                                height: 180,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          "Get Started Free",
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Create your account using your mobile number.",
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: InputDecoration(
                            counterText: "",
                            hintText: "Enter Mobile Number",
                            hintStyle: const TextStyle(fontSize: 16),
                            prefixIcon: const Icon(
                              Icons.smartphone_rounded,
                              color: Color(0xFF555555),
                            ),
                            // prefixText: "+91  ",
                            // prefixStyle: const TextStyle(
                            //   color: Colors.black87,
                            //   fontSize: 16,
                            //   fontWeight: FontWeight.w500,
                            // ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: borderColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: orange,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : sendOTP,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                            height: 21,
                            width: 21,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : const Text(
                            "SEND OTP",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 14),
                            children: [
                              const TextSpan(
                                text: "Already Registered? ",
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.baseline,
                                baseline: TextBaseline.alphabetic,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    "Login",
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: orange,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: const [
                          Expanded(
                            child: Divider(color: borderColor),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              "Or login with",
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          Expanded(
                            child: Divider(color: borderColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            showMessage("Google Login clicked");
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            side: const BorderSide(color: borderColor),
                            minimumSize: const Size(124, 46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: SizedBox(
                            height: 25,
                            width: 25,
                            child: Image.asset(
                              "assets/images/Google.png",
                            ),
                          ),
                          label: const Text(
                            "Google",
                            style: TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
