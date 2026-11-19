import 'package:flutter/material.dart';
import 'storeInfoScreen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class FashionPageScreen extends StatefulWidget {
  final String? bearerToken;
  final String? partnerId;

  const FashionPageScreen({
    super.key,
    this.bearerToken,
    this.partnerId,
  });

  @override
  State<FashionPageScreen> createState() => _FashionPageScreenState();
}

class _FashionPageScreenState extends State<FashionPageScreen> {
  bool isSubmitting = false;

  static const Color bgColor = Color(0xFFF2F2F2);
  static const Color orange = Color(0xFFF58220);
  static const Color textColor = Color(0xFF383838);

  Future<void> beginOnboarding() async {
    final token = widget.bearerToken?.trim();
    final partnerId = int.tryParse(widget.partnerId ?? '');
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Authentication token is missing."),
        ),
      );
      return;
    }
    if (partnerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Fashion profile ID is missing."),
        ),
      );
      return;
    }
    setState(() {
      isSubmitting = true;
    });
    try {
      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/partner-service',
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'partner_id': partnerId,
          'role_id': 11,
        }),
      );
      debugPrint('Partner Service Status: ${response.statusCode}');
      debugPrint('Partner Service Response: ${response.body}');

      final result = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result is Map &&
          result['success'] == true) {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const StoreInformationScreen(),
          ),
        );
      } else {
        throw Exception(
          result is Map
              ? result['message']?.toString() ?? 'Request failed'
              : 'Invalid server response',
        );
      }
    } catch (e) {
      debugPrint('Partner Service Error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to begin onboarding: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 42),

                      const Center(
                        child: Text(
                          "Start your onboarding Process",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF555555),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Make your Fashion Accessories Ready in\n24 Hours",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                          height: 1.15,
                        ),
                      ),

                      const SizedBox(height: 22),

                      const Center(
                        child: Text(
                          "Fast Track Your Growth with HotSpot\nAccelerator",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFF6D00),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Information card
                      Container(
                        width: 375,
                        padding: const EdgeInsets.fromLTRB(
                          18, 17, 18, 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.10),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Easy Form Filling Process",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              "You can keep the Following handy",
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF555555),
                              ),
                            ),

                            const SizedBox(height: 15),

                            SizedBox(
                              width: 50,
                              child: Divider(
                                height: 3,
                                thickness: 3,
                                color: orange,
                              ),
                            ),

                            const SizedBox(height: 15),

                            _buildListItem("PAN Number"),
                            _buildListItem("GST Number"),
                            _buildListItem(
                              "Bank Details (Account & IFSC)",
                            ),
                            _buildListItem("Products Menu"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 35),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {},
                              child: const Text(
                                "Click here to know more",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFFF6D00),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            GestureDetector(
                              onTap: () {},
                              child: const Text(
                                "Subject to Terms & Conditions",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFFF6D00),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            const SizedBox(height: 135),

                            const Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: "If you need any help ",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF555555),
                                    ),
                                  ),
                                  TextSpan(
                                    text: "FAQs",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFFFF6D00),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 45),

                      // button
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: isSubmitting
                              ? null
                              : () {
                            debugPrint("LET'S BEGIN CLICKED");
                            beginOnboarding();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: Colors.black26,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "LET'S BEGIN",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _buildListItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.square,
            size: 9,
            color: Color(0xFFF58220),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF555555),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
