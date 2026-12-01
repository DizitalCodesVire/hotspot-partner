import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../user_provider2.dart';
import 'customization.dart' hide kOrange, kText, kSubText, kBorder;
import 'category.dart';
// ============================================================
// COLORS
// ============================================================

const Color kOrange = Color(0xFFFF7900);
const Color kText = Color(0xFF242424);
const Color kSubText = Color(0xFF858585);
const Color kBorder = Color(0xFFE0E0E0);
const Color kGreen = Color(0xFF29933D);

// ============================================================
// FOOD DETAILS PAGE
// ============================================================

class FoodDetailsPage extends StatefulWidget {
  const FoodDetailsPage({super.key});

  @override
  State<FoodDetailsPage> createState() => _FoodDetailsPageState();
}

class _FoodDetailsPageState extends State<FoodDetailsPage> {
  // Controllers
  final TextEditingController itemNameController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();
// Categories
  int? selectedCategoryId;
  String? selectedCategory;

// Selected values
  String? selectedMakingTime;
  String selectedTimeUnit = 'Minutes';

  String selectedFoodType = 'Veg';

  bool isSpicy = false;
  bool isBold = false;
  bool isItalic = false;
  bool isUnderline = false;
  bool isBullet = false;

  final List<String> makingTimes = List.generate(
    10,
        (index) => '${10 + index * 5}-${15 + index * 5}',
  );

