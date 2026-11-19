import 'package:flutter/material.dart';
import 'storeDetailScreen.dart';
import 'storeDocumentScreen.dart';
import 'brandDetails.dart';
import 'submitPageScreen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

class StoreInformationScreen extends StatefulWidget {
  const StoreInformationScreen({super.key});

  @override
  State<StoreInformationScreen> createState() => _StoreInformationScreenState();
}

class _StoreInformationScreenState extends State<StoreInformationScreen> {
  static const Color orange = Color(0xFFF58220);
  static const Color bgColor = Color(0xFFF2F2F2);
  static const Color textColor = Color(0xFF383838);
  static const Color grey = Color(0xFFCCCCCC);

  int currentStep = 1;
  int? selectedStep = 0;

// Track all 4 completed steps
  final List<bool> completedSteps = [
    false,
    false,
    false,
    false,
  ];

  final List<String> steps = [
    "Store Information",
    "Store Documents",
    "Brand Details",
    "Partner Contract",
  ];

  Future<bool> acceptPartnerContract() async {
    try {
      final userProvider = context.read<UserProvider>();

      final token = userProvider.bearerToken;
      final partnerId = int.tryParse(userProvider.profileId ?? '');

      if (token == null || token.isEmpty || partnerId == null) {
        debugPrint('CONTRACT ACCEPT ERROR: Missing token or partner ID');
        return false;
      }

      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/fashion-contract',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'partner_id': partnerId,
          'partner_contract': 1,
        }),
      );

      debugPrint('CONTRACT ACCEPT STATUS: ${response.statusCode}');
      debugPrint('CONTRACT ACCEPT RESPONSE: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 && decoded['success'] == true) {
        final data = decoded['data'];

        final int contractStatus =
            int.tryParse(data['partner_contract'].toString()) ?? 0;

        final String approvalStatus = data['status'].toString();

        debugPrint('PARTNER CONTRACT: $contractStatus');
        debugPrint('PARTNER APPROVAL STATUS: $approvalStatus');

        if (contractStatus == 1) {
          return true;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decoded['message']?.toString() ?? 'Contract acceptance failed',
          ),
        ),
      );

      return false;
    } catch (e) {
      debugPrint('CONTRACT ACCEPT ERROR: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );

      return false;
    }
  }

  Future<bool?> _showPartnerContractSheet() async {
    bool agreeTerms = false;
    bool agreePrivacy = false;

    // GET CONTRACT API
    List<String> contractTexts = [];

    try {
      final token = context.read<UserProvider>().bearerToken;

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found');
      }

      const String url =
          'https://dizitalcodes.com/api/v1/fashion/fashion-get-contract';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('CONTRACT API STATUS: ${response.statusCode}');
      debugPrint('CONTRACT API RESPONSE: ${response.body}');

      final decoded = jsonDecode(response.body);

      debugPrint('CONTRACT API SUCCESS: ${decoded['success']}');

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        final List<dynamic> data = decoded['data'] ?? [];

        contractTexts = data
            .map((item) => item['contract']?.toString() ?? '')
            .where((text) => text.isNotEmpty)
            .toList();
      } else {
        throw Exception(
          decoded['message'] ?? 'Unable to fetch contract',
        );
      }
    } catch (e) {
      debugPrint('CONTRACT API ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load partner contract.'),
          ),
        );
      }

      return null;
    }

    if (!mounted) return null;

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return FractionallySizedBox(
              heightFactor: 0.86,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      Container(
                        width: 80,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),

                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          "Partner Contract",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // API CONTRACT CONTENT
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          child: Column(
                            children: contractTexts.map((contract) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 24,
                                ),
                                child: Text(
                                  contract,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    height: 1.5,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      // FIRST CHECKBOX
                      Row(
                        children: [
                          Checkbox(
                            value: agreeTerms,
                            activeColor: orange,
                            onChanged: (value) async {
                              setSheetState(() {
                                agreeTerms = value ?? false;
                              });

                              if (agreeTerms && agreePrivacy) {
                                final accepted = await acceptPartnerContract();

                                if (accepted && sheetContext.mounted) {
                                  Navigator.pop(sheetContext, true);
                                }
                              }
                            },
                          ),
                          const SizedBox(width: 15),
                          const Expanded(
                            child: Text(
                              "Agree with terms & Conditions",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // SECOND CHECKBOX
                      Row(
                        children: [
                          Checkbox(
                            value: agreePrivacy,
                            activeColor: orange,
                            onChanged: (value) async {
                              setSheetState(() {
                                agreePrivacy = value ?? false;
                              });

                              if (agreeTerms && agreePrivacy) {
                                final accepted = await acceptPartnerContract();

                                if (accepted && sheetContext.mounted) {
                                  Navigator.pop(sheetContext, true);
                                }
                              }
                            },
                          ),
                          const SizedBox(width: 15),
                          const Expanded(
                            child: Text(
                              "Agree with Privacy Policy",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> openStep(int index) async {

    if (index > 0 && !completedSteps[index - 1]) {
      return;
    }

    bool? completed;

    switch (index) {
      case 0:
        completed = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => const StoreInfoScreen(),
          ),
        );
        break;

      case 1:
        completed = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => const StoreDocumentsScreen(),
          ),
        );
        break;

      case 2:
        completed = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => const BrandDetailsScreen(),
          ),
        );
        break;

      case 3:
        completed = await _showPartnerContractSheet();
        break;
    }

    if (!mounted) return;

    if (completed == true) {
      setState(() {
        completedSteps[index] = true;
        currentStep = index + 2;
      });
    }
  }

  Widget _buildProceedButton(int index) {
    return SizedBox(
      width: 170,
      height: 45,
      child: ElevatedButton(
        onPressed: () => openStep(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: completedSteps[index]
              ? Colors.black
              : const Color(0xFFCCCCCC),
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('Proceed', style: TextStyle(fontSize: 16)),
            Icon(
              Icons.chevron_right,
              size: 25,
              color: Colors.white70,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        toolbarHeight: 52,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: textColor,
            size: 25,
          ),
        ),
        title: const Text(
          "Store Information",
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        titleSpacing: 0,
      ),

      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [

                    SizedBox(
                        height: 164,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Background image
                            Image.asset(
                              "assets/images/backImage.png",
                              fit: BoxFit.cover,
                            ),

                            // Gradient overlay
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x66FBE6D3),
                                    Color(0xCCF2F2F2),
                                  ],
                                ),
                              ),
                            ),

                            // Oval behind illustration
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 219,
                                height: 66,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFE8D1),
                                  borderRadius: BorderRadius.all(
                                    Radius.elliptical(100, 50),
                                  ),
                                ),
                              ),
                            ),

                            // Store illustration on top
                            Center(
                              child: Image.asset(
                                "assets/images/store.png",
                                width: 139,
                                height: 130,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        )
                    ),

                    const SizedBox(height: 10),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "Add information & finish\nonboarding you",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: textColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Lorem ipsum dolor site amet dummy para",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF888888),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: 50,
                      child: Divider(
                        height: 3,
                        thickness: 3,
                        color: orange,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Step timeline and cards
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: List.generate(
                          steps.length,
                              (index) => _buildStep(index),
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // FAQs
                    GestureDetector(
                      onTap: () {
                        // Open FAQs screen
                      },
                      child: const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: "If You need any help ",
                              style: TextStyle(
                                color: Color(0xFF666666),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            TextSpan(
                              text: "FAQs",
                              style: TextStyle(
                                color: Color(0xFFFF6D00),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom submit button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 13, 22),
              child: SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: currentStep > steps.length
                      ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SubmitPageScreen(),
                      ),
                    );
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "SUBMIT",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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

  Widget _buildStep(int index) {
    final bool isActive = index < currentStep;
    final bool isFirst = index == 0;
    final bool isLast = index == steps.length - 1;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 1),
                // Square for each card
                Container(
                  width: 8,
                  height: 8,
                  color: (index == 0 || index < currentStep)
                      ? orange
                      : grey,
                ),
                // Connecting line
                Expanded(
                  child: Container(
                    width: 2,
                    color: index < currentStep
                        ? orange
                        : grey,
                  ),
                ),
                // Extra 5th square
                if (isLast)
                  Container(
                    width: 10,
                    height: 10,
                    color: currentStep >= steps.length
                        ? orange
                        : grey,
                  ),
              ],
            ),
          ),

          // Step card
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                setState(() {
                  selectedStep = index;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Step ${index + 1}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF999999),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      steps[index],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),

                    // Existing first-step description
                    if (index == 0) ...[
                      const SizedBox(height: 10),
                      const Text(
                        "Location, Owner",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],

                    // Selected card par hi Proceed button
                    if (selectedStep == index) ...[
                      const SizedBox(height: 10),
                      _buildProceedButton(index),
                    ],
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
