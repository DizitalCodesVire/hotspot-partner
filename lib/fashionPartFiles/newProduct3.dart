import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'newProduct4.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

class NewProductThreeScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String productId;

  const NewProductThreeScreen({
    super.key,
    required this.productId,
    this.onBack,
    this.onNext,
  });

  @override
  State<NewProductThreeScreen> createState() => _NewProductThreeScreenState();
}

class _NewProductThreeScreenState extends State<NewProductThreeScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F7);
  final Color borderColor = const Color(0xFFE6E0DA);

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  final TextEditingController careController = TextEditingController();

  final Map<String, String?> selectedValues = {};
  bool isSaving = false;

  String? focusedDropdown;

  String selectedSeason = '';
  String selectedGender = '';

  bool isBold = false;
  bool isItalic = false;
  bool isUnderline = false;

  final List<String> seasons = [
    'Summer',
    'Spring',
    'Winter',
  ];

  final List<String> genders = [
    'Men',
    'Women',
    'Both',
  ];

  final Map<String, List<String>> dropdownOptions = {
    'Fabric': [
      'Cotton',
      'Silk',
      'Polyester',
      'Linen',
      'Wool',
      'Denim',
      'Rayon',
      'Other',
    ],
    'Fit': [
      'Regular Fit',
      'Slim Fit',
      'Loose Fit',
      'Relaxed Fit',
      'Oversized',
    ],
    'Pattern': [
      'Solid',
      'Printed',
      'Striped',
      'Checked',
      'Floral',
      'Embroidered',
      'Other',
    ],
    'Sleeve': [
      'Full Sleeve',
      'Half Sleeve',
      'Short Sleeve',
      'Sleeveless',
      'Three Quarter Sleeve',
    ],
    'Neck': [
      'Round Neck',
      'V Neck',
      'Collar Neck',
      'Boat Neck',
      'High Neck',
      'Other',
    ],
    'Length': [
      'Short',
      'Regular',
      'Long',
      'Knee Length',
      'Ankle Length',
    ],
    'Transparency': [
      'Opaque',
      'Semi Transparent',
      'Transparent',
    ],
    'Stretch': [
      'Non Stretch',
      'Low Stretch',
      'Medium Stretch',
      'High Stretch',
    ],
  };

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> saveSpecification() async {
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

    // Required fields validation
    final requiredFields = [
      'Fabric',
      'Fit',
      'Sleeve',
      'Length',
      'Stretch',
    ];

    for (final field in requiredFields) {
      if (selectedValues[field] == null) {
        showMessage('Please select $field');
        return;
      }
    }

    setState(() {
      isSaving = true;
    });

    try {
      // API ke expected values ke according mapping
      final Map<String, String> neckMapping = {
        'Round Neck': 'Round',
        'V Neck': 'V-Neck',
        'Collar Neck': 'Collar',
        'Boat Neck': 'Boat',
        'High Neck': 'High',
      };

      final Map<String, String> stretchMapping = {
        'Non Stretch': 'Non-Stretchable',
        'Low Stretch': 'Low Stretch',
        'Medium Stretch': 'Medium Stretch',
        'High Stretch': 'High Stretch',
      };

      final String? neckValue =
          neckMapping[selectedValues['Neck']] ??
              selectedValues['Neck'];

      final String? stretchValue =
          stretchMapping[selectedValues['Stretch']] ??
              selectedValues['Stretch'];

      final requestBody = {
        'partner_id': partnerIdValue,
        'product_id': productIdValue,
        'fabric': selectedValues['Fabric'],
        'fit': selectedValues['Fit'],
        'pattern': selectedValues['Pattern'],
        'sleeve': selectedValues['Sleeve'],
        'neck': neckValue,
        'length': selectedValues['Length'],
        'transparency': selectedValues['Transparency'],
        'stretch': stretchValue,
        'season': selectedSeason,
        'gender': selectedGender,
        'care_instructions': careController.text.trim(),
      };

      debugPrint('SPECIFICATION REQUEST: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/specification',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('SPECIFICATION STATUS: ${response.statusCode}');
      debugPrint('SPECIFICATION RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {

        debugPrint('SPECIFICATION SAVED SUCCESSFULLY');

        if (!mounted) return;

        if (widget.onNext != null) {
          widget.onNext!();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewProductFourScreen(
                productId: widget.productId,
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;

        showMessage(
          responseData['message']?.toString() ??
              'Specification saving failed',
        );
      }
    } catch (e) {
      debugPrint('SPECIFICATION API ERROR: $e');

      if (mounted) {
        showMessage('Unable to save product specification');
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    careController.dispose();
    super.dispose();
  }

  // ORANGE DIVIDER
  Widget orangeDivider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                  height: v(30),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index < 3 ? orange : Colors.white,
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
                      color: index < 3
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ),
                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: index < 2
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

  // FLOATING LABEL
  Widget floatingLabel(
      String label, {
        bool required = false,
      }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: s(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(5)),
      ),
      child: RichText(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: s(14),
            color: Colors.black,
          ),
          children: required
              ? [
            const TextSpan(
              text: '*',
              style: TextStyle(color: Colors.red),
            ),
          ]
              : [],
        ),
      ),
    );
  }

  // COMMON DROPDOWN
  Widget productDropdown({
    required String label,
    bool required = false,
  }) {
    String? value = selectedValues[label];
    bool isFocused = focusedDropdown == label;

    return SizedBox(
      height: v(54),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                border: Border.all(
                  color: isFocused ? orange : borderColor,
                  width: isFocused ? s(1.2) : s(1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          focusedDropdown = label;
                        });
                      },
                      child: Container(
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.only(left: s(14)),
                        child: Text(
                          value ?? 'Select',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: s(14),
                            color: value == null
                                ? Colors.grey
                                : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: s(35),
                      minHeight: v(40),
                    ),
                    onPressed: () {
                      setState(() {
                        focusedDropdown = label;
                      });
                      openDropdown(label);
                    },
                    icon: Icon(
                      isFocused
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_up,
                      color: Colors.grey,
                      size: s(25),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: s(12),
            top: -v(7),
            child: floatingLabel(
              label,
              required: required,
            ),
          ),
        ],
      ),
    );
  }

  // OPEN DROPDOWN BOTTOM SHEET
  Future<void> openDropdown(String label) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(s(20)),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: v(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: v(10)),
                Container(
                  width: s(40),
                  height: v(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),
                SizedBox(height: v(15)),
                Text(
                  'Select $label',
                  style: TextStyle(
                    fontSize: s(15),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: v(10)),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: dropdownOptions[label]!.length,
                    itemBuilder: (context, index) {
                      final item = dropdownOptions[label]![index];

                      return ListTile(
                        dense: true,
                        title: Text(
                          item,
                          style: TextStyle(fontSize: s(14)),
                        ),
                        trailing: selectedValues[label] == item
                            ? Icon(Icons.check, color: orange)
                            : null,
                        onTap: () {
                          Navigator.pop(context, item);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    setState(() {
      if (selected != null) {
        selectedValues[label] = selected;
      }
    });
  }

  // SELECTION BUTTON
  Widget selectionButton({
    required String title,
    required String selectedValue,
    required Function(String) onTap,
  }) {
    bool selected = selectedValue == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          onTap(title);
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: s(12),
          vertical: v(7),
        ),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: s(4),
              offset: Offset(0, v(2)),
            ),
          ],
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: s(14),
            color: selected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // OTHER DETAILS CARD
  Widget otherDetailsCard() {
    return Container(
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: s(5),
            offset: Offset(0, v(2)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Other Details',
            style: TextStyle(
              fontSize: s(17),
              fontWeight: FontWeight.w600,
            ),
          ),
          orangeDivider(),
          SizedBox(height: v(10)),

          // SEASON
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(s(8)),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(s(10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Season',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: v(10)),
                Wrap(
                  spacing: s(7),
                  runSpacing: v(7),
                  children: seasons.map((season) {
                    return selectionButton(
                      title: season,
                      selectedValue: selectedSeason,
                      onTap: (value) {
                        selectedSeason = value;
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          SizedBox(height: v(10)),

          // GENDER
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(s(8)),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(s(10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gender',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: v(10)),
                Wrap(
                  spacing: s(7),
                  runSpacing: v(7),
                  children: genders.map((gender) {
                    return selectionButton(
                      title: gender,
                      selectedValue: selectedGender,
                      onTap: (value) {
                        selectedGender = value;
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TOOLBAR BUTTON
  Widget toolbarButton({
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: s(24),
        height: v(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFD9D9D9)
              : const Color(0xFFE9E9E9),
          borderRadius: BorderRadius.circular(s(5)),
        ),
        child: Icon(
          icon,
          size: s(16),
          color: Colors.black,
        ),
      ),
    );
  }

  // CARE INSTRUCTIONS
  Widget careInstructionsBox() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(top: v(7)),
          child: Container(
            height: v(119),
            padding: EdgeInsets.fromLTRB(
              s(20),
              v(15),
              s(20),
              v(10),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(10)),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: s(5),
                  offset: Offset(0, v(2)),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    toolbarButton(
                      icon: Icons.format_bold,
                      selected: isBold,
                      onTap: () {
                        setState(() {
                          isBold = !isBold;
                        });
                      },
                    ),
                    SizedBox(width: s(10)),
                    toolbarButton(
                      icon: Icons.format_italic,
                      selected: isItalic,
                      onTap: () {
                        setState(() {
                          isItalic = !isItalic;
                        });
                      },
                    ),
                    SizedBox(width: s(10)),
                    toolbarButton(
                      icon: Icons.format_underline,
                      selected: isUnderline,
                      onTap: () {
                        setState(() {
                          isUnderline = !isUnderline;
                        });
                      },
                    ),
                    SizedBox(width: s(10)),
                    toolbarButton(
                      icon: Icons.format_list_bulleted,
                      selected: false,
                      onTap: () {
                        final text = careController.text;
                        final selection = careController.selection;

                        final start = selection.start < 0
                            ? text.length
                            : selection.start;

                        final end = selection.end < 0
                            ? text.length
                            : selection.end;

                        final newText = text.replaceRange(
                          start,
                          end,
                          '• ',
                        );

                        careController.value = TextEditingValue(
                          text: newText,
                          selection: TextSelection.collapsed(
                            offset: start + 2,
                          ),
                        );

                        setState(() {});
                      },
                    ),
                  ],
                ),

                SizedBox(height: v(10)),

                Expanded(
                  child: TextField(
                    controller: careController,
                    maxLength: 150,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: TextStyle(
                      fontSize: s(14),
                      color: Colors.black87,
                      fontWeight: isBold
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontStyle: isItalic
                          ? FontStyle.italic
                          : FontStyle.normal,
                      decoration: isUnderline
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter instructions ...',
                      hintStyle: TextStyle(
                        fontSize: s(14),
                        color: Colors.grey,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ),

                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    '${careController.text.length}/150',
                    style: TextStyle(
                      fontSize: s(12),
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        Positioned(
          left: s(12),
          top: 0,
          child: floatingLabel('Care Instructions'),
        ),
      ],
    );
  }

  // MAIN BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: widget.onBack ??
                  () => Navigator.pop(context),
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
          SizedBox(height: v(15)),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                s(15),
                v(15),
                s(15),
                v(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: v(10)),

                  Text(
                    "Product Specification",
                    style: TextStyle(
                      fontSize: s(17),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: v(5)),

                  Text(
                    "Add your Product Specification",
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                  ),

                  orangeDivider(),

                  SizedBox(height: v(30)),

                  // DROPDOWN GRID
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: s(10),
                      mainAxisSpacing: v(20),
                      mainAxisExtent: v(54),
                    ),
                    children: [
                      productDropdown(
                        label: 'Fabric',
                        required: true,
                      ),
                      productDropdown(
                        label: 'Fit',
                        required: true,
                      ),
                      productDropdown(
                        label: 'Pattern',
                      ),
                      productDropdown(
                        label: 'Sleeve',
                        required: true,
                      ),
                      productDropdown(
                        label: 'Neck',
                      ),
                      productDropdown(
                        label: 'Length',
                        required: true,
                      ),
                      productDropdown(
                        label: 'Transparency',
                      ),
                      productDropdown(
                        label: 'Stretch',
                        required: true,
                      ),
                    ],
                  ),

                  // OTHER DETAILS
                  otherDetailsCard(),

                  SizedBox(height: v(30)),

                  // CARE INSTRUCTIONS
                  careInstructionsBox(),

                  SizedBox(height: v(10)),
                ],
              ),
            ),
          ),

          // BOTTOM BUTTONS
          Container(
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
                      onPressed: isSaving ? null : saveSpecification,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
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
          ),
        ],
      ),
    );
  }
}
