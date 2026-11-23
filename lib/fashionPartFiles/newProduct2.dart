import 'package:flutter/material.dart';
import 'newProduct3.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

class NewProductTwoScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String productId;

  const NewProductTwoScreen({
    super.key,
    required this.productId,
    this.onBack,
    this.onNext,
  });

  @override
  State<NewProductTwoScreen> createState() => _NewProductTwoScreenState();
}

class _NewProductTwoScreenState extends State<NewProductTwoScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F7);
  final Color borderColor = const Color(0xFFE6E0DA);

  final TextEditingController productNameController = TextEditingController();
  final TextEditingController productTypeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String? selectedBrand;
  String? selectedCategory;
  String? selectedSubcategory;
  String? selectedProductType;
  String? focusedField;
  String? activeField;
  bool isSaving = false;

  int? selectedBrandId;
  int? selectedCategoryId;
  int? selectedSubcategoryId;

  String selectedOccasion = 'Casual';
  Set<String> openedDropdowns = {};
  String? focusedDropdown;

  bool isBold = false;
  bool isItalic = false;
  bool isUnderline = false;

  bool backClicked = false;
  bool nextClicked = false;

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) {
    return value * (screenWidth / 411).clamp(0.85, 1.25);
  }

  double v(double value) {
    return value * (screenHeight / 890).clamp(0.80, 1.20);
  }

  // BRAND API DATA
  List<Map<String, dynamic>> brandData = [];

  bool isLoadingBrands = false;

  List<String> get brandNames {
    return brandData
        .map((item) => item['brand_name'].toString())
        .toList();
  }

  // CATEGORY API DATA
  List<Map<String, dynamic>> categoryData = [];

