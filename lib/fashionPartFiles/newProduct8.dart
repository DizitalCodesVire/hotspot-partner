import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'newProduct9.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../user_provider.dart';

class NewProductEightScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String productId;

  const NewProductEightScreen({
    super.key,
    this.onBack,
    this.onNext,
    required this.productId,
  });

  @override
  State<NewProductEightScreen> createState() => _NewProductEightScreenState();
}

class _NewProductEightScreenState extends State<NewProductEightScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F7);
  final Color borderColor = const Color(0xFFE6E0DA);

  // ---------------- MediaQuery Responsive Helpers ----------------
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) => value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) => value * (screenHeight / 890).clamp(0.80, 1.20);

  // ---------------- Text Controllers ----------------
  final TextEditingController weightController = TextEditingController();
  final TextEditingController lengthController = TextEditingController();
  final TextEditingController widthController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();

  List<String> serviceablePinCodes = [];
  bool isSaving = false;

  // ---------------- Dispatch Time ----------------
  final List<String> dispatchTimes = [
    'Same Day',
    '1 Day',
    '2 Days',
    '3 Days',
    '5 Days',
    '7 Days',
  ];

  String? selectedDispatchTime;

  // ---------------- Fulfilment Mode ----------------
  String selectedFulfilment = 'Partner Delivery';

  // ---------------- Return & Exchange Switches ----------------
  bool returnEligible = true;
  bool exchangeEligible = true;
  bool returnWindow = false;
  bool sevenDayReturn = true;

  @override
  void dispose() {
    weightController.dispose();
    lengthController.dispose();
    widthController.dispose();
    heightController.dispose();
    pinCodeController.dispose();
    super.dispose();
  }

  // ---------------- Step Indicator ----------------
  Widget buildStepIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Row(
        children: List.generate(9, (index) {
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: s(30),
                  height: s(30),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index < 8 ? orange : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: s(4),
                        offset: Offset(0, v(2)),
                      ),
                    ],
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: s(13),
                      fontWeight: FontWeight.w600,
                      color:
                      index < 8 ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: index < 7
                          ? orange
                          : const Color(0xFFD8D8DC),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ---------------- Section Heading ----------------
  Widget buildSectionHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery & Return',
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: v(5)),
        Text(
          'Set Shipping and return Policy',
          style: TextStyle(
            fontSize: s(14),
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: v(5)),
        SizedBox(
          width: s(50),
          child: Divider(
            height: v(3),
            thickness: v(3),
            color: orange,
          ),
        ),
      ],
    );
  }

  // ---------------- Common Label ----------------
  Widget buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: s(16),
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
    );
  }

  // ---------------- TextField Decoration ----------------
  InputDecoration buildDecoration({
    required String label,
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      label: buildLabel(label),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelStyle: TextStyle(
        color: Colors.black,
        fontSize: s(16),
        fontWeight: FontWeight.w500,
      ),
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: s(14),
        color: Colors.grey,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(
        horizontal: s(12),
        vertical: v(10),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s(10)),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s(10)),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s(10)),
        borderSide: BorderSide(color: orange),
      ),
    );
  }

  // ---------------- Package TextField ----------------
  Widget buildPackageField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return SizedBox(
      height: v(45),
      child: TextField(
        controller: controller,
        cursorColor: orange,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(r'[0-9.]'),
          ),
        ],
        style: TextStyle(
          fontSize: s(14),
          color: Colors.black,
        ),
        decoration: buildDecoration(
          label: label,
          hint: hint,
        ),
      ),
    );
  }

  // ---------------- Dispatch Dropdown ----------------
  Widget buildDispatchDropdown() {
    return SizedBox(
      height: v(45),
      child: DropdownButtonFormField<String>(
        value: selectedDispatchTime,
        isExpanded: true,
        icon: Icon(
          Icons.keyboard_arrow_down,
          color: Colors.grey,
          size: s(24),
        ),
        style: TextStyle(
          fontSize: s(14),
          color: Colors.black,
        ),
        hint: Text(
          'Select',
          style: TextStyle(
            fontSize: s(14),
            color: Colors.grey,
          ),
        ),
        decoration: buildDecoration(
          label: 'Dispatch Time',
          hint: '',
        ),
        items: dispatchTimes.map((value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(fontSize: s(14)),
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            selectedDispatchTime = value;
          });
        },
      ),
    );
  }

  // ---------------- Fulfilment Mode ----------------
  Widget buildFulfilmentButton(String title) {
    final bool isSelected = selectedFulfilment == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFulfilment = title;
          });
        },
        child: Container(
          height: v(37),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(s(10)),
            border: Border.all(
              color: isSelected ? Colors.black : borderColor,
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Pin Code ----------------
  Widget buildPinCodeSection() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: v(45),
            child: TextField(
              controller: pinCodeController,
              cursorColor: orange,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: TextStyle(
                fontSize: s(14),
                color: Colors.black,
              ),
              decoration: buildDecoration(
                label: 'Serviceable Pin Code',
                hint: 'Enter Pin Code ...',
              ).copyWith(
                counterText: '',
              ),
            ),
          ),
        ),
        SizedBox(width: s(10)),
        SizedBox(
          height: v(44),
          width: s(61),
          child: ElevatedButton(
            onPressed: () {
              final pinCode = pinCodeController.text.trim();
              if (pinCode.length != 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid 6 digit pin code'),
                  ),
                );
                return;
              }

              if (serviceablePinCodes.contains(pinCode)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pin code already added'),
                  ),
                );
                return;
              }

              setState(() {
                serviceablePinCodes.add(pinCode);
                pinCodeController.clear();
              });

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pin code added successfully'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(s(10)),
              ),
            ),
            child: Text(
              'Check',
              style: TextStyle(
                fontSize: s(14),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Return Switch ----------------
  Widget buildReturnSwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SizedBox(
      height: v(40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          Transform.scale(
            scale: 0.65,
            alignment: Alignment.centerRight,
            child: Switch(
              value: value,
              onChanged: onChanged,
              thumbColor:
              WidgetStateProperty.resolveWith((states) {
                return states.contains(WidgetState.selected)
                    ? orange
                    : Colors.grey.shade400;
              }),
              trackColor:
              WidgetStateProperty.all(Colors.white),
              trackOutlineColor:
              WidgetStateProperty.resolveWith((states) {
                return states.contains(WidgetState.selected)
                    ? orange
                    : Colors.grey.shade400;
              }),
              materialTapTargetSize:
              MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- White Card ----------------
  Widget buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: s(8),
            offset: Offset(0, v(3)),
          ),
        ],
      ),
      child: child,
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<void> saveDeliveryReturn() async {
    final userProvider = context.read<UserProvider>();

    final String? partnerId = userProvider.profileId;
    final String? token = userProvider.bearerToken;

    final int? partnerIdValue = int.tryParse(partnerId ?? '');
    final int? productIdValue = int.tryParse(widget.productId);

    if (partnerIdValue == null) {
      showMessage('Partner ID not found. Please login again.');
      return;
    }

    if (token == null || token.isEmpty) {
      showMessage('Authentication token not found.');
      return;
    }

    if (productIdValue == null) {
      showMessage('Invalid Product ID.');
      return;
    }

    if (weightController.text.trim().isEmpty ||
        lengthController.text.trim().isEmpty ||
        widthController.text.trim().isEmpty ||
        heightController.text.trim().isEmpty) {
      showMessage('Please enter all package details.');
      return;
    }

    if (selectedDispatchTime == null) {
      showMessage('Please select dispatch time.');
      return;
    }

    if (serviceablePinCodes.isEmpty) {
      showMessage('Please add at least one serviceable pin code.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // STEP 8: DELIVERY AND RETURN API

      final requestBody = {
        'partner_id': partnerIdValue,
        'product_id': productIdValue,

        'weight': double.tryParse(
          weightController.text.trim(),
        ) ?? 0.0,

        'product_length': double.tryParse(
          lengthController.text.trim(),
        ) ?? 0.0,

        'width': double.tryParse(
          widthController.text.trim(),
        ) ?? 0.0,

        'product_height': double.tryParse(
          heightController.text.trim(),
        ) ?? 0.0,

        'dispatch_time': selectedDispatchTime,
        'fulfillment_mode': selectedFulfilment,

        'serviceable_pin_codes': serviceablePinCodes,

        'return_eligible': returnEligible,
        'exchange_eligible': exchangeEligible,
        'return_window': returnWindow ? 1 : 0,
        'seven_day_return': sevenDayReturn,
      };

      debugPrint(
        'DELIVERY RETURN REQUEST: ${jsonEncode(requestBody)}',
      );

      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/product-delivery-return',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('DELIVERY RETURN STATUS: ${response.statusCode}');
      debugPrint('DELIVERY RETURN RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          responseData['success'] != true) {
        if (!mounted) return;

        showMessage(
          responseData['message']?.toString() ??
              'Delivery and return saving failed.',
        );
        return;
      }

      // STEP 8 STATUS CHECK
      final int? step8Status = int.tryParse(
        responseData['data']?['product_step_status']?.toString() ?? '',
      );

      debugPrint('STEP 8 PRODUCT STATUS: $step8Status');

      // Step 8 status must be 8
      if (step8Status != 8) {
        if (!mounted) return;

        showMessage(
          'Step 8 save verification failed. Status: $step8Status',
        );
        return;
      }

      // COMPLETE PRODUCT DATA PROVIDER MEIN SAVE
      if (responseData['data'] is! Map) {
        if (!mounted) return;

        showMessage('Product preview data not received.');
        return;
      }

      final Map<String, dynamic> savedProductData =
      Map<String, dynamic>.from(responseData['data']);

      userProvider.setProductPreviewData(savedProductData);

      debugPrint('STEP 8 SAVED SUCCESSFULLY');
      debugPrint('PRODUCT PREVIEW DATA SAVED');
      debugPrint(
        'PRODUCT PREVIEW DATA: ${jsonEncode(userProvider.productPreviewData)}',
      );
      debugPrint(
        'PRODUCT IMAGES: ${userProvider.productImages}',
      );

      if (!mounted) return;

      showMessage('Delivery and return details saved successfully.');

      // STEP 9 SCREEN OPEN
      if (widget.onNext != null) {
        widget.onNext!();
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NewProductNineScreen(
              productId: widget.productId,
            ),
          ),
        );
      }

    } catch (e) {
      debugPrint('PRODUCT SAVE ERROR: $e');

      if (mounted) {
        showMessage('Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // ---------------- Bottom Buttons ----------------
  Widget buildBottomButtons() {
    return Container(
      color: background,
      padding: EdgeInsets.fromLTRB(
        s(14),
        v(15),
        s(14),
        v(70),
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: v(45),
              child: OutlinedButton(
                onPressed:
                widget.onBack ?? () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),
                child: Text(
                  "BACK",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: s(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: s(10)),
          Expanded(
            child: SizedBox(
              height: v(45),
              child: ElevatedButton(
                onPressed: isSaving ? null : saveDeliveryReturn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),
                child: isSaving
                    ? SizedBox(
                  height: s(20),
                  width: s(20),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(
                  "NEXT",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: s(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Main Build ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        leading: IconButton(
          onPressed:
          widget.onBack ?? () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(24),
          ),
        ),
        title: Text(
          'New Products',
          style: TextStyle(
            color: Colors.black,
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Column(
        children: [
          SizedBox(height: v(15)),

          buildStepIndicator(),

          SizedBox(height: v(20)),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: s(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionHeading(),

                  SizedBox(height: v(25)),

                  // ---------------- PACKAGE DETAILS CARD ----------------
                  buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Package Details',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(15)),

                        Row(
                          children: [
                            Expanded(
                              child: buildPackageField(
                                label: 'Weight (kg)',
                                hint: 'Enter weight...',
                                controller: weightController,
                              ),
                            ),
                            SizedBox(width: s(10)),
                            Expanded(
                              child: buildPackageField(
                                label: 'Length (cm)',
                                hint: 'Enter length...',
                                controller: lengthController,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: v(15)),

                        Row(
                          children: [
                            Expanded(
                              child: buildPackageField(
                                label: 'Width (cm)',
                                hint: 'Enter width...',
                                controller: widthController,
                              ),
                            ),
                            SizedBox(width: s(10)),
                            Expanded(
                              child: buildPackageField(
                                label: 'Height (cm)',
                                hint: 'Enter height...',
                                controller: heightController,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: v(15)),

                        buildDispatchDropdown(),

                        SizedBox(height: v(25)),

                        Text(
                          'Fulfilment Mode',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(10)),

                        Row(
                          children: [
                            buildFulfilmentButton('Store Delivery'),
                            SizedBox(width: s(5)),
                            buildFulfilmentButton('Partner Delivery'),
                            SizedBox(width: s(5)),
                            buildFulfilmentButton('Courier'),
                          ],
                        ),

                        SizedBox(height: v(20)),

                        Text(
                          'Delivery',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(15)),

                        buildPinCodeSection(),
                      ],
                    ),
                  ),

                  SizedBox(height: v(25)),

                  // ---------------- RETURN & EXCHANGE CARD ----------------
                  buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              color: const Color(0xFFFF9A50),
                              size: s(20),
                            ),
                            SizedBox(width: s(5)),
                            Text(
                              'Return & Exchange',
                              style: TextStyle(
                                fontSize: s(15),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: v(10)),

                        buildReturnSwitch(
                          title: 'Return Eligible',
                          value: returnEligible,
                          onChanged: (value) {
                            setState(() {
                              returnEligible = value;
                            });
                          },
                        ),

                        buildReturnSwitch(
                          title: 'Exchange Eligible',
                          value: exchangeEligible,
                          onChanged: (value) {
                            setState(() {
                              exchangeEligible = value;
                            });
                          },
                        ),

                        buildReturnSwitch(
                          title: 'Return Window',
                          value: returnWindow,
                          onChanged: (value) {
                            setState(() {
                              returnWindow = value;
                            });
                          },
                        ),

                        buildReturnSwitch(
                          title: '7 Day Return',
                          value: sevenDayReturn,
                          onChanged: (value) {
                            setState(() {
                              sevenDayReturn = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: v(15)),
                ],
              ),
            ),
          ),
          buildBottomButtons(),
        ],
      ),
    );
  }
}
