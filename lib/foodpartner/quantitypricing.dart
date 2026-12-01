import 'package:flutter/material.dart';
import 'itemtiming.dart';
import 'package:provider/provider.dart';
import '../user_provider2.dart';
// ============================================================
// COLORS (yahin se saare colors change kar sakte ho)
// ============================================================

const Color kOrange = Color(0xFFFF7900);
const Color kText = Color(0xFF242424);
const Color kSubText = Color(0xFF858585);
const Color kBorder = Color(0xFFE5E5E5);

// Packaging bottom sheet ke colors
const Color kNoteBg = Color(0x4DEDB423); // upar wale note ka beige color
const Color kTableHeaderBg = Color(0xFFE0D9C4); // table header ka color
const Color kTableGreyRow = Color(0xFFF0F0F0); // table ki grey row
const Color kTableLine = Color(0xFFDADADA); // table ki lines

class AdditionalPriceFormData {
  final itemPriceController = TextEditingController();
  final gstCategoryController = TextEditingController();
  final packagingController = TextEditingController();

  String? selectedQty;
  String? selectedGstPercent;
  String? selectedGstLiability;
  String? selectedPackagingPrice;
  String? selectedPackagingItemPrice;
  bool isSaved = false;

  // Form bilkul khaali hai ya nahi
  bool get isEmpty {
    return itemPriceController.text.trim().isEmpty &&
        gstCategoryController.text.trim().isEmpty &&
        selectedQty == null &&
        selectedGstPercent == null &&
        selectedGstLiability == null &&
        selectedPackagingPrice == null;
  }

  void dispose() {
    itemPriceController.dispose();
    gstCategoryController.dispose();
    packagingController.dispose();
  }
}

// ============================================================
// QUANTITY & PRICING PAGE
// ============================================================
class QuantityPricingPage extends StatefulWidget {
  final List<Map<String, dynamic>> selectedAddonsItems;

  const QuantityPricingPage({
    super.key,
    this.selectedAddonsItems = const [],
  });
  @override
  State<QuantityPricingPage> createState() => _QuantityPricingPageState();
}

class _QuantityPricingPageState extends State<QuantityPricingPage> {
  // Flow 5 step ka hai, ye page step 4 hai
  final int currentStep = 4;

  // Text fields ka data
  final itemPriceController = TextEditingController();
  final gstCategoryController = TextEditingController();
// ADDITIONAL PRICES
  final List<Map<String, dynamic>> additionalPrices = [];

