import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'homePageScreen.dart';
import 'signupScreen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color bgColor = Color(0xFFFFF7F0);
  static const Color orange = Color(0xFFF07F1D);
  static const Color borderColor = Color(0xFFE6E0DA);

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  Future<void> login() async {
    final number = phoneController.text.trim();
    final password = passwordController.text.trim();

    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(number)) {
      showMessage("Enter a valid 10-digit mobile number.");
      return;
    }

    if (password.isEmpty) {
      showMessage("Please enter your password.");
      return;
    }

    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      const String fcmKey = ".m,mnkjfjfjkgfffdrtr4";

      final response = await http.post(
        Uri.parse('https://dizitalcodes.com/api/v1/fashion/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'role_id': 11,
          'contact': number,
          'password': password,
          'fcm_key': fcmKey,
        }),
      );

      debugPrint('LOGIN API STATUS: ${response.statusCode}');
      debugPrint('LOGIN API RESPONSE: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 && decoded['success'] == true) {
        final data = decoded['data'];

        final String partnerId = data['partner_id'].toString();
        final String token = data['token'].toString();
        final String mobile = data['contact'].toString();
        final String storeName = data['store_name']?.toString() ?? '';

        // Login data save in UserProvider
        context.read<UserProvider>().setLoginData(
          profileId: partnerId,
          bearerToken: token,
          mobileNumber: mobile,
          ownerName: storeName,
        );

        debugPrint('LOGIN PARTNER ID: $partnerId');
        debugPrint('LOGIN TOKEN RECEIVED: ${token.isNotEmpty}');
        debugPrint('LOGIN SUCCESS');

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePageScreen(),
          ),
        );
      } else {
        if (!mounted) return;

        showMessage(
          decoded['message']?.toString() ?? 'Login failed. Please try again.',
        );
      }
    } catch (e) {
      debugPrint('LOGIN API ERROR: $e');

      if (!mounted) return;

      showMessage('Something went wrong. Please try again.');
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
    final size = MediaQuery.of(context).size;

    final double sw = (size.width / 411).clamp(0.85, 1.25);
    final double sh = (size.height / 890).clamp(0.80, 1.20);

    double s(double value) => value * sw;
    double v(double value) => value * sh;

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
              height: size.height * 0.35,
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
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  s(20),
                  v(16),
                  s(20),
                  v(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: v(15)),

                    // Image
                    Center(
                      child: SizedBox(
                        height: v(165),
                        width: s(165),
                        child: ClipOval(
                          child: Image.asset(
                            "assets/images/otp_image.png",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: v(25)),

                    Text(
                      "Welcome Back",
                      style: TextStyle(
                        fontSize: s(23),
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: v(5)),

                    Text(
                      "Login to your account using your mobile number and password.",
                      style: TextStyle(
                        fontSize: s(13),
                        height: 1.5,
                        color: Colors.black87,
                      ),
                    ),

                    SizedBox(height: v(25)),

                    // Mobile Number
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        counterText: "",
                        hintText: "Enter Mobile Number",
                        hintStyle: TextStyle(
                          fontSize: s(16),
                        ),
                        prefixIcon: const Icon(
                          Icons.smartphone_rounded,
                          color: Color(0xFF555555),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: v(14),
                          horizontal: s(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: const BorderSide(
                            color: borderColor,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: const BorderSide(
                            color: orange,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: v(20)),

                    // Password
                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        hintText: "Enter Password",
                        hintStyle: TextStyle(
                          fontSize: s(16),
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Color(0xFF555555),
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.grey,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: v(14),
                          horizontal: s(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: const BorderSide(
                            color: borderColor,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: const BorderSide(
                            color: orange,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: v(240)),

                    // LOGIN Button
                    SizedBox(
                      width: double.infinity,
                      height: v(45),
                      child: ElevatedButton(
                        onPressed: isLoading ? null : login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(s(10)),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          "LOGIN",
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: v(20)),

                    // Sign Up
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: TextStyle(
                              fontSize: s(14),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const SignupScreen(),
                                ),
                              );
                            },
                            child: Text(
                              "Sign Up",
                              style: TextStyle(
                                fontSize: s(15),
                                color: orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: v(14)),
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
