import 'package:fashion_partner/fashionPartFiles/createChampaign3Screen.dart';
import 'package:flutter/material.dart';

class CreateChampaign2Screen extends StatefulWidget {
  const CreateChampaign2Screen({super.key});

  @override
  State<CreateChampaign2Screen> createState() => _CreateChampaign2ScreenState();
}

class _CreateChampaign2ScreenState extends State<CreateChampaign2Screen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F7);
  final Color borderColor = const Color(0xFFE5E5E5);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  // ---------------- COMMON ARROW (all dropdowns use this) ----------------
  double get arrowSize => s(25);
  double get arrowRightGap => s(12);

  Widget arrowIcon() {
    return Icon(
      Icons.keyboard_arrow_down,
      color: Colors.grey,
      size: arrowSize,
    );
  }

  OutlineInputBorder fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(s(10)),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  final TextEditingController discountController =
  TextEditingController(text: '50');
  final TextEditingController minimumOrderController = TextEditingController();
  final TextEditingController maxDiscountController = TextEditingController();

  final List<String> offerTypes = [
    'Percentage',
    'Fixed Amount',
    'Buy X get Y',
  ];

  final List<String> offerExamples = [
    '(e.g 50% OFF)',
    '(e.g 500₹ OFF)',
    '(e.g B2 G1)',
  ];

  String selectedOfferType = 'Percentage';
  String selectedDiscountUnit = '%';

  String? selectedApplyOn = 'Select Products';
  String? selectedCategory = 'Women Wear';

  final List<String> applyOnOptions = [
    'Select Products',
    'All Products',
  ];

  final List<String> categoryOptions = [
    'Women Wear',
    'Men Wear',
    'Kids Wear',
    'Footwear',
    'Jewellery',
    'Accessories',
    'Beauty & Personal Care',
    'Smart Gadgets',
    'Appliances',
    'Home & Living',
    'Other',
  ];

  @override
  void dispose() {
    discountController.dispose();
    minimumOrderController.dispose();
    maxDiscountController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------------- APP BAR ----------------
  PreferredSizeWidget buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.white,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: Colors.black,
          size: s(25),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Create Champaign',
        style: TextStyle(
          color: Colors.black,
          fontSize: s(16),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ---------------- STEP INDICATOR ----------------
  Widget stepIndicator() {
    final List<String> labels = [
      'Basic Details',
      'Offer Details',
      'Publish',
    ];

    return Center(
      child: SizedBox(
        width: s(300),
        height: v(48),
        child: Stack(
          children: [
            // FIRST CONNECTING LINE - ORANGE
            Positioned(
              left: s(62.5),
              top: v(12),
              child: Container(
                width: s(75),
                height: v(2),
                color: const Color(0xFFED8023),
              ),
            ),

            // SECOND CONNECTING LINE - ORANGE
            Positioned(
              left: s(162.5),
              top: v(12),
              child: Container(
                width: s(75),
                height: v(2),
                color: const Color(0xFFED8023),
              ),
            ),

            // STEPS WITH LABELS
            Row(
              children: List.generate(3, (index) {
                int step = index + 1;
                bool active = step <= 2;

                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: s(25),
                        height: v(25),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFED8023)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(s(10)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x1A000000),
                              offset: Offset(0, v(5)),
                              blurRadius: s(5),
                            ),
                          ],
                        ),
                        child: Text(
                          '$step',
                          style: TextStyle(
                            fontSize: s(11),
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(height: v(10)),
                      Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: s(12),
                          height: 1,
                          fontWeight:
                          active ? FontWeight.w600 : FontWeight.w400,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- SECTION HEADING ----------------
  Widget sectionHeading(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: v(5)),
        Container(
          width: s(50),
          height: v(3),
          decoration: BoxDecoration(
            color: orange,
            borderRadius: BorderRadius.circular(s(20)),
          ),
        ),
      ],
    );
  }

  // ---------------- OFFER TYPE CARDS ----------------
  Widget buildOfferTypeCards() {
    return Row(
      children: List.generate(offerTypes.length, (index) {
        final String type = offerTypes[index];
        final bool isSelected = selectedOfferType == type;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedOfferType = type;

                if (type == 'Percentage') {
                  selectedDiscountUnit = '%';
                } else if (type == 'Fixed Amount') {
                  selectedDiscountUnit = '₹';
                } else {
                  selectedDiscountUnit = 'Qty';
                }

                discountController.clear();
              });
            },
            child: Container(
              width: s(100),
              height: v(58),
              margin: EdgeInsets.only(
                right: index == 2 ? 0 : s(6),
              ),
              padding: EdgeInsets.all(s(7)),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFFF8F2) : Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                border: Border.all(
                  color: isSelected ? orange : borderColor,
                  width: s(1),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    type,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? orange : Colors.black,
                      fontSize: s(12),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: v(5)),
                  Text(
                    offerExamples[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                      isSelected ? orange.withOpacity(0.85) : Colors.grey,
                      fontSize: s(12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // ---------------- FIELD LABEL ----------------
  Widget fieldLabel(String title, {bool required = false}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: title,
            style: TextStyle(
              color: Colors.black,
              fontSize: s(14),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (required)
            TextSpan(
              text: '*',
              style: TextStyle(
                color: Colors.red,
                fontSize: s(14),
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- COMMON TEXT FIELD ----------------
  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool required = false,
    TextInputType keyboardType = TextInputType.number,
  }) {
    return SizedBox(
      height: v(58),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(
          fontSize: s(14),
          color: Colors.black,
        ),
        decoration: InputDecoration(
          label: fieldLabel(label, required: required),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.grey,
            fontSize: s(14),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: s(16),
            vertical: 0,
          ),
          enabledBorder: fieldBorder(borderColor),
          focusedBorder: fieldBorder(orange, width: s(1.2)),
        ),
      ),
    );
  }

  // ---------------- DROPDOWN FIELD ----------------
  Widget buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    bool required = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double fieldWidth = constraints.maxWidth;

        return SizedBox(
          width: double.infinity,
          height: v(58),
          child: PopupMenuButton<String>(
            tooltip: '',
            initialValue: value,
            position: PopupMenuPosition.under,
            offset: Offset(0, v(6)),
            color: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(s(10)),
              side: BorderSide(color: borderColor),
            ),
            constraints: BoxConstraints(
              minWidth: fieldWidth,
              maxWidth: fieldWidth,
              maxHeight: v(250),
            ),
            onSelected: onChanged,
            itemBuilder: (context) {
              return items.map((item) {
                return PopupMenuItem<String>(
                  value: item,
                  height: v(44),
                  child: Text(
                    item,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: s(13),
                      color: Colors.black,
                      fontWeight:
                      item == value ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                );
              }).toList();
            },
            child: IgnorePointer(
              child: TextFormField(
                key: ValueKey('$label-$value'),
                initialValue: value,
                readOnly: true,
                style: TextStyle(
                  fontSize: s(14),
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  label: fieldLabel(label, required: required),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: s(16),
                    vertical: 0,
                  ),
                  suffixIconConstraints: BoxConstraints(
                    minWidth: arrowSize + arrowRightGap,
                    minHeight: v(40),
                  ),
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(right: arrowRightGap),
                    child: arrowIcon(),
                  ),
                  enabledBorder: fieldBorder(borderColor),
                  focusedBorder: fieldBorder(orange, width: s(1.2)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------- DISCOUNT VALUE FIELD ----------------
  Widget buildDiscountField() {
    final double suffixWidth = s(105);
    final double suffixHeight = v(40);
    final double fieldHeight = v(58);

    return SizedBox(
      height: fieldHeight,
      child: TextFormField(
        controller: discountController,
        keyboardType: TextInputType.number,
        style: TextStyle(
          fontSize: s(14),
          color: Colors.black,
        ),
        decoration: InputDecoration(
          label: fieldLabel('Discount Value', required: true),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding: EdgeInsets.symmetric(
            horizontal: s(16),
            vertical: 0,
          ),
          suffixIconConstraints: BoxConstraints(
            minWidth: suffixWidth,
            maxWidth: suffixWidth,
            minHeight: suffixHeight,
          ),
          suffixIcon: PopupMenuButton<String>(
            tooltip: '',
            initialValue: selectedDiscountUnit,
            position: PopupMenuPosition.under,
            offset: Offset(0, ((fieldHeight - suffixHeight) / 2) + v(6)),
            color: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(s(10)),
              side: BorderSide(color: borderColor),
            ),
            constraints: BoxConstraints(
              minWidth: suffixWidth,
              maxWidth: suffixWidth,
            ),
            onSelected: (value) {
              setState(() {
                selectedDiscountUnit = value;
              });
            },
            itemBuilder: (context) {
              return ['%', '₹', 'Qty'].map((unit) {
                return PopupMenuItem<String>(
                  value: unit,
                  height: v(44),
                  child: Text(
                    unit,
                    style: TextStyle(
                      fontSize: s(14),
                      color: Colors.black,
                      fontWeight: unit == selectedDiscountUnit
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                );
              }).toList();
            },
            child: SizedBox(
              width: suffixWidth,
              height: suffixHeight,
              child: Row(
                children: [
                  Container(
                    height: v(25),
                    width: 1,
                    color: borderColor,
                  ),
                  SizedBox(width: s(14)),
                  Expanded(
                    child: Text(
                      selectedDiscountUnit,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: s(14),
                      ),
                    ),
                  ),
                  arrowIcon(),
                  SizedBox(width: arrowRightGap),
                ],
              ),
            ),
          ),
          enabledBorder: fieldBorder(borderColor),
          focusedBorder: fieldBorder(orange, width: s(1.2)),
        ),
      ),
    );
  }

  // ---------------- OFFER DETAILS FORM ----------------
  Widget buildOfferDetailsForm() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(15)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.09),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading('Offer Type'),
          SizedBox(height: v(20)),
          buildOfferTypeCards(),
          SizedBox(height: v(25)),
          buildDiscountField(),
          SizedBox(height: v(25)),
          buildDropdownField(
            label: 'Apply On',
            value: selectedApplyOn,
            items: applyOnOptions,
            required: true,
            onChanged: (value) {
              setState(() {
                selectedApplyOn = value;
              });
            },
          ),
          SizedBox(height: v(25)),
          buildDropdownField(
            label: 'Select Product Categories',
            value: selectedCategory,
            items: categoryOptions,
            required: true,
            onChanged: (value) {
              setState(() {
                selectedCategory = value;
              });
            },
          ),
          SizedBox(height: v(25)),
          buildTextField(
            label: 'Minimum Order Value',
            controller: minimumOrderController,
            hint: 'e.g. 999',
            required: true,
          ),
          SizedBox(height: v(25)),
          buildTextField(
            label: 'Max Discount Amount (Optional)',
            controller: maxDiscountController,
            hint: 'e.g. 999',
          ),
        ],
      ),
    );
  }

  // ---------------- NEXT BUTTON ----------------
  Widget buildBottomButton() {
    return Container(
      width: double.infinity,
      color: background,
      padding: EdgeInsets.fromLTRB(
        s(15),
        v(12),
        s(15),
        v(15),
      ),
      child: SizedBox(
        height: v(45),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(context,
            MaterialPageRoute(builder: (context) => const CreateChampaign3Screen(),
            ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: orange,
            foregroundColor: Colors.white,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(s(10)),
            ),
          ),
          child: Text(
            'NEXT',
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- MAIN BUILD ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: buildAppBar(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: v(15),
                ),
                child: Column(
                  children: [
                    SizedBox(height: v(15)),
                    // STEP INDICATOR ALSO SCROLLS
                    stepIndicator(),
                    SizedBox(height: v(20)),

                    // OFFER DETAILS FORM
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: s(16),
                      ),
                      child: buildOfferDetailsForm(),
                    ),
                  ],
                ),
              ),
            ),
            // FIXED BOTTOM BUTTON
            buildBottomButton(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}