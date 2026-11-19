import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'createProfileScreen.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String contactNumber;
  final String? receivedOTP;
  final int signupId;
  final String? roleId;

  const VerifyOtpScreen({
    super.key,
    required this.contactNumber,
    this.receivedOTP,
    required this.signupId,
    this.roleId,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  static const Color bgColor = Color(0xFFFFF7F0);
  static const Color orange = Color(0xFFF07F1D);
  static const Color borderColor = Color(0xFFE6E0DA);

  final TextEditingController phoneController = TextEditingController();

  final List<TextEditingController> otpControllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(4, (_) => FocusNode());

  bool agreeTerms = true;
  bool isLoading = false;
  bool isVerified = false;

  int remainingSeconds = 30;
  Timer? countdownTimer;
  void startTimer() {
    countdownTimer?.cancel();
    setState(() {
      remainingSeconds = 30;
    });
    countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (remainingSeconds <= 1) {
          timer.cancel();
          setState(() {
            remainingSeconds = 0;
          });
        } else {
          setState(() {
            remainingSeconds--;
          });
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  bool get canVerify =>
      agreeTerms &&
          otpControllers.every((c) => c.text.isNotEmpty) &&
          !isLoading &&
          !isVerified;

  String get maskedNumber =>
      widget.contactNumber.substring(
        widget.contactNumber.length - 4,
      );

  @override
  void dispose() {
    phoneController.dispose();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final node in otpFocusNodes) {
      node.dispose();
    }
    countdownTimer?.cancel();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }


  Future<void> verifyOTP() async {
    final String code = otpControllers
        .map((controller) => controller.text.trim())
        .join();

    final String contact = widget.contactNumber.trim();

    //  Validate OTP
    if (!RegExp(r'^\d{4}$').hasMatch(code)) {
      showMessage('Please enter the complete OTP.');
      return;
    }

    //  Validate contact number
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(contact)) {
      showMessage('Please enter a valid contact number.');
      return;
    }

    //  Validate terms
    if (!agreeTerms) {
      showMessage('Please accept Terms & Conditions.');
      return;
    }

    if (isLoading) return;

    setState(() {
      isLoading = true;
    });
    try {
      final Uri url = Uri.parse(
        'https://dizitalcodes.com/api/v1/otp-match',
      );
      final Map<String, dynamic> requestBody = {
        'contact': contact,
        'otp': code,
      };
      final String? received = widget.receivedOTP?.trim();

      debugPrint('OTP VERIFY CALLED');
      debugPrint('OTP URL: ${url.path}');
      debugPrint('CONTACT TYPE: ${requestBody['contact'].runtimeType}');
      debugPrint('OTP TYPE: ${requestBody['otp'].runtimeType}');
      debugPrint('CONTACT LENGTH: ${contact.length}');
      debugPrint('OTP LENGTH: ${code.length}');
      debugPrint(
        'LOCAL OTP MATCH: ${received != null && received == code}',
      );
      debugPrint('SIGNUP ID: ${widget.signupId}');
      debugPrint(
        'SIGNUP OTP AVAILABLE: ${received?.isNotEmpty ?? false}',
      );

      debugPrint('REQUEST BODY: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('OTP STATUS: ${response.statusCode}');

      if (!mounted) return;

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        debugPrint('OTP API returned invalid JSON.');
        showMessage('Invalid response from server.');
        return;
      }

      if (decoded is! Map) {
        showMessage('Invalid response from server.');
        return;
      }

      final bool success = decoded['success'] == true;
      final String message = decoded['message']?.toString() ?? '';

      debugPrint('OTP API SUCCESS FLAG: $success');
      debugPrint('OTP API MESSAGE: $message');

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          !success) {
        showMessage(
          message.isNotEmpty ? message : 'OTP verification failed.',
        );
        return;
      }

      final dynamic data = decoded['data'];

      if (data is! Map) {
        showMessage('Invalid verification data from server.');
        return;
      }

      final String token = data['token']?.toString().trim() ?? '';

      if (token.isEmpty) {
        showMessage(
          'OTP verified, but authentication token is missing. '
              'Please contact support.',
        );
        return;
      }
      setState(() {
        isVerified = true;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CreateProfileScreen(
            mobileNumber: contact,
            profileId: widget.signupId,
            bearerToken: token,
          ),
        ),
      );
    } catch (e) {
      debugPrint('OTP verification API error: $e');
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

  void onOTPChanged(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }
    setState(() {
      isVerified = false;
    });
  }

  Widget otpBox(int index) {
    return SizedBox(
      width: 52,
      height: 50,
      child: TextField(
        controller: otpControllers[index],
        focusNode: otpFocusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          counterText: "",
          hintText: "_",
          hintStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: orange,
              width: 1.5,
            ),
          ),
        ),
        onChanged: (value) => onOTPChanged(value, index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      resizeToAvoidBottomInset: true,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 8, 13, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: isLoading ? null : verifyOTP,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: orange,
                    disabledForegroundColor: Colors.white,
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
                      : Text(
                    isVerified ? "VERIFIED" : "VERIFY",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),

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
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                    const SizedBox(height: 8),
                    const Text(
                      "Enter Verification Code",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "We've sent you a code to verify your Mobile Number",
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.9,
                      ),
                    ),
                    Text(
                      "+91 xxx xxx $maskedNumber",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        height: 1.9,
                      ),
                    ),
                    const SizedBox(height: 10,),
                    // otp 4 digit

                    if (widget.receivedOTP != null) ...[
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(
                              text: "Your OTP is: ",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: widget.receivedOTP!,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF07F1D),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: List.generate(4, (index) {
                        return Padding(
                          padding: EdgeInsets.only(
                            right: index == 3 ? 0 : 10,
                          ),
                          child: otpBox(index),
                        );
                      }),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      remainingSeconds > 0
                          ? '$remainingSeconds Sec'
                          : '00 Sec',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF888888),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        const Text(
                          "Don’t get the OTP ",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF333333),
                          ),
                        ),
                        GestureDetector(
                          onTap: remainingSeconds == 0 && !isLoading
                              ? () {
                            showMessage(
                              "Resend OTP API endpoint is required.",
                            );
                          }
                              : null,
                          child: const Text(
                            "Resend",
                            style: TextStyle(
                              fontSize: 16,
                              color: orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