  double getScale(BuildContext context) {
    return (MediaQuery.of(context).size.width / 390)
        .clamp(0.82, 1.15)
        .toDouble();
  }
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Provider.of<UserProvider>(
        context,
        listen: false,
      ).fetchCategories();
    });
  }
  @override
  void dispose() {
    itemNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // ============================================================
  // COMMON MESSAGE
  // ============================================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: kText,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // CREATE CATEGORY
  // ============================================================

  void createCategory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CategoryPage(),
      ),
    );
  }

  // ============================================================
  // DESCRIPTION FORMATTING
  // ============================================================

  void applyFormatting(String format) {
    final selection = descriptionController.selection;
    final text = descriptionController.text;

    if (selection.start < 0 ||
        selection.end < 0 ||
        selection.isCollapsed) {
      showMessage('Please select text to format');
      return;
    }

    final selectedText = text.substring(
      selection.start,
      selection.end,
    );

    String replacement = selectedText;

    switch (format) {
      case 'bold':
        replacement = '**$selectedText**';
        setState(() => isBold = !isBold);
        break;

      case 'italic':
        replacement = '*$selectedText*';
        setState(() => isItalic = !isItalic);
        break;

      case 'underline':
        replacement = '<u>$selectedText</u>';
        setState(() => isUnderline = !isUnderline);
        break;

      case 'bullet':
        replacement = '• $selectedText';
        setState(() => isBullet = !isBullet);
        break;
    }

    final newText = text.replaceRange(
      selection.start,
      selection.end,
      replacement,
    );

    if (newText.length > 250) {
      showMessage('Maximum 250 characters allowed');
      return;
    }

    descriptionController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: selection.start + replacement.length,
      ),
    );
  }

  // ============================================================
  // VALIDATION
  // ============================================================


  Future<void> nextStep() async {
    final userProvider = Provider.of<UserProvider>(
      context,
      listen: false,
    );

    // Item Name
    final String productName = itemNameController.text.trim();

    if (productName.isEmpty) {
      showMessage('Please enter item name');
      return;
    }

    // Description
    final String description = descriptionController.text.trim();

    if (description.isEmpty) {
      showMessage('Please enter description');
      return;
    }

    // Making Time - no default value
    if (selectedMakingTime == null) {
      showMessage('Please select making time');
      return;
    }
// Category Validation
    if (selectedCategoryId == null) {
      showMessage('Please select category');
      return;
    }
    // Dynamic ID from Menu Image API
    final int? dynamicId = userProvider.menuImageId;

    if (dynamicId == null) {
      showMessage('Menu image ID not found. Please upload images again.');
      return;
    }

    debugPrint('Product Name Sent: $productName');
    debugPrint('Description Sent: $description');
    debugPrint('Making Time Sent: $selectedMakingTime');
    debugPrint('Food Type Sent: $selectedFoodType');
    debugPrint('Category ID Sent: $selectedCategoryId');
    debugPrint('Spicy Status Sent: ${isSpicy ? 1 : 0}');

    final bool success = await userProvider.saveMenuFoodDetails(
      id: dynamicId,
      foodType: selectedFoodType,
      categoryId: selectedCategoryId!,
      productName: productName,
      makingTime: selectedMakingTime!,
      spicyStatus: isSpicy ? '1' : '0',
      description: description,
    );

    if (!mounted) return;

    if (success) {
      showMessage('Food details saved successfully');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const CustomizationPage(),
        ),
      );
    } else {
      showMessage(
        userProvider.errorMessage ?? 'Food details save failed',
      );
    }
  }


  // ============================================================
  // MAIN SCREEN
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final s = getScale(context);

    return Scaffold(
      backgroundColor: Colors.white,

      // APP BAR
      appBar: AppBar(
        toolbarHeight: 54 * s,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        scrolledUnderElevation: 2,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: kText,
            size: 25 * s,
          ),
          onPressed: () => Navigator.pop(context),
        ),

        title: Text(
          'Add New Items',
          style: TextStyle(
            color: kText,
            fontSize: 20 * s,
            fontWeight: FontWeight.w700,
          ),
        ),

        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1 * s),
          child: Container(
            height: 1 * s,
            color: const Color(0xFFF2F2F2),
          ),
        ),
      ),

      // BODY
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16 * s,
                  14 * s,
                  16 * s,
                  20 * s,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildStepIndicator(s),

                    SizedBox(height: 20 * s),

                    buildSectionTitle(
                      'Food Details',
                      'Tell us about your product',
                      s,
                    ),

                    SizedBox(height: 19 * s),

                    // ITEM NAME
                    buildLabeledBox(
                      label: 'Item Name',
                      s: s,
                      child: Container(
                        height: 53 * s,
                        decoration: fieldDecoration(s),
                        child: TextField(
                          controller: itemNameController,
                          textCapitalization:
                          TextCapitalization.words,
                          style: TextStyle(
                            fontSize: 14 * s,
                            color: kText,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: inputDecoration(
                            'Enter Item Name...',
                            s,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 19 * s),

                    // DESCRIPTION
                    buildLabeledBox(
                      label: 'Description',
                      s: s,
                      child: buildDescriptionBox(s),
                    ),

                    SizedBox(height: 17 * s),

                    // CATEGORY
                    buildLabeledBox(
                      label: 'Category',
                      s: s,
                      child: buildCategoryDropdown(s),
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: createCategory,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 3 * s,
                            vertical: 5 * s,
                          ),
                          minimumSize: Size(0, 30 * s),
                          tapTargetSize:
                          MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          '+ Create your New Category',
                          style: TextStyle(
                            color: kOrange,
                            fontSize: 13 * s,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 8 * s),

                    // MAKING TIME
                    buildLabeledBox(
                      label: 'Making Time',
                      required: true,
                      s: s,
                      child: buildMakingTimeDropdown(s),
                    ),

                    SizedBox(height: 11 * s),

                    // FOOD TYPE
                    buildSectionTitle(
                      'Food Type',
                      null,
                      s,
                      required: true,
                    ),

                    SizedBox(height: 12 * s),

                    Row(
                      children: [
                        buildFoodTypeButton('Veg', s),
                        SizedBox(width: 9 * s),
                        buildFoodTypeButton('Non-Veg', s),
                        SizedBox(width: 9 * s),
                        buildFoodTypeButton('Egg', s),
                      ],
                    ),

                    SizedBox(height: 15 * s),

                    // SPICY
                    GestureDetector(
                      onTap: () {
                        setState(() => isSpicy = !isSpicy);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 19 * s,
                            height: 19 * s,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: kOrange,
                                width: 1.5 * s,
                              ),
                            ),
                            child: isSpicy
                                ? Center(
                              child: Container(
                                width: 10 * s,
                                height: 10 * s,
                                decoration: const BoxDecoration(
                                  color: kOrange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                                : null,
                          ),
                          SizedBox(width: 7 * s),
                          Text(
                            'Spicy',
                            style: TextStyle(
                              color: kText,
                              fontSize: 13.5 * s,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18 * s),
                  ],
                ),
              ),
            ),

            buildBottomButtons(s),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget buildSectionTitle(
      String title,
      String? subtitle,
      double s, {
        bool required = false,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: title,
                style: TextStyle(
                  fontSize: 19 * s,
                  fontWeight: FontWeight.w800,
                  color: kText,
                ),
              ),
              if (required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16 * s,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),

        if (subtitle != null) ...[
          SizedBox(height: 2 * s),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13.5 * s,
              color: kSubText,
            ),
          ),
        ],

        SizedBox(height: 2 * s),
        orangeUnderline(s),
      ],
    );
  }

  // ============================================================
  // STEP INDICATOR
  // ============================================================

  Widget buildStepIndicator(double s) {
    return Row(
      children: List.generate(5, (index) {
        final step = index + 1;
        final active = step <= 2;

        return Expanded(
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 30 * s,
                height: 30 * s,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? kOrange : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? kOrange : const Color(0xFFDADADA),
                    width: 1.5 * s,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: active
                          ? kOrange.withValues(alpha: 0.28)
                          : Colors.black.withValues(alpha: 0.10),
                      blurRadius: 8 * s,
                      offset: Offset(0, 3 * s),
                    ),
                  ],
                ),
                child: Text(
                  '$step',
                  style: TextStyle(
                    fontSize: 15 * s,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : kText,
                  ),
                ),
              ),

              if (index != 4)
                Expanded(
                  child: Container(
                    height: 2 * s,
                    color: step < 2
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
  // LABELED INPUT CONTAINER
  // ============================================================

  Widget buildLabeledBox({
    required String label,
    required Widget child,
    required double s,
    bool required = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 7 * s),
          child: child,
        ),

        Positioned(
          top: 0,
          left: 14 * s,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 5 * s),
            color: Colors.white,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: TextStyle(
                      color: kText,
                      fontSize: 11.5 * s,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (required)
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
  // COMMON FIELD DECORATION
  // ============================================================


  BoxDecoration fieldDecoration(double s) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10 * s),
      border: Border.all(
        color: const Color(0xFFECE7E1),
        width: 0.9 * s,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.09),
          blurRadius: 9 * s,
          spreadRadius: 0.3 * s,
          offset: Offset(0, 4 * s),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.9),
          blurRadius: 2 * s,
          offset: Offset(0, -1 * s),
        ),
      ],
    );
  }


  // ============================================================
  // COMMON TEXTFIELD DECORATION
  // ============================================================

  InputDecoration inputDecoration(String hint, double s) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: kSubText,
        fontSize: 13 * s,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 13 * s,
        vertical: 14 * s,
      ),
      border: InputBorder.none,
    );
  }

  // ============================================================
  // ORANGE UNDERLINE
  // ============================================================

  Widget orangeUnderline(double s) {
    return Container(
      width: 42 * s,
      height: 1.5 * s,
      decoration: BoxDecoration(
        color: kOrange,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  // ============================================================
  // DESCRIPTION BOX
  // ============================================================

  Widget buildDescriptionBox(double s) {
    return Container(
      height: 125 * s,
      padding: EdgeInsets.fromLTRB(
        15 * s,
        15 * s,
        15 * s,
        5 * s,
      ),
      decoration: fieldDecoration(s),
      child: Column(
        children: [
          Row(
            children: [
              buildFormatButton(
                Icons.format_bold,
                'bold',
                isBold,
                s,
              ),
              SizedBox(width: 6 * s),
              buildFormatButton(
                Icons.format_italic,
                'italic',
                isItalic,
                s,
              ),
              SizedBox(width: 6 * s),
              buildFormatButton(
                Icons.format_underlined,
                'underline',
                isUnderline,
                s,
              ),
              SizedBox(width: 6 * s),
              buildFormatButton(
                Icons.format_list_bulleted,
                'bullet',
                isBullet,
                s,
              ),
            ],
          ),

          Expanded(
            child: TextField(
              controller: descriptionController,
              maxLength: 150,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: TextStyle(
                fontSize: 12 * s,
                color: kText,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your product description...',
                hintStyle: TextStyle(
                  fontSize: 13 * s,
                  color: kSubText,
                ),
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.only(top: 9 * s),
              ),
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: descriptionController,
              builder: (context, value, child) {
                return Text(
                  '${value.text.length}/150',
                  style: TextStyle(
                    color: const Color(0xFF398B43),
                    fontSize: 11 * s,
                    fontWeight: FontWeight.w700,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FORMATTING BUTTON
  // ============================================================

  Widget buildFormatButton(
      IconData icon,
      String format,
      bool active,
      double s,
      ) {
    return GestureDetector(
      onTap: () => applyFormatting(format),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 28 * s,
        height: 27 * s,
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFFFE5D1)
              : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(5 * s),
          border: Border.all(
            color: active ? kOrange : Colors.transparent,
          ),
        ),
        child: Icon(
          icon,
          size: 16 * s,
          color: kText,
        ),
      ),
    );
  }

  // ============================================================
  // CATEGORY DROPDOWN
  // ============================================================



  Widget buildCategoryDropdown(double s) {
    final userProvider = Provider.of<UserProvider>(context);

    return Container(
      height: 55 * s,
      padding: EdgeInsets.symmetric(horizontal: 14 * s),
      decoration: fieldDecoration(s),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedCategoryId,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12 * s),
          dropdownColor: Colors.white,
          menuMaxHeight: 300 * s,

          hint: Text(
            userProvider.isCategoryLoading
                ? 'Loading categories...'
                : 'Select',
            style: TextStyle(
              color: kSubText,
              fontSize: 13 * s,
            ),
          ),

          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: kSubText,
            size: 25 * s,
          ),

          selectedItemBuilder: (context) {
            return userProvider.categories.map((item) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item['category'].toString(),
                  style: TextStyle(
                    color: kText,
                    fontSize: 13 * s,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList();
          },

          items: userProvider.categories.map((item) {
            return DropdownMenuItem<int>(
              value: item['id'] as int,
              child: Text(
                item['category'].toString(),
                style: TextStyle(
                  color: kText,
                  fontSize: 13 * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),

          onChanged: userProvider.isCategoryLoading
              ? null
              : (value) {
            setState(() {
              selectedCategoryId = value;

              selectedCategory = userProvider.categories
                  .firstWhere(
                    (item) => item['id'] == value,
              )['category']
                  .toString();
            });
          },
        ),
      ),
    );
  }



  // ============================================================
  // MAKING TIME DROPDOWN
  // ============================================================

  Widget buildMakingTimeDropdown(double s) {
    return Container(
      height: 55 * s,
      padding: EdgeInsets.symmetric(horizontal: 12 * s),
      decoration: fieldDecoration(s),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedMakingTime,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12 * s),
          dropdownColor: Colors.white,
          menuMaxHeight: 300 * s,

          hint: Row(
            children: [
              Expanded(
                child: Text(
                  'Select',
                  style: TextStyle(
                    color: kSubText,
                    fontSize: 13 * s,
                  ),
                ),
              ),
              SizedBox(width: 5 * s),
              Text(
                'In Minutes',
                style: TextStyle(
                  color: kGreen,
                  fontSize: 12 * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          selectedItemBuilder: (context) {
            return makingTimes.map((time) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      time,
                      style: TextStyle(
                        color: kText,
                        fontSize: 13 * s,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 5 * s),
                  Text(
                    'In Minutes',
                    style: TextStyle(
                      color: kGreen,
                      fontSize: 12 * s,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            }).toList();
          },

          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: kSubText,
            size: 25 * s,
          ),

          items: makingTimes.map((time) {
            return DropdownMenuItem<String>(
              value: time,
              child: Text(
                '$time $selectedTimeUnit',
                style: TextStyle(
                  color: kText,
                  fontSize: 13 * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),

          onChanged: (value) {
            setState(() => selectedMakingTime = value);
          },
        ),
      ),
    );
  }

  // ============================================================
  // FOOD TYPE BUTTONS
  // ============================================================


  Widget buildFoodTypeButton(String title, double s) {
    final selected = selectedFoodType == title;

    return GestureDetector(
      onTap: () {
        setState(() => selectedFoodType = title);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: title == 'Non Veg' ? 15 * s : 13 * s,
          vertical: 10 * s,
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF242424)
              : Colors.white,
          borderRadius: BorderRadius.circular(8 * s),
          border: Border.all(
            color: selected
                ? const Color(0xFF242424)
                : const Color(0xFFE8E3DD),
            width: selected ? 1.2 * s : 0.9 * s,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? Colors.black.withValues(alpha: 0.20)
                  : Colors.black.withValues(alpha: 0.09),
              blurRadius: selected ? 9 * s : 6 * s,
              offset: Offset(0, selected ? 4 * s : 3 * s),
            ),
          ],
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : kText,
            fontSize: 12 * s,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }


  // ============================================================
  // BOTTOM BUTTONS
  // ============================================================

  Widget buildBottomButtons(double s) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16 * s,
        12 * s,
        16 * s,
        14 * s,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12 * s,
            spreadRadius: 0,
            offset: Offset(0, -3 * s),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kSubText,
                  side: const BorderSide(
                    color: Color(0xFFE2E2E2),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: Text(
                  'BACK',
                  style: TextStyle(
                    fontSize: 14 * s,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 10 * s),

          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: ElevatedButton(
                onPressed: nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: kOrange.withValues(alpha: 0.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: Text(
                  'NEXT',
                  style: TextStyle(
                    fontSize: 14 * s,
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

// ============================================================
// CREATE CATEGORY DIALOG
// ============================================================

class _CreateCategoryDialog extends StatefulWidget {
  const _CreateCategoryDialog({super.key});

  @override
  State<_CreateCategoryDialog> createState() =>
      _CreateCategoryDialogState();
}

class _CreateCategoryDialogState
    extends State<_CreateCategoryDialog> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      title: const Text(
        'Create New Category',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: kText,
        ),
      ),

      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Enter category name',
          hintStyle: const TextStyle(
            color: kSubText,
            fontSize: 13,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: kOrange,
              width: 1.5,
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'CANCEL',
            style: TextStyle(color: kSubText),
          ),
        ),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: kOrange,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final name = controller.text.trim();

            if (name.isEmpty) return;

            Navigator.pop(context, name);
          },
          child: const Text('CREATE'),
        ),
      ],
    );
  }
}
