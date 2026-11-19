import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';
import 'newProduct7.dart';

class NewProductSixScreen extends StatefulWidget {
  final String productId;
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  const NewProductSixScreen({
    super.key,
    required this.productId,
    this.onBack,
    this.onNext,
  });

  @override
  State<NewProductSixScreen> createState() => _NewProductSixScreenState();
}

class _NewProductSixScreenState extends State<NewProductSixScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F2);
  final Color borderColor = const Color(0xFFE6E0DA);

  // RESPONSIVE SIZING
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  final TextEditingController mrpController = TextEditingController();
  final TextEditingController sellingController = TextEditingController();
  final TextEditingController promoController = TextEditingController();
  final TextEditingController validUntilController = TextEditingController();

  final List<String> gstRates = [
    '0%',
    '5%',
    '12%',
    '18%',
    '28%',
  ];

  final List<String> discountOptions = [
    '0',
    '5',
    '10',
    '15',
    '20',
    '25',
    '30',
    '40',
    '50',
  ];

  String selectedGst = '';
  String? selectedDiscount;
  bool isSavingPriceTax = false;

  @override
  void dispose() {
    mrpController.dispose();
    sellingController.dispose();
    promoController.dispose();
    validUntilController.dispose();
    super.dispose();
  }

  // SAVE PRODUCT PRICE & TAX API
  Future<void> savePriceTax() async {
    if (isSavingPriceTax) return;

    final mrpValue = double.tryParse(mrpController.text.trim());
    final sellingValue = double.tryParse(sellingController.text.trim());

    if (mrpValue == null || mrpValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid MRP')),
      );
      return;
    }

    if (sellingValue == null || sellingValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Selling Price')),
      );
      return;
    }

    if (sellingValue > mrpValue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selling Price cannot be greater than MRP')),
      );
      return;
    }

    final userProvider = context.read<UserProvider>();
    final String? token = userProvider.bearerToken;
    final int? partnerId = int.tryParse(userProvider.profileId.toString());
    final int? productId = int.tryParse(widget.productId);

    if (token == null || token.isEmpty || partnerId == null || productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Partner ID, Product ID or token is missing')),
      );
      return;
    }

    final String? apiDate = _getApiDate();
    if (validUntilController.text.trim().isNotEmpty && apiDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid date')),
      );
      return;
    }

    final promotionalValue = promoController.text.trim().isEmpty
        ? null
        : double.tryParse(promoController.text.trim());

    if (promoController.text.trim().isNotEmpty && promotionalValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Promotional Price')),
      );
      return;
    }

    if (promotionalValue != null && promotionalValue > sellingValue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Promotional Price cannot be greater than Selling Price')),
      );
      return;
    }

    final requestBody = {
      'partner_id': partnerId,
      'product_id': productId,
      'mrp': mrpValue,
      'selling_price': sellingValue,
      'discount_percentage': discountPercent.round(),
      'gst_rate': gstPercent.round(),
      'promotional_price': promotionalValue,
      'valid_until': apiDate,
    };

    setState(() {
      isSavingPriceTax = true;
    });

    try {
      final response = await http.post(
        Uri.parse('https://dizitalcodes.com/api/v1/fashion/product-price-tax'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('PRICE TAX REQUEST: ${jsonEncode(requestBody)}');
      debugPrint('PRICE TAX STATUS: ${response.statusCode}');
      debugPrint('PRICE TAX RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['message']?.toString() ??
                  'Product pricing and tax saved successfully',
            ),
          ),
        );

        if (widget.onNext != null) {
          widget.onNext!();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewProductSevenScreen( productId: widget.productId.toString()),
            ),
          );
        }
      } else {
        final message = responseData is Map
            ? responseData['message']?.toString() ?? 'Unable to save product pricing and tax'
            : 'Unable to save product pricing and tax';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      }
    } catch (e) {
      debugPrint('PRICE TAX ERROR: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Something went wrong. Please try again.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSavingPriceTax = false;
        });
      }
    }
  }

  // UI DATE dd-MM-yyyy TO API DATE yyyy-MM-dd
  String? _getApiDate() {
    final value = validUntilController.text.trim();
    if (value.isEmpty) return null;

    final parts = value.split('-');
    if (parts.length != 3) return null;

    return '${parts[2]}-${parts[1]}-${parts[0]}';
  }

  // CALCULATIONS
  double get mrp => double.tryParse(mrpController.text) ?? 0;

  double get selling =>
      double.tryParse(sellingController.text) ?? 0;

  double get gstPercent =>
      double.tryParse(selectedGst.replaceAll('%', '')) ?? 0;

  double get discountPercent {
    if (mrp > 0 && selling > 0 && selling <= mrp) {
      return (mrp - selling) / mrp * 100;
    }
    return 0;
  }

  double get gstAmount => selling * gstPercent / 100;

  double get finalPrice => selling + gstAmount;

  String fmt(double value) {
    return value % 1 == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  // DATE PICKER
  Future<void> pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: orange,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final d = picked.day.toString().padLeft(2, '0');
      final m = picked.month.toString().padLeft(2, '0');

      setState(() {
        validUntilController.text = '$d-$m-${picked.year}';
      });
    }
  }

  // SECTION HEADING
  Widget buildSectionHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pricing & Taxes',
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),

        SizedBox(height: v(5)),

        Text(
          'Set your product pricing and tax details',
          style: TextStyle(
            fontSize: s(14),
            fontWeight: FontWeight.w500,
            color: Colors.grey,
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

  // STEP INDICATOR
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
                    color: index < 6 ? orange : Colors.white,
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
                      index < 6 ? Colors.white : Colors.black,
                    ),
                  ),
                ),

                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: index < 5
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

  // COMMON LABEL
  Widget buildLabel(
      String text, {
        bool required = false,
      }) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: text,
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),

          if (required)
            TextSpan(
              text: '*',
              style: TextStyle(
                fontSize: s(16),
                fontWeight: FontWeight.w500,
                color: Colors.red,
              ),
            ),
        ],
      ),
    );
  }

  // INPUT DECORATION
  InputDecoration buildDecoration({
    required String label,
    required String hint,
    bool required = false,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      label: buildLabel(
        label,
        required: required,
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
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

  // AMOUNT FIELD
  Widget buildAmountField({
    required String label,
    required TextEditingController controller,
    bool required = false,
    ValueChanged<String>? onChanged,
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
            RegExp(r'^\d*\.?\d{0,2}'),
          ),
        ],
        style: TextStyle(
          fontSize: s(14),
          color: Colors.black,
        ),
        onChanged: (value) {
          if (onChanged != null) {
            onChanged(value);
          }
          setState(() {});
        },
        decoration: buildDecoration(
          label: label,
          hint: 'Enter Amount...',
          required: required,
        ),
      ),
    );
  }

  // DISCOUNT DROPDOWN
  Widget buildDiscountDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedDiscount,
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
        'Enter Discount ...',
        style: TextStyle(
          fontSize: s(14),
          color: Colors.grey,
        ),
      ),
      decoration: buildDecoration(
        label: 'Discount(% in Percent)',
        hint: '',
      ),
      items: discountOptions.map((value) {
        return DropdownMenuItem(
          value: value,
          child: Text(
            '$value%',
            style: TextStyle(fontSize: s(14)),
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          selectedDiscount = value;

          // MRP ho to selling price auto-calculate
          if (mrp > 0) {
            final d = double.parse(value);
            sellingController.text =
                fmt(mrp * (1 - d / 100));
          }
        });
      },
    );
  }

  // GST BUTTON
  Widget buildGstButton(String title) {
    final bool isSelected = selectedGst == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGst = title;
        });
      },
      child: Container(
        height: v(38),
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
          style: TextStyle(
            fontSize: s(14),
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // PRICE SUMMARY ROW
  Widget buildSummaryRow(
      String title,
      String value, {
        Color color = Colors.black,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // PRICE SUMMARY
  Widget buildPriceSummary() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F0E1),
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(
          color: const Color(0xFFE3DFBD),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                color: orange,
                size: s(25),
              ),

              SizedBox(width: s(5)),

              Text(
                'PRICE SUMMERY',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ],
          ),

          SizedBox(height: v(10)),

          buildSummaryRow('MRP', '₹${fmt(mrp)}'),

          buildSummaryRow(
            'Selling Price',
            '₹${fmt(selling)}',
          ),

          buildSummaryRow(
            'Discount',
            '${discountPercent.toStringAsFixed(0)}%',
            color: Colors.green.shade700,
          ),

          buildSummaryRow(
            'GST',
            '₹${fmt(gstAmount)}',
          ),

          buildSummaryRow(
            'Final Price',
            '₹${fmt(finalPrice)}',
          ),
        ],
      ),
    );
  }

  // WHITE CARD WITH SHADOW
  Widget buildCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(10)),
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

  // BOTTOM BUTTONS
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
                onPressed: widget.onBack ??
                        () => Navigator.pop(context),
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
                  'BACK',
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
                onPressed: isSavingPriceTax ? null : savePriceTax,
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),
                child: isSavingPriceTax
                    ? SizedBox(
                  width: s(20),
                  height: s(20),
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(
                  'NEXT',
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
          onPressed: widget.onBack ??
                  () => Navigator.pop(context),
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
                horizontal: s(17),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionHeading(),

                  SizedBox(height: v(25)),

                  // CARD 1 : PRICING
                  buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: v(10)),

                        Row(
                          children: [
                            Expanded(
                              child: buildAmountField(
                                label: 'MRP(₹)',
                                controller: mrpController,
                                required: true,
                              ),
                            ),

                            SizedBox(width: s(10)),

                            Expanded(
                              child: buildAmountField(
                                label: 'Selling Price (₹)',
                                controller: sellingController,
                                required: true,
                                onChanged: (_) {
                                  selectedDiscount = null;
                                },
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: v(20)),

                        buildDiscountDropdown(),

                        SizedBox(height: v(20)),

                        Row(
                          children: [
                            Text(
                              'GST Rate',
                              style: TextStyle(
                                fontSize: s(16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            Text(
                              '*',
                              style: TextStyle(
                                fontSize: s(16),
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: v(10)),

                        Row(
                          children: List.generate(
                            gstRates.length,
                                (index) {
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: index == gstRates.length - 1
                                        ? 0
                                        : s(5),
                                  ),
                                  child: buildGstButton(
                                    gstRates[index],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        SizedBox(height: v(5)),
                      ],
                    ),
                  ),

                  SizedBox(height: v(15)),

                  // CARD 2 : ADDITIONAL PRICING
                  buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Additional Pricing',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(20)),

                        buildAmountField(
                          label: 'Promotional Price(₹)',
                          controller: promoController,
                        ),

                        SizedBox(height: v(20)),

                        SizedBox(
                          height: v(45),
                          child: TextField(
                            controller: validUntilController,
                            readOnly: true,
                            onTap: pickDate,
                            style: TextStyle(
                              fontSize: s(14),
                              color: Colors.black,
                            ),
                            decoration: buildDecoration(
                              label: 'Valid until',
                              hint: 'dd-mm-yyyy',
                              suffixIcon: Icon(
                                Icons.calendar_month_outlined,
                                color: orange,
                                size: s(20),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: v(20)),

                        buildPriceSummary(),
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