// SUBCATEGORY API DATA
  List<Map<String, dynamic>> subCategoryData = [];

  bool isLoadingCategories = false;
  bool isLoadingSubCategories = false;

  List<String> get categoryNames =>
      categoryData
          .map((item) => item['category'].toString())
          .toList();

  List<String> get subCategoryNames =>
      subCategoryData
          .map((item) => item['sub_category'].toString())
          .toList();

  final List<String> productTypes = [
    'Clothing',
    'Shoes',
    'Accessories',
    'Other',
  ];

  final List<String> occasions = [
    'Casual',
    'Party',
    'Day Out',
    'Wedding',
  ];

  @override
  void initState() {
    super.initState();
    fetchBrands();
    fetchCategories();
  }

  // POST BRAND API
  Future<void> fetchBrands() async {
    final userProvider = context.read<UserProvider>();

    final String? token = userProvider.bearerToken;
    final String? partnerId = userProvider.profileId;
    debugPrint('ACTUAL BRAND PARTNER ID: $partnerId');

    if (token == null || token.isEmpty) {
      showMessage('Authentication token not found. Please login again.');
      return;
    }

    if (partnerId == null || partnerId.isEmpty) {
      showMessage('Partner ID not found. Please login again.');
      return;
    }

    final int? partnerIdValue = int.tryParse(partnerId);

    if (partnerIdValue == null) {
      showMessage('Invalid Partner ID');
      return;
    }

    setState(() {
      isLoadingBrands = true;
    });

    try {
      final requestBody = {
        'partner_id': partnerIdValue,
      };

      debugPrint('BRAND REQUEST BODY: ${jsonEncode(requestBody)}');
      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/fashion-brand-list',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('BRAND STATUS: ${response.statusCode}');
      debugPrint('BRAND RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        final List<dynamic> data = responseData['data'];

        if (!mounted) return;

        setState(() {
          brandData = data
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        });
        debugPrint('BRAND DATA: $brandData');
        debugPrint('BRAND NAMES: $brandNames');
      } else {
        if (!mounted) return;

        showMessage(
          responseData['message']?.toString() ??
              'Brand loading failed',
        );
      }
    } catch (e) {
      debugPrint('BRAND API ERROR: $e');

      if (mounted) {
        showMessage('Unable to load brands');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingBrands = false;
        });
      }
    }
  }

  // GET CATEGORY API
  Future<void> fetchCategories() async {
    final userProvider = context.read<UserProvider>();
    final token = userProvider.bearerToken;

    if (token == null || token.isEmpty) {
      showMessage('Authentication token not found. Please login again.');
      return;
    }

    setState(() {
      isLoadingCategories = true;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/fashion-category-list',
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('CATEGORY STATUS: ${response.statusCode}');
      debugPrint('CATEGORY RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        final List<dynamic> data = responseData['data'] ?? [];

        if (!mounted) return;

        setState(() {
          categoryData = data
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        });
      } else {
        if (mounted) {
          showMessage(
            responseData['message']?.toString() ??
                'Category loading failed',
          );
        }
      }
    } catch (e) {
      debugPrint('CATEGORY API ERROR: $e');

      if (mounted) {
        showMessage('Unable to load categories');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingCategories = false;
        });
      }
    }
  }

  // POST SUBCATEGORY API
  Future<void> fetchSubCategories(int categoryId) async {
    final userProvider = context.read<UserProvider>();
    final token = userProvider.bearerToken;

    if (token == null || token.isEmpty) {
      showMessage('Authentication token not found. Please login again.');
      return;
    }

    setState(() {
      isLoadingSubCategories = true;
      subCategoryData = [];
      selectedSubcategory = null;
      selectedSubcategoryId = null;
    });

    try {
      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/fashion-sub-category-list',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'category_id': categoryId,
        }),
      );

      debugPrint('SUBCATEGORY STATUS: ${response.statusCode}');
      debugPrint('SUBCATEGORY RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        final List<dynamic> data = responseData['data'] ?? [];

        if (!mounted) return;

        setState(() {
          subCategoryData = data
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        });
      } else {
        if (mounted) {
          showMessage(
            responseData['message']?.toString() ??
                'Subcategory loading failed',
          );
        }
      }
    } catch (e) {
      debugPrint('SUBCATEGORY API ERROR: $e');

      if (mounted) {
        showMessage('Unable to load subcategories');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingSubCategories = false;
        });
      }
    }
  }

  @override
  void dispose() {
    productNameController.dispose();
    productTypeController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> saveBasicDetailsAndContinue() async {
    if (isSaving) return;

    // Validation
    if (productNameController.text.trim().isEmpty) {
      showMessage('Please enter product name');
      return;
    }

    if (selectedBrandId == null) {
      showMessage('Please select brand');
      return;
    }

    if (selectedCategoryId == null) {
      showMessage('Please select category');
      return;
    }

    if (selectedSubcategoryId == null) {
      showMessage('Please select subcategory');
      return;
    }

    if (productTypeController.text.trim().isEmpty) {
      showMessage('Please enter product type');
      return;
    }

    final userProvider = context.read<UserProvider>();

    final String? partnerId = userProvider.profileId;
    final String? token = userProvider.bearerToken;

    if (partnerId == null || partnerId.isEmpty) {
      showMessage('Partner ID not found. Please login again.');
      return;
    }

    if (token == null || token.isEmpty) {
      showMessage('Authentication token not found. Please login again.');
      return;
    }

    final int? partnerIdValue = int.tryParse(partnerId);
    final int? productIdValue = int.tryParse(widget.productId);

    if (partnerIdValue == null) {
      showMessage('Invalid Partner ID. Please login again.');
      return;
    }

    if (productIdValue == null) {
      showMessage('Product ID not found. Please upload product images again.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final uri = Uri.parse(
        'https://dizitalcodes.com/api/v1/fashion/basic-details',
      );

      final response = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'partner_id': partnerIdValue,
          'product_id': productIdValue,
          'product_name': productNameController.text.trim(),
          'brand_id': selectedBrandId,
          'category_id': selectedCategoryId,
          'subcategory_id': selectedSubcategoryId,
          'product_type': productTypeController.text.trim(),
          'description': descriptionController.text.trim(),
          'occasion': selectedOccasion,
        }),
      );

      debugPrint('BASIC DETAILS STATUS: ${response.statusCode}');
      debugPrint('BASIC DETAILS RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        if (!mounted) return;
        // Save selected Category and Subcategory in Provider
        userProvider.setSelectedCategoryData(
          categoryName: selectedCategory!,
          subcategoryName: selectedSubcategory!,
        );

        debugPrint('SAVED CATEGORY: ${userProvider.selectedCategoryName}');
        debugPrint('SAVED SUBCATEGORY: ${userProvider.selectedSubcategoryName}');

        showMessage('Basic details saved successfully');

        if (widget.onNext != null) {
          widget.onNext!();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewProductThreeScreen(
                productId: widget.productId,
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;

        showMessage(
          responseData['message']?.toString() ??
              'Basic details save failed',
        );
      }
    } catch (e) {
      debugPrint('BASIC DETAILS API ERROR: $e');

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

  // PAGE INDICATOR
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
                    color: index < 2 ? orange : Colors.white,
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
                      color: index < 2 ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: index < 1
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

  // COMMON TEXT FIELD
  Widget productTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool required = false,
  }) {
    return SizedBox(
      height: v(54),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: TextField(
              controller: controller,
              onTap: () {
                setState(() {
                  focusedField = label;
                  focusedDropdown = null;
                });
              },
              onTapOutside: (_) {
                FocusScope.of(context).unfocus();
                setState(() {
                  focusedField = null;
                });
              },
              style: TextStyle(
                fontSize: s(14),
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: s(14),
                  color: Colors.grey,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: s(15),
                  vertical: v(16),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(s(10)),
                  borderSide: BorderSide(
                    color: borderColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(s(10)),
                  borderSide: BorderSide(
                    color: focusedField == label
                        ? orange
                        : borderColor,
                    width: s(1.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(s(10)),
                  borderSide: BorderSide(
                    color: focusedField == label
                        ? orange
                        : borderColor,
                    width: s(1.2),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: s(12),
            top: -v(7),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(5)),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: s(4),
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
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ]
                      : [],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // COMMON DROPDOWN
  Widget productDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    bool required = false,
    bool showIcon = true,
  }) {
    return SizedBox(
      height: v(54),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                focusedDropdown = label;
                focusedField = null;
              });
            },
            child: Container(
              height: v(54),
              padding: EdgeInsets.only(
                left: s(15),
                right: s(8),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                border: Border.all(
                  color: focusedDropdown == label
                      ? orange
                      : borderColor,
                  width: focusedDropdown == label
                      ? s(1.2)
                      : s(1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value ?? hint,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: s(14),
                        color: value == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: s(35),
                      minHeight: v(40),
                    ),
                    icon: showIcon
                        ? Icon(
                      openedDropdowns.contains(label)
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_up,
                      color: Colors.grey,
                      size: s(25),
                    )
                        : const SizedBox.shrink(),
                    onPressed: showIcon
                        ? () async {
                      setState(() {
                        focusedDropdown = label;
                        focusedField = null;
                        openedDropdowns.add(label);
                      });

                      final selected = await showModalBottomSheet<String>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.white,
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.85,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(s(20)),
                          ),
                        ),
                        builder: (context) {
                          return SafeArea(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(height: v(15)),
                                Text(
                                  'Select $label',
                                  style: TextStyle(
                                    fontSize: s(14),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: v(10)),
                                Flexible(
                                  child: ListView(
                                    shrinkWrap: true,
                                    children: items.map((item) {
                                      return ListTile(
                                        dense: false,
                                        title: Text(
                                          item,
                                          style: TextStyle(
                                            fontSize: s(14),
                                          ),
                                        ),
                                        trailing: value == item
                                            ? Icon(
                                          Icons.check,
                                          color: orange,
                                          size: s(22),
                                        )
                                            : null,
                                        onTap: () {
                                          Navigator.pop(context, item);
                                        },
                                      );
                                    }).toList(),
                                  ),
                                ),
                                SizedBox(height: v(10)),
                              ],
                            ),
                          );
                        },
                      );

                      if (!mounted) return;

                      setState(() {
                        openedDropdowns.remove(label);
                      });

                      if (selected != null) {
                        onChanged(selected);
                      }
                    }
                        : null,
                  ),
                ],
              ),
            ),
          ),

          // FLOATING LABEL
          Positioned(
            left: s(12),
            top: -v(7),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(5)),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: s(4),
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
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ]
                      : [],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DESCRIPTION TOOLBAR BUTTON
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

  // DESCRIPTION FIELD
  Widget descriptionBox() {
    return Container(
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
        border: Border.all(
          color: focusedField == 'Description'
              ? orange
              : borderColor,
          width: s(1.2),
        ),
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
                  setState(() => isBold = !isBold);
                },
              ),
              SizedBox(width: s(10)),
              toolbarButton(
                icon: Icons.format_italic,
                selected: isItalic,
                onTap: () {
                  setState(() => isItalic = !isItalic);
                },
              ),
              SizedBox(width: s(10)),
              toolbarButton(
                icon: Icons.format_underline,
                selected: isUnderline,
                onTap: () {
                  setState(() => isUnderline = !isUnderline);
                },
              ),
              SizedBox(width: s(10)),
              toolbarButton(
                icon: Icons.format_list_bulleted,
                selected: false,
                onTap: () {
                  final text = descriptionController.text;
                  final selection =
                      descriptionController.selection;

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

                  descriptionController.value =
                      TextEditingValue(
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
              controller: descriptionController,
              maxLength: 150,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: TextStyle(
                fontSize: s(14),
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your product description...',
                hintStyle: TextStyle(
                  fontSize: s(14),
                  color: Colors.grey,
                ),
                border: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
              onTap: () {
                setState(() {
                  focusedField = 'Description';
                  focusedDropdown = null;
                });
              },
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              '${descriptionController.text.length}/150',
              style: TextStyle(
                fontSize: s(12),
                color: Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // OCCASION BUTTON
  Widget occasionButton(String title) {
    bool selected = selectedOccasion == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedOccasion = title;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: s(12),
          vertical: v(8),
        ),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        toolbarHeight: v(56),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(25),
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

          // STEP INDICATOR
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

                  // BASIC DETAILS
                  Text(
                    'Basic Details',
                    style: TextStyle(
                      fontSize: s(17),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: v(3)),

                  Text(
                    'Tell us about your product',
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                  ),

                  orangeDivider(),

                  SizedBox(height: v(20)),

                  // PRODUCT NAME
                  productTextField(
                    label: 'Product Name',
                    hint: 'Enter Product Name...',
                    controller: productNameController,
                    required: true,
                  ),

                  SizedBox(height: v(20)),

                  // BRAND
                  productDropdown(
                    label: 'Brand',
                    hint: isLoadingBrands ? 'Loading...' : 'Select',
                    value: selectedBrand,
                    items: brandNames,
                    required: true,
                    onChanged: (value) {
                      if (value == null) return;

                      final selectedItem = brandData.firstWhere(
                            (item) => item['brand_name'].toString() == value,
                      );

                      setState(() {
                        selectedBrand = value;
                        selectedBrandId = int.parse(
                          selectedItem['id'].toString(),
                        );
                      });

                      debugPrint('SELECTED BRAND: $selectedBrand');
                      debugPrint('SELECTED BRAND ID: $selectedBrandId');
                    },
                  ),

                  SizedBox(height: v(20)),

                  // CATEGORY
                  productDropdown(
                    label: 'Category',
                    hint: isLoadingCategories ? 'Loading...' : 'Select',
                    value: selectedCategory,
                    items: categoryNames,
                    onChanged: (value) {
                      if (value == null) return;

                      final selectedItem = categoryData.firstWhere(
                            (item) => item['category'].toString() == value,
                      );

                      final int categoryId = int.parse(
                        selectedItem['id'].toString(),
                      );

                      setState(() {
                        selectedCategory = value;
                        selectedCategoryId = categoryId;

                        selectedSubcategory = null;
                        selectedSubcategoryId = null;
                        subCategoryData = [];
                      });

                      fetchSubCategories(categoryId);
                    },
                  ),

                  SizedBox(height: v(20)),

                  // SUBCATEGORY
                  productDropdown(
                    label: 'Subcategory',
                    hint: isLoadingSubCategories ? 'Loading...' : 'Select',
                    value: selectedSubcategory,
                    items: subCategoryNames,
                    onChanged: (value) {
                      if (value == null) return;

                      final selectedItem = subCategoryData.firstWhere(
                            (item) => item['sub_category'].toString() == value,
                      );

                      setState(() {
                        selectedSubcategory = value;
                        selectedSubcategoryId = int.parse(
                          selectedItem['id'].toString(),
                        );
                      });
                    },
                  ),

                  SizedBox(height: v(20)),

                  // PRODUCT TYPE
                  productTextField(
                    label: 'Product Type',
                    hint: 'Enter Product Type...',
                    controller: productTypeController,
                    required: true,
                  ),

                  SizedBox(height: v(20)),

                  // DESCRIPTION
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: v(7)),
                        child: descriptionBox(),
                      ),
                      Positioned(
                        left: s(12),
                        top: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(s(5)),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: s(4),
                          ),
                          child: Text(
                            "Description",
                            style: TextStyle(
                              fontSize: s(14),
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: v(20)),

                  // OCCASION
                  Text(
                    "Occasion",
                    style: TextStyle(
                      fontSize: s(17),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  orangeDivider(),

                  SizedBox(height: v(20)),

                  Wrap(
                    spacing: s(8),
                    runSpacing: v(8),
                    children: occasions.map((occasion) {
                      return occasionButton(occasion);
                    }).toList(),
                  ),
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
                      onPressed: isSaving ? null : saveBasicDetailsAndContinue,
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