  final List<AdditionalPriceFormData> additionalPriceForms = [];
  // Dropdown ki selected values (shuru mein kuch selected nahi)
  String? selectedQty;
  String? selectedGstPercent;
  String? selectedGstLiability;
  String? selectedPackagingPrice;
  String? selectedPackagingItemPrice;
  // Packaging bottom sheet ke table ka data: [Item Price, Maximum Packaging Charge]
  final List<List<String>> packagingRows = [
    ['<5', '5'],
    ['50 - 150', '7'],
    ['150 - 300', '10'],
    ['300 - 500', '15'],
    ['500 +', '20'],
  ];

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<UserProvider>().fetchQuantityTypes();
    });
  }

  @override
  void dispose() {
    itemPriceController.dispose();
    gstCategoryController.dispose();

    for (final form in additionalPriceForms) {
      form.dispose();
    }

    super.dispose();
  }
  // Screen ke size ke hisaab se chhota/bada scale
  double getScale(BuildContext context) {
    return (MediaQuery.of(context).size.width / 390)
        .clamp(0.82, 1.15)
        .toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final s = getScale(context);
    final provider = context.watch<UserProvider>();

    return Scaffold(
      backgroundColor: Colors.white,

      // ---------- Upar ka AppBar ----------
      appBar: AppBar(
        toolbarHeight: 54 * s,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: kText, size: 24 * s),
        ),
        title: Text(
          'Add New Items',
          style: TextStyle(
            color: kText,
            fontSize: 17 * s,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // ---------- Scroll hone wala content ----------
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16 * s, 20 * s, 16 * s, 20 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step 1 se 5
                    buildStepIndicator(s),

                    SizedBox(height: 18 * s),

                    // Heading
                    Text(
                      'Quantity & Pricing',
                      style: TextStyle(
                        fontSize: 17.5 * s,
                        fontWeight: FontWeight.w800,
                        color: kText,
                      ),
                    ),

                    SizedBox(height: 1 * s),

                    Text(
                      'Add your item price and Quantity  with charges',
                      style: TextStyle(fontSize: 13 * s, color: kSubText),
                    ),

                    SizedBox(height: 3 * s),
                    orangeUnderline(s),

                    SizedBox(height: 18 * s),

                    // ---------- Item Price  |  QTY ----------
                    Row(
                      children: [
                        Expanded(
                          child: buildBox(
                            label: 'Item Price',
                            isRequired: true,
                            s: s,
                            child: buildTextField(
                              controller: itemPriceController,
                              hint: 'Enter...',
                              keyboardType: TextInputType.number,
                              s: s,
                            ),
                          ),
                        ),
                        SizedBox(width: 12 * s),
                        Expanded(
                          child: buildBox(
                            label: 'QTY',
                            s: s,
                            child: buildDropdown(
                              hint: 'Select ...',
                              value: selectedQty,
                              items: provider.quantityTypes
                                  .map((item) => item['qty_type'].toString())
                                  .where((qty) {
                                return !additionalPrices.any(
                                      (price) => price['qty'] == qty,
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedQty = value;
                                });
                              },
                              s: s,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 15 * s),

                    // ---------- GST (%)  |  Packaging Price ----------
                    Row(
                      children: [
                        Expanded(
                          child: buildBox(
                            label: 'GST (%)',
                            isRequired: true,
                            s: s,
                            child: buildDropdown(
                              hint: 'Select',
                              value: selectedGstPercent,
                              items: ['0%', '5%', '12%', '18%', '28%'],
                              onChanged: (value) {
                                setState(() {
                                  selectedGstPercent = value;
                                });
                              },
                              s: s,
                            ),
                          ),
                        ),
                        SizedBox(width: 12 * s),
                        Expanded(
                          child: buildBox(
                            label: 'Packaging Price',
                            isRequired: true,
                            s: s,
                            // Dropdown ki jagah tap karne wala box,
                            // click karne pe bottom sheet khulti hai
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                openPackagingSheet(s);
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12 * s),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        selectedPackagingPrice == null
                                            ? 'Select'
                                            : '₹$selectedPackagingPrice',
                                        style: TextStyle(
                                          color: selectedPackagingPrice == null
                                              ? kSubText
                                              : kText,
                                          fontSize: 12 * s,
                                          fontWeight: selectedPackagingPrice == null
                                              ? FontWeight.normal
                                              : FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: kSubText,
                                      size: 22 * s,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 15 * s),

                    // ---------- GST Category ----------
                    buildBox(
                      label: 'GST Category',
                      isRequired: true,
                      s: s,
                      child: buildTextField(
                        controller: gstCategoryController,
                        hint: 'like (Restaurant)...',
                        s: s,
                      ),
                    ),

                    SizedBox(height: 15 * s),

                    // ---------- GST Liability ----------
                    buildBox(
                      label: 'GST Liability',
                      isRequired: true,
                      s: s,
                      child: buildDropdown(
                        hint: 'Select',
                        value: selectedGstLiability,
                        items: ['Hotspot', 'Restaurant'],
                        onChanged: (value) {
                          setState(() {
                            selectedGstLiability = value;
                          });
                        },
                        s: s,
                      ),
                    ),

                    SizedBox(height: 15 * s),
                    // ---------- ADDITIONAL PRICE FORMS ----------

                    if (additionalPriceForms.isEmpty)
                      buildAddNewPriceLink(s)
                    else
                      ...List.generate(
                        additionalPriceForms.length,
                            (index) => buildAdditionalPriceForm(
                          additionalPriceForms[index],
                          index,
                          s,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ---------- BACK aur NEXT buttons ----------
            buildBottomButtons(s),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STEP INDICATOR (1 se 5)
  // ============================================================

  Widget buildStepIndicator(double s) {
    return Row(
      children: List.generate(5, (index) {
        final step = index + 1;

        // Jo step currentStep tak hain wo orange honge
        final active = step <= currentStep;

        return Expanded(
          child: Row(
            children: [
              // Gol number wala circle
              Container(
                width: 30 * s,
                height: 30 * s,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? kOrange : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? kOrange : const Color(0xFFDADADA),
                    width: 1.3 * s,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 5 * s,
                      offset: Offset(0, 2 * s),
                    ),
                  ],
                ),
                child: Text(
                  '$step',
                  style: TextStyle(
                    fontSize: 14 * s,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : kText,
                  ),
                ),
              ),

              // Do circle ke beech ki line (last step ke baad nahi)
              if (index != 4)
                Expanded(
                  child: Container(
                    height: 2 * s,
                    color: step < currentStep
                        ? kOrange
                        : const Color(0xFFE2E2E2),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ============================================================
  // ORANGE UNDERLINE
  // ============================================================

  Widget orangeUnderline(double s) {
    return Container(
      width: 53 * s,
      height: 2 * s,
      decoration: BoxDecoration(
        color: kOrange,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  // ============================================================
  // BOX (shadow wala highlighted box + upar border pe label)
  // ============================================================

  Widget buildBox({
    required String label,
    required Widget child,
    required double s,
    bool isRequired = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Box (label ke liye upar 9 ka gap)
        Container(
          margin: EdgeInsets.only(top: 6 * s),
          height: 48 * s,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9 * s),
            border: Border.all(color: const Color(0xFFEAEAEA), width: 0.8),
            // Ye shadow box ko highlight karti hai
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 8 * s,
                offset: Offset(0, 3 * s),
              ),
            ],
          ),
          child: child,
        ),

        // Label (box ki upar wali line pe)
        Positioned(
          left: 13 * s,
          top: 1,
          child: Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 4 * s),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: TextStyle(
                      color: kText,
                      fontSize: 13 * s,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Red star
                  if (isRequired)
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12 * s,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required double s,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: kText, fontSize: 13 * s),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: kSubText, fontSize: 13 * s),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12 * s,
          vertical: 14 * s,
        ),
      ),
    );
  }

  // ============================================================
  // DROPDOWN
  // ============================================================

  Widget buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required double s,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12 * s),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          hint: Text(
            hint,
            style: TextStyle(color: kSubText, fontSize: 12 * s),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: kSubText,
            size: 22 * s,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: TextStyle(color: kText, fontSize: 12.5 * s),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
// ============================================================
// ADD NEW PACKAGING PRICE
// ============================================================


  int? getQuantityTypeId(String? qtyType) {
    if (qtyType == null) return null;

    final quantityTypes = context.read<UserProvider>().quantityTypes;

    for (final item in quantityTypes) {
      if (item['qty_type'].toString() == qtyType) {
        return int.tryParse(item['id'].toString());
      }
    }

    return null;
  }
// ============================================================
// ADD NEW PRICE LINK
// ============================================================

  Widget buildAddNewPriceLink(double s) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () {
          setState(() {
            additionalPriceForms.add(AdditionalPriceFormData());
          });
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8 * s),
          child: Text(
            '+ Add New Price',
            style: TextStyle(
              color: kOrange,
              fontSize: 12 * s,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

// ============================================================
// ADDITIONAL PRICE FORM
// ============================================================

  Widget buildAdditionalPriceForm(
      AdditionalPriceFormData data,
      int index,
      double s,
      ) {
    final provider = context.watch<UserProvider>();

    return Container(
      margin: EdgeInsets.only(top: 16 * s),
      padding: EdgeInsets.all(12 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12 * s),
        border: Border.all(color: kBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 8 * s,
            offset: Offset(0, 3 * s),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Add New Price',
              style: TextStyle(
                color: kText,
                fontSize: 17 * s,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          SizedBox(height: 16 * s),

          // ITEM PRICE + QTY
          Row(
            children: [
              Expanded(
                child: buildBox(
                  label: 'Item Price',
                  isRequired: true,
                  s: s,
                  child: buildTextField(
                    controller: data.itemPriceController,
                    hint: 'Enter...',
                    keyboardType: TextInputType.number,
                    s: s,
                  ),
                ),
              ),
              SizedBox(width: 12 * s),
              Expanded(
                child: buildBox(
                  label: 'QTY',
                  isRequired: true,
                  s: s,
                  child: buildDropdown(
                    hint: 'Select ...',
                    value: data.selectedQty,
                    items: provider.quantityTypes
                        .map((item) => item['qty_type'].toString())
                        .where((qty) {
                      if (qty == selectedQty) return false;

                      if (qty == data.selectedQty) return true;

                      return !additionalPrices.any(
                            (price) => price['qty'] == qty,
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        data.selectedQty = value;
                      });
                    },
                    s: s,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 15 * s),

          // GST + PACKAGING
          Row(
            children: [
              Expanded(
                child: buildBox(
                  label: 'GST (%)',
                  isRequired: true,
                  s: s,
                  child: buildDropdown(
                    hint: 'Select',
                    value: data.selectedGstPercent,
                    items: ['0%', '5%', '12%', '18%', '28%'],
                    onChanged: (value) {
                      setState(() {
                        data.selectedGstPercent = value;
                      });
                    },
                    s: s,
                  ),
                ),
              ),
              SizedBox(width: 12 * s),
              Expanded(
                child: buildBox(
                  label: 'Packaging Price',
                  isRequired: true,
                  s: s,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      openPackagingSheet(
                        s,
                        additionalData: data,
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12 * s),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              data.selectedPackagingPrice == null
                                  ? 'Select'
                                  : '₹${data.selectedPackagingPrice}',
                              style: TextStyle(
                                color: data.selectedPackagingPrice == null
                                    ? kSubText
                                    : kText,
                                fontSize: 12 * s,
                                fontWeight: data.selectedPackagingPrice == null
                                    ? FontWeight.normal
                                    : FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: kSubText,
                            size: 22 * s,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 15 * s),

          // GST CATEGORY
          buildBox(
            label: 'GST Category',
            isRequired: true,
            s: s,
            child: buildTextField(
              controller: data.gstCategoryController,
              hint: 'like (Restaurant)...',
              s: s,
            ),
          ),

          SizedBox(height: 15 * s),

          // GST LIABILITY
          buildBox(
            label: 'GST Liability',
            isRequired: true,
            s: s,
            child: buildDropdown(
              hint: 'Select',
              value: data.selectedGstLiability,
              items: ['Hotspot', 'Restaurant'],
              onChanged: (value) {
                setState(() {
                  data.selectedGstLiability = value;
                });
              },
              s: s,
            ),
          ),

          SizedBox(height: 12 * s),

          // ADD NEW PRICE - RIGHT SIDE

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // CANCEL - LEFT SIDE
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (data.isSaved) {
                      additionalPrices.removeWhere(
                            (item) => item['qty'] == data.selectedQty,
                      );
                    }

                    data.dispose();
                    additionalPriceForms.removeAt(index);
                  });
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10 * s),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: kOrange,
                      fontSize: 14 * s,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // ADD NEW PRICE - RIGHT SIDE
              GestureDetector(

                onTap: () {
                  // Agar ye box pehle se save hai,
                  // to naya blank box open karein.
                  if (data.isSaved) {
                    setState(() {
                      additionalPriceForms.add(AdditionalPriceFormData());
                    });
                    return;
                  }

                  // Item Price validation
                  final price = double.tryParse(
                    data.itemPriceController.text.trim(),
                  );

                  // Packaging Price
                  final packaging = double.tryParse(
                    data.selectedPackagingPrice ?? '',
                  );

                  // GST
                  final gst = double.tryParse(
                    (data.selectedGstPercent ?? '').replaceAll('%', ''),
                  );

                  // All 6 fields validation
                  if (price == null ||
                      price <= 0 ||
                      data.selectedQty == null ||
                      gst == null ||
                      packaging == null ||
                      packaging < 0 ||
                      data.gstCategoryController.text.trim().isEmpty ||
                      data.selectedGstLiability == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please fill all 6 fields correctly'),
                      ),
                    );
                    return;
                  }

                  // Duplicate QTY validation
                  if (data.selectedQty == selectedQty ||
                      additionalPrices.any(
                            (item) => item['qty'] == data.selectedQty,
                      )) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Same QTY ek se zyada baar select nahi kar sakte',
                        ),
                      ),
                    );
                    return;
                  }

                  // Save additional price and open next box
                  setState(() {
                    additionalPrices.add({
                      'price': price,
                      'qty': data.selectedQty,
                      'packaging': packaging,
                      'gst_category': data.gstCategoryController.text.trim(),
                      'gst_liability': data.selectedGstLiability,
                      'gst': gst,
                    });

                    data.isSaved = true;
                    additionalPriceForms.add(AdditionalPriceFormData());
                  });
                },

                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10 * s),
                  child: Text(
                    '+ Add New Price',
                    style: TextStyle(
                      color: kOrange,
                      fontSize: 14 * s,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }
  // ============================================================
  // PACKAGING BOTTOM SHEET (Packaging Price pe click karne par)
  // ============================================================

  void openPackagingSheet(
      double s, {
        AdditionalPriceFormData? additionalData,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // Transparent rakha hai, taaki neeche apna gradient + rounded corners laga sakein
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        // Neeche ka safe area (phone ki navigation bar ke liye)
        final bottomSpace = MediaQuery.of(sheetContext).padding.bottom;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            24 * s,
            12 * s,
            24 * s,
            24 * s + bottomSpace,
          ),
          // Upar se grey, neeche white (gradient) aur upar ke rounded corners
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFECECEC), Colors.white],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(26 * s)),
          ),
          child: Column(
            // Sheet utni hi badi hogi jitna content hai
            mainAxisSize: MainAxisSize.min,
            children: [
              // ---------- Upar ka chhota grey line ----------
              Container(
                width: 44 * s,
                height: 4 * s,
                decoration: BoxDecoration(
                  color: const Color(0xFFD0D0D0),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              SizedBox(height: 22 * s),

              // ---------- Title ----------
              Text(
                'Packaging Price',
                style: TextStyle(
                  color: kText,
                  fontSize: 17 * s,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 16 * s),

              // ---------- Beige note ----------
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 10 * s,
                  vertical: 6 * s,
                ),
                decoration: BoxDecoration(
                  color: kNoteBg,
                  borderRadius: BorderRadius.circular(5 * s),
                ),
                child: Text(
                  'Packaging charge cannot exceed ₹5 for this item',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kText, fontSize: 12.5 * s),
                ),
              ),

              SizedBox(height: 18 * s),

              // ---------- Guide heading ----------
              Text(
                'Packaging Charge Guide',
                style: TextStyle(
                  color: kText,
                  fontSize: 16 * s,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 12 * s),

              // ---------- Table ----------
              buildPackagingTable(
                s,
                sheetContext,
                additionalData: additionalData,
              ),

              SizedBox(height: 24 * s),

              // ---------- SUBMIT button ----------
              SizedBox(
                width: double.infinity,
                height: 50 * s,
                child: ElevatedButton(
                  onPressed: () {
                    // Sheet band karo
                    Navigator.pop(sheetContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: kOrange.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13 * s),
                    ),
                  ),
                  child: Text(
                    'SUBMIT',
                    style: TextStyle(
                      fontSize: 15 * s,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // PACKAGING TABLE (header + 5 rows)
  Widget buildPackagingTable(
      double s,
      BuildContext sheetContext, {
        AdditionalPriceFormData? additionalData,
      }) {
    final currentSelectedItemPrice = additionalData == null
        ? selectedPackagingItemPrice
        : additionalData.selectedPackagingItemPrice;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10 * s),
        border: Border.all(color: kTableLine, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8 * s,
            offset: Offset(0, 3 * s),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10 * s),
        child: Column(
          children: [
            buildPackagingRow(
              first: 'ITEM PRICE (₹)',
              second: 'MAXIMUM PACKAGING\nCHARGE (₹)',
              isHeader: true,
              bgColor: const Color(0xFFD8D4C0),
              s: s,
            ),

            for (int i = 0; i < packagingRows.length; i++)
              buildPackagingRow(
                first: packagingRows[i][0],
                second: packagingRows[i][1],
                isHeader: false,
                bgColor: currentSelectedItemPrice == packagingRows[i][0]
                    ? const Color(0xFFFFE5D1)
                    : (i % 2 == 0 ? Colors.white : kTableGreyRow),
                isSelected: currentSelectedItemPrice == packagingRows[i][0],
                onTap: () {
                  setState(() {
                    if (additionalData == null) {
                      selectedPackagingItemPrice = packagingRows[i][0];
                      selectedPackagingPrice = packagingRows[i][1];
                    } else {
                      additionalData.selectedPackagingItemPrice =
                      packagingRows[i][0];
                      additionalData.selectedPackagingPrice =
                      packagingRows[i][1];
                    }
                  });

                  Navigator.pop(sheetContext);
                },
                s: s,
              ),
          ],
        ),
      ),
    );
  } // ============================================================
  // TABLE KI EK ROW (do column)
  // ============================================================
  Widget buildPackagingRow({
    required String first,
    required String second,
    required bool isHeader,
    required Color bgColor,
    required double s,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    final style = TextStyle(
      color: kText,
      fontSize: (isHeader ? 12.5 : 14) * s,
      fontWeight: isHeader
          ? FontWeight.w700
          : FontWeight.w500,
    );

    return Material(
      color: bgColor,
      child: InkWell(
        onTap: isHeader ? null : onTap,
        splashColor: kOrange.withValues(alpha: 0.12),
        highlightColor: kOrange.withValues(alpha: 0.06),
        child: Container(
          height: (isHeader ? 60 : 48) * s,
          decoration: BoxDecoration(
            border: Border(
              bottom: const BorderSide(
                color: kTableLine,
                width: 0.5,
              ),
              left: isSelected
                  ? BorderSide(color: kOrange, width: 3 * s)
                  : BorderSide.none,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: kTableLine,
                        width: 0.9,
                      ),
                    ),
                  ),
                  child: Text(first, style: style),
                ),
              ),

              Expanded(
                child: Container(
                  alignment: isHeader
                      ? Alignment.center
                      : Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12 * s,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          second,
                          textAlign: isHeader
                              ? TextAlign.center
                              : TextAlign.left,
                          style: style,
                        ),
                      ),

                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: kOrange,
                          size: 17 * s,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// ============================================================
// NEXT dabane par bhare hue (unsaved) forms ko auto-save karna
// ============================================================
// - Khaali form  -> ignore (skip)
// - Pehle se saved form -> skip
// - Bhara hua form -> validate karke additionalPrices me add
// Sab sahi ho to true, koi galti ho to snackbar dikhake false

  bool saveUnsavedAdditionalForms() {
    for (final form in additionalPriceForms) {
      // Saved ya khaali form ko chhod do
      if (form.isSaved || form.isEmpty) continue;

      final price = double.tryParse(form.itemPriceController.text.trim());
      final packaging = double.tryParse(form.selectedPackagingPrice ?? '');
      final gst = double.tryParse(
        (form.selectedGstPercent ?? '').replaceAll('%', ''),
      );

      // Saari 6 fields check
      if (price == null ||
          price <= 0 ||
          form.selectedQty == null ||
          gst == null ||
          packaging == null ||
          packaging < 0 ||
          form.gstCategoryController.text.trim().isEmpty ||
          form.selectedGstLiability == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please complete the additional price form'),
          ),
        );
        return false;
      }

      // Duplicate QTY check
      if (form.selectedQty == selectedQty ||
          additionalPrices.any((item) => item['qty'] == form.selectedQty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Same QTY ek se zyada baar select nahi kar sakte'),
          ),
        );
        return false;
      }

      // Sab sahi hai, to save kar do
      setState(() {
        additionalPrices.add({
          'price': price,
          'qty': form.selectedQty,
          'packaging': packaging,
          'gst_category': form.gstCategoryController.text.trim(),
          'gst_liability': form.selectedGstLiability,
          'gst': gst,
        });

        form.isSaved = true;
      });
    }

    return true;
  }

// ============================================================
// MENU PRICING API SUBMIT
// ============================================================

  Future<void> submitPricing() async {
    // BHARE HUE ADDITIONAL FORMS AUTO-SAVE (khaali form ignore hoga)
    if (!saveUnsavedAdditionalForms()) {
      return;
    }

    // ITEM PRICE VALIDATION
    if (itemPriceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Item Price')),
      );
      return;
    }

    // PACKAGING PRICE VALIDATION
    if (selectedPackagingPrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Packaging Price')),
      );
      return;
    }

    // GST VALIDATION
    if (selectedGstPercent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select GST (%)')),
      );
      return;
    }

    if (gstCategoryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter GST Category')),
      );
      return;
    }

    if (selectedGstLiability == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select GST Liability')),
      );
      return;
    }
    if (selectedQty == null ||
        getQuantityTypeId(selectedQty) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select QTY')),
      );
      return;
    }
    final mainPrice = double.tryParse(
      itemPriceController.text.trim(),
    );

    final mainPackaging = double.tryParse(
      selectedPackagingPrice!,
    );

    final gstValue = double.tryParse(
      selectedGstPercent!.replaceAll('%', ''),
    );

    if (mainPrice == null || mainPackaging == null || gstValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values')),
      );
      return;
    }

    // API PRICES LIST
    final List<Map<String, dynamic>> prices = [];
// DUPLICATE QTY VALIDATION

    final Set<String> selectedQtyValues = {};

    final mainQtyValue = selectedQty;

    if (mainQtyValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select valid QTY')),
      );
      return;
    }

    selectedQtyValues.add(mainQtyValue);

    for (final item in additionalPrices) {
      final additionalQtyValue = item['qty']?.toString();

      if (additionalQtyValue == null || additionalQtyValue.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select valid additional QTY')),
        );
        return;
      }

      if (selectedQtyValues.contains(additionalQtyValue)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Same QTY ek se zyada baar select nahi kar sakte'),
          ),
        );
        return;
      }

      selectedQtyValues.add(additionalQtyValue);
    }
    // MAIN PRICE
    prices.add({
      'price': mainPrice,
      'qty': selectedQty,
      'packaging': mainPackaging,
      'gst_category': gstCategoryController.text.trim(),
      'gst_liability': selectedGstLiability!,
      'gst': gstValue,
    });

    // ADDITIONAL PRICES
    for (final item in additionalPrices) {
      prices.add({
        'price': item['price'],
        'qty': item['qty'],
        'packaging': item['packaging'],
        'gst_category': item['gst_category'],
        'gst_liability': item['gst_liability'],
        'gst': item['gst'],
      });
    }

    final provider = context.read<UserProvider>();

    final success = await provider.saveMenuPricing(
      prices: prices,
    );

    if (!mounted) return;

    if (success) {
      debugPrint('Menu Pricing Saved Successfully');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ItemTimingPage(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.pricingErrorMessage ?? 'Pricing save failed',
          ),
        ),
      );
    }
  }
  // ============================================================
  // BOTTOM BUTTONS (BACK / NEXT)
  // ============================================================

  Widget buildBottomButtons(double s) {
    return Container(
      padding: EdgeInsets.fromLTRB(16 * s, 12 * s, 16 * s, 14 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 8 * s,
            offset: Offset(0, -3 * s),
          ),
        ],
      ),
      child: Row(
        children: [
          // BACK
          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kSubText,
                  side: const BorderSide(color: kBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: Text(
                  'BACK',
                  style: TextStyle(
                    fontSize: 15 * s,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 12 * s),

          // NEXT
          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: ElevatedButton(
                onPressed: submitPricing,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: kOrange.withValues(alpha: 0.30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: Text(
                  'NEXT',
                  style: TextStyle(
                    fontSize: 15 * s,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}