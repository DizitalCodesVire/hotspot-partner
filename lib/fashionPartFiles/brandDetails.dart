import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'storeInfoScreen.dart';

class BrandDetailsScreen extends StatefulWidget {
  const BrandDetailsScreen({super.key});

  @override
  State<BrandDetailsScreen> createState() => _BrandDetailsScreenState();
}

class _BrandDetailsScreenState extends State<BrandDetailsScreen> {
  static const Color orange = Color(0xFFF58220);
  static const Color background = Color(0xFFF2F2F2);
  static const Color border = Color(0xFFF3D5C0);

  // Responsive dimensions based on the device screen size.
  double s(double value) {
    final double width = MediaQuery.of(context).size.width;
    return value * (width / 411).clamp(0.85, 1.25);
  }

  double v(double value) {
    final double height = MediaQuery.of(context).size.height;
    return value * (height / 890).clamp(0.80, 1.20);
  }

  final brandController = TextEditingController();
  final skuController = TextEditingController();
  final sellingPriceController = TextEditingController();
  final onlinePercentageController = TextEditingController();
  final instagramController = TextEditingController();
  final websiteController = TextEditingController();

  final brandFocus = FocusNode();
  final skuFocus = FocusNode();
  final priceFocus = FocusNode();
  final onlineFocus = FocusNode();
  final instagramFocus = FocusNode();
  final websiteFocus = FocusNode();

  // API CATEGORY DATA
  List<String> categories = [];

  final Map<String, int> categoryIds = {};

  bool isLoadingCategories = false;

  // Selected categories and their subcategories.
  final Map<String, List<String>> selectedCategories = {};
  final Map<String, List<int>> selectedSubcategoryIds = {};

  final Map<String, bool> marketplaces = {
    'Amazon': false,
    'Flipkart': false,
    'Meesho': false,
    'TATA Cliq': false,
  };

  bool showCategoryOptions = false;
  String? primaryCategory;

  // Temporary selection in the primary category sheet.
  String? pendingCategory;

  File? logoFile;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    for (final node in [
      brandFocus,
      skuFocus,
      priceFocus,
      onlineFocus,
      instagramFocus,
      websiteFocus,
    ]) {
      node.addListener(_onFocusChanged);
    }
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    if (isLoadingCategories) return;

    setState(() {
      isLoadingCategories = true;
    });

    try {
      final user = context.read<UserProvider>();
      final String token = user.bearerToken ?? '';

      if (token.isEmpty) {
        debugPrint('Category API: Authentication token missing');
        return;
      }

      const String url =
          'https://dizitalcodes.com/api/v1/fashion/fashion-category-list';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('CATEGORY API STATUS: ${response.statusCode}');
      debugPrint('CATEGORY API RESPONSE: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 && decoded['success'] == true) {
        final List<dynamic> data = decoded['data'] ?? [];

        if (!mounted) return;

        setState(() {
          categories.clear();
          categoryIds.clear();

          for (final item in data) {
            final String category =
                item['category']?.toString() ?? '';

            final int? id = int.tryParse(
              item['id']?.toString() ?? '',
            );

            if (category.isNotEmpty && id != null) {
              categories.add(category);
              categoryIds[category] = id;
            }
          }
        });
      } else {
        debugPrint(
          'CATEGORY API ERROR: ${decoded['message']}',
        );
      }
    } catch (e) {
      debugPrint('CATEGORY API EXCEPTION: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingCategories = false;
        });
      }
    }
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    brandController.dispose();
    skuController.dispose();
    sellingPriceController.dispose();
    onlinePercentageController.dispose();
    instagramController.dispose();
    websiteController.dispose();

    for (final node in [
      brandFocus,
      skuFocus,
      priceFocus,
      onlineFocus,
      instagramFocus,
      websiteFocus,
    ]) {
      node.removeListener(_onFocusChanged);
      node.dispose();
    }
    super.dispose();
  }

  Future<File?> compressLogo(File file) async {
    const int maxSize = 200 * 1024;

    for (final quality in [80, 65, 50, 35, 25]) {
      final targetPath =
          '${Directory.systemTemp.path}/brand_logo_${DateTime.now().microsecondsSinceEpoch}.jpg';

      final compressed = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: quality,
        minWidth: 1000,
        minHeight: 1000,
        format: CompressFormat.jpeg,
      );

      if (compressed != null) {
        final compressedFile = File(compressed.path);
        final size = await compressedFile.length();

        if (size <= maxSize) {
          return compressedFile;
        }
      }
    }

    return null;
  }

  Future<void> pickLogo(ImageSource source) async {
    try {
      final picker = ImagePicker();

      final picked = await picker.pickImage(
        source: source,
        imageQuality: 100,
      );

      if (picked == null) return;

      final File originalFile = File(picked.path);

      final File? compressedFile = await compressLogo(originalFile);

      if (!mounted) return;

      if (compressedFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to reduce the logo size below 200 KB.'),
          ),
        );
        return;
      }

      setState(() {
        logoFile = compressedFile;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Brand logo compressed successfully.'),
        ),
      );
    } catch (e) {
      debugPrint('LOGO COMPRESSION ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to process brand logo.'),
          ),
        );
      }
    }
  }

  void showLogoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(s(20), v(20), s(20), v(55)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(s(22)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(sheetContext),
                    child: Icon(
                      Icons.close,
                      size: s(25),
                      color: Colors.black,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      "Brand Logo",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: s(18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (logoFile != null)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          logoFile = null;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: Icon(
                        Icons.delete_outline,
                        size: s(25),
                        color: Color(0xFFF58220),
                      ),
                    )
                  else
                    SizedBox(width: s(25)),
                ],
              ),
              SizedBox(height: v(15)),
              const Divider(),
              SizedBox(height: v(10)),

              ListTile(
                leading: Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xFFF58220),
                  size: s(26),
                ),
                title: Text("Camera"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickLogo(ImageSource.camera);
                },
              ),

              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFFF58220),
                  size: s(26),
                ),
                title: Text("Gallery"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickLogo(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // PRIMARY CATEGORY SHEET
  void openCategorySheet() {
    if (isLoadingCategories) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait, categories are loading.'),
        ),
      );
      return;
    }

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No categories available.'),
        ),
      );
      return;
    }
    pendingCategory = primaryCategory;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, sheetSetState) {
            return Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                height: MediaQuery.of(context).size.height * 0.62,
                padding: EdgeInsets.all(s(10)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(s(10)),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final selected = pendingCategory == category;

                          return CheckboxListTile(
                            value: selected,
                            activeColor: orange,
                            contentPadding:
                            EdgeInsets.symmetric(horizontal: s(5)),
                            title: Text(
                              category,
                              style: TextStyle(fontSize: s(14)),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(s(10)),
                            ),
                            onChanged: (checked) {
                              sheetSetState(() {
                                pendingCategory =
                                checked == true ? category : null;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    SizedBox(height: v(15)),
                    SizedBox(
                      width: double.infinity,
                      height: v(45),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(s(10)),
                          ),
                        ),
                        onPressed: () {
                          final categoryToOpen = pendingCategory;

                          if (categoryToOpen == null) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text("Please select a category"),
                              ),
                            );
                            return;
                          }

                          Navigator.pop(sheetContext);

                          Future.delayed(
                            const Duration(milliseconds: 300),
                                () {
                              if (!mounted) return;
                              openSubcategorySheet(categoryToOpen);
                            },
                          );
                        },
                        child: Text(
                          "DONE",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // SUBCATEGORY SHEET
  Future<void> openSubcategorySheet(String category) async {
    final int? categoryId = categoryIds[category];

    if (categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category ID not found.'),
        ),
      );
      return;
    }

    try {
      final user = context.read<UserProvider>();
      final String token = user.bearerToken ?? '';

      if (token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication token missing.'),
          ),
        );
        return;
      }

      const String url =
          'https://dizitalcodes.com/api/v1/fashion/fashion-sub-category-list';

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'category_id': categoryId,
        }),
      );
      final decoded = jsonDecode(response.body);
      debugPrint('FASHION BRAND API STATUS: ${response.statusCode}');
      debugPrint('FASHION BRAND API RESPONSE: ${response.body}');
      debugPrint('FASHION BRAND API SUCCESS: ${decoded['success']}');
      debugPrint('SUBCATEGORY API STATUS: ${response.statusCode}');
      debugPrint('SUBCATEGORY API RESPONSE: ${response.body}');

      // final decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded['success'] != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message']?.toString() ??
                  'Unable to load subcategories.',
            ),
          ),
        );
        return;
      }

      final List<dynamic> data = decoded['data'] ?? [];

      final Map<String, int> subcategoryIdMap = {
        for (final item in data)
          if (item['sub_category'] != null && item['id'] != null)
            item['sub_category'].toString():
            int.parse(item['id'].toString()),
      };

      final List<String> options = data
          .map(
            (item) => item['sub_category']?.toString() ?? '',
      )
          .where((item) => item.isNotEmpty)
          .toList();

      if (!mounted) return;

      if (options.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No subcategories found.'),
          ),
        );
        return;
      }

      // Existing selections remain selected when editing.
      final List<String> tempSelected = List<String>.from(
        selectedCategories[category] ?? [],
      );

      List<int> tempSelectedIds = List<int>.from(
        selectedSubcategoryIds[category] ??
            tempSelected
                .map((item) => subcategoryIdMap[item])
                .whereType<int>()
                .toList(),
      );

      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, sheetSetState) {
              return FractionallySizedBox(
                heightFactor: 0.65,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(s(20)),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        s(15), v(12), s(15), v(12),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: s(80),
                            height: v(5),
                            decoration: BoxDecoration(
                              color: Colors.black12,
                              borderRadius: BorderRadius.circular(s(5)),
                            ),
                          ),

                          SizedBox(height: v(20)),

                          Text(
                            "Select your sub-Category",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: s(18),
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),

                          SizedBox(height: v(20)),

                          Expanded(
                            child: ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: options.length,
                              separatorBuilder: (context, index) =>
                                  SizedBox(height: v(10)),
                              itemBuilder: (context, index) {
                                final item = options[index];
                                final isSelected =
                                tempSelected.contains(item);

                                return InkWell(
                                  borderRadius: BorderRadius.circular(s(10)),
                                  onTap: () {
                                    sheetSetState(() {
                                      if (tempSelected.contains(item)) {
                                        tempSelected.remove(item);
                                        final id = subcategoryIdMap[item];
                                        if (id != null) tempSelectedIds.remove(id);
                                      } else {
                                        tempSelected.add(item);
                                        final id = subcategoryIdMap[item];
                                        if (id != null && !tempSelectedIds.contains(id)) {
                                          tempSelectedIds.add(id);
                                        }
                                      }
                                    });
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                      milliseconds: 150,
                                    ),
                                    height: v(57),
                                    padding: EdgeInsets.symmetric(horizontal: s(10)),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(s(10)),
                                      border: Border.all(
                                        color: isSelected
                                            ? orange
                                            : const Color(0xFFEAEAEA),
                                        width: isSelected ? 1.2 : 0.8,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.035),
                                          blurRadius: s(6),
                                          offset: Offset(s(0), v(2)),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: s(35),
                                          height: v(35),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF1E5),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: const Color(0xFFFFE1C8),
                                            ),
                                          ),
                                          child: ClipOval(
                                            child: Image.asset(
                                              "assets/images/categoryImage.png",
                                              fit: BoxFit.cover,
                                              width: s(35),
                                              height: v(35),
                                            ),
                                          ),
                                        ),

                                        SizedBox(width: s(15)),

                                        Expanded(
                                          child: Text(
                                            item,
                                            style: TextStyle(
                                              fontSize: s(15),
                                              color: Colors.black87,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),

                                        SizedBox(
                                          width: s(25),
                                          height: v(30),
                                          child: Checkbox(
                                            value: isSelected,
                                            activeColor: orange,
                                            checkColor: Colors.white,
                                            side: BorderSide(
                                              color: Color(0xFFD6D6D6),
                                              width: s(1),
                                            ),
                                            materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                            visualDensity:
                                            VisualDensity.compact,
                                            onChanged: (checked) {
                                              sheetSetState(() {
                                                if (checked == true) {
                                                  if (!tempSelected.contains(item)) {
                                                    tempSelected.add(item);
                                                  }

                                                  final id = subcategoryIdMap[item];
                                                  if (id != null && !tempSelectedIds.contains(id)) {
                                                    tempSelectedIds.add(id);
                                                  }
                                                } else {
                                                  tempSelected.remove(item);

                                                  final id = subcategoryIdMap[item];
                                                  if (id != null) tempSelectedIds.remove(id);
                                                }
                                              });
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          SizedBox(height: v(20)),

                          SizedBox(
                            width: double.infinity,
                            height: v(45),
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  selectedCategories[category] =
                                  List<String>.from(tempSelected);

                                  selectedSubcategoryIds[category] =
                                  List<int>.from(tempSelectedIds);

                                  primaryCategory = category;
                                });

                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: orange,
                                foregroundColor: Colors.white,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(s(10)),
                                ),
                              ),
                              child: Text(
                                "DONE",
                                style: TextStyle(
                                  fontSize: s(16),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      debugPrint('SUBCATEGORY API ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to load subcategories: $e'),
          ),
        );
      }
    }
  }

  // Heading text
  Widget heading(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: v(9)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          SizedBox(height: v(5)),
          SizedBox(
            width: s(50),
            child: Divider(
              height: v(3),
              thickness: 3,
              color: orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget inputBox({
    required String hint,
    required TextEditingController controller,
    required FocusNode focusNode,
    String label = '',
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return SizedBox(
      height: v(55),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 7,
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                border: Border.all(
                  color: focusNode.hasFocus
                      ? orange
                      : const Color(0xFFD6D6D6),
                  width: focusNode.hasFocus ? 1.5 : 1,
                ),
                boxShadow: focusNode.hasFocus
                    ? [
                  BoxShadow(
                    color: orange.withOpacity(0.12),
                    blurRadius: s(7),
                    spreadRadius: s(1),
                    offset: Offset(s(0), v(2)),
                  ),
                ]
                    : [],
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                keyboardType: keyboardType,
                maxLines: maxLines,
                style: TextStyle(fontSize: s(14)),
                decoration: InputDecoration(
                  // labelText: label.isEmpty ? null : label,
                  hintText: hint,
                  hintStyle: TextStyle(
                    fontSize: s(14),
                    color: Colors.black45,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: s(10),
                    vertical: v(10),
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ),
          if (label.isNotEmpty)
            Positioned(
              left: 15,
              top: 0,
              child: Container(
                height: v(15),
                padding: EdgeInsets.fromLTRB(s(8), v(2), s(8), v(2)),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(s(5)),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(12),
                    color: Colors.black,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Category card box
  Widget categoryChip(String category, String item) {
    return Container(
      margin: EdgeInsets.only(right: s(10), bottom: v(8)),
      padding: EdgeInsets.only(left: s(10), top: v(8), right: s(10), bottom: v(8)),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F2EF),
        borderRadius: BorderRadius.circular(s(10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item,
            style: TextStyle(fontSize: s(13),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: s(10)),
          InkWell(
            onTap: () {
              setState(() {
                selectedCategories[category]?.remove(item);
              });
            },
            child: Padding(
              padding: EdgeInsets.all(s(4)),
              child: Icon(
                Icons.close,
                size: s(16),
                color: orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget categoryCard(String category) {
    final items = selectedCategories[category] ?? [];

    return Container(
      margin: EdgeInsets.only(bottom: v(8)),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: s(6),
            offset: Offset(s(0), v(2)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: s(15),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    selectedCategories.remove(category);

                    if (primaryCategory == category) {
                      primaryCategory = selectedCategories.isEmpty
                          ? null
                          : selectedCategories.keys.first;
                    }
                  });
                },
                child: Text(
                  "Remove",
                  style: TextStyle(
                    color: orange,
                    fontSize: s(15),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: v(20)),
          Wrap(
            children: items.map((item) {
              return categoryChip(category, item);
            }).toList(),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => openSubcategorySheet(category),
              icon: Icon(Icons.add,
                  size: s(20),
                  fontWeight: FontWeight.bold),
              label: Text(
                "Add subcategory",
                style: TextStyle(
                    fontSize: s(15),
                    fontWeight: FontWeight.bold
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: orange,
                padding: EdgeInsets.zero,
                minimumSize: Size(0, 35),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget marketplaceRow(String name) {
    return SizedBox(
      height: v(36),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: s(15),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // E-commerce detail
          SizedBox(
            height: v(24),
            width: s(24),
            child: Checkbox(
              value: marketplaces[name],
              activeColor: orange,
              side: BorderSide(
                color: Colors.black26,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(s(4)),
              ),
              onChanged: (value) {
                setState(() {
                  marketplaces[name] = value ?? false;
                });
              },
            ),
          ),
        ],
      ),
    );
  }


  Future<void> submitForm() async {
    if (isSaving) return;

    FocusScope.of(context).unfocus();

    // REQUIRED FIELD VALIDATION
    if (brandController.text.trim().isEmpty ||
        skuController.text.trim().isEmpty ||
        sellingPriceController.text.trim().isEmpty ||
        onlinePercentageController.text.trim().isEmpty ||
        primaryCategory == null ||
        logoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields.'),
        ),
      );
      return;
    }

    // SELECTED CATEGORY ID
    final int? categoryId = categoryIds[primaryCategory];

    // API accepts one subCategory_id
    final List<int> subIds =
        selectedSubcategoryIds[primaryCategory] ?? [];

    if (categoryId == null || subIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select category and subcategory.'),
        ),
      );
      return;
    }

    // GET USER TOKEN AND PARTNER ID
    final userProvider = context.read<UserProvider>();
    final token = userProvider.bearerToken;
    final partnerId = int.tryParse(userProvider.profileId ?? '');

    if (token == null || token.isEmpty || partnerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User authentication details not found.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // CONVERT LOGO TO BASE64
      final String? base64Logo =
      await convertToBase64(logoFile!.path);

      if (base64Logo == null) {
        throw Exception('Brand logo conversion failed');
      }

      final String logoDataUrl =
          'data:image/jpeg;base64,$base64Logo';

      debugPrint('LOGO DATA URL START: ${logoDataUrl.substring(0, 30)}');
      debugPrint('LOGO DATA URL LENGTH: ${logoDataUrl.length}');
      debugPrint('LOGO FILE PATH: ${logoFile!.path}');

      // SELECTED MARKETPLACES
      final selectedMarketplaces = marketplaces.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      final String ecommerceDetails =
          'Available on ${selectedMarketplaces.join(' and ')}';

      // BRAND API
      const String url =
          'https://dizitalcodes.com/api/v1/fashion/fashion-brand';

      final Map<String, dynamic> requestBody = {
        'partner_id': partnerId,
        'brand_name': brandController.text.trim(),
        'brand_logo': logoDataUrl,
        'category_id': categoryId,
        'subCategory_id': subIds.first,
        'total_sku': skuController.text.trim(),
        'average_sell_price': sellingPriceController.text.trim(),
        'percentage_online': onlinePercentageController.text.trim(),
        'e_commerce_details': ecommerceDetails,
        'social_link': instagramController.text.trim(),
        'website_url': websiteController.text.trim(),
      };

      final debugRequest = Map<String, dynamic>.from(requestBody);
      debugRequest['brand_logo'] = '[BASE64 IMAGE]';

      debugPrint('FASHION BRAND SAVE REQUEST: $debugRequest');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('FASHION BRAND SAVE STATUS: ${response.statusCode}');
      debugPrint('FASHION BRAND SAVE RESPONSE: ${response.body}');

      final decoded = jsonDecode(response.body);

      debugPrint(
        'FASHION BRAND SAVE SUCCESS: ${decoded['success']}',
      );

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['success'] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message'] ?? 'Brand details saved successfully.',
            ),
          ),
        );

        Navigator.pop(context, true);
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message'] ?? 'Unable to save brand details.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('FASHION BRAND SAVE ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Something went wrong while saving brand details.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<String?> convertToBase64(String? path) async {
    try {
      if (path == null) return null;

      final result = await FlutterImageCompress.compressWithFile(
        path,
        minWidth: 800,
        minHeight: 800,
        quality: 40,
        format: CompressFormat.jpeg,
      );

      if (result == null) return null;

      return base64Encode(result);
    } catch (e) {
      debugPrint('BASE64 ERROR: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Brand Details",
          style: TextStyle(
            fontSize: s(16),
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: const BackButton(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(s(15), v(13), s(15), v(13)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading("Your Brand"),
              Text(
                "(Max file size 200kb)",
                style: TextStyle(
                  fontSize: s(16),
                  color: Colors.black54,
                ),
              ),
              SizedBox(height: v(10)),
              inputBox(
                hint: "Enter your brand",
                controller: brandController,
                focusNode: brandFocus,
              ),

              SizedBox(height: v(20)),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: showLogoOptions,
                    child: Container(
                      width: s(60),
                      height: v(60),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(s(10)),
                        border: Border.all(
                          color: Colors.black12,
                        ),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (logoFile != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(s(10)),
                              child: Image.file(
                                logoFile!,
                                width: s(60),
                                height: v(60),
                                fit: BoxFit.cover,
                              ),
                            ),
                          if (logoFile == null)
                            Center(
                              child: Icon(
                                Icons.add_circle,
                                size: s(25),
                                color: orange,
                              ),
                            ),
                          if (logoFile != null)
                            Positioned(
                              top: -v(7),
                              right: -s(7),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    logoFile = null;
                                  });
                                },
                                child: Container(
                                  width: s(21),
                                  height: v(21),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: orange,
                                      width: s(1),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    size: s(15),
                                    color: orange,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: v(5)),
                  Text(
                    "Brand Logo",
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),

              SizedBox(height: v(20)),
              heading("Category you sell"),

              SizedBox(height: v(16),),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        showCategoryOptions = !showCategoryOptions;
                      });
                    },
                    child: Container(
                      height: v(45),
                      padding: EdgeInsets.symmetric(horizontal: s(10)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(s(10)),
                        border: Border.all(
                          color: const Color(0x66ED8023),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: orange.withOpacity(0.08),
                            blurRadius: s(6),
                            offset: Offset(s(0), v(2)),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  top: -v(15),
                                  left: 0,
                                  child: Container(
                                    padding: EdgeInsets.fromLTRB(s(8), v(0), s(8), v(0)),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(s(5)),
                                    ),
                                    child: Text(
                                      "Select Primary Category",
                                      style: TextStyle(
                                        fontSize: s(12),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: v(5)),
                                  child: Text(
                                    primaryCategory ?? 'Select',
                                    style: TextStyle(
                                      fontSize: s(14),
                                      color: Colors.black45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            showCategoryOptions
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: s(25),
                            color: Colors.black54,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Category list TextField
                  if (showCategoryOptions) ...[
                    SizedBox(height: v(6)),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(s(10)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(s(10)),
                        // border: Border.all(
                        //   color: const Color(0x66ED8023),
                        // ),
                        boxShadow: [
                          BoxShadow(
                            color: orange.withOpacity(0.08),
                            blurRadius: s(6),
                            offset: Offset(s(0), v(2)),
                          ),
                        ],
                      ),
                      child: Container(
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height * 0.48,
                        padding: EdgeInsets.all(s(10)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: categories.map((category) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: v(4)),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      primaryCategory = category;
                                      showCategoryOptions = false;
                                    });

                                    openSubcategorySheet(category);
                                  },
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          category,
                                          style: TextStyle(
                                            fontSize: s(15),
                                            fontWeight: FontWeight.w500,
                                            color: Color(0x99000000),
                                          ),
                                        ),
                                      ),
                                      Radio<String>(
                                        value: category,
                                        groupValue: primaryCategory,
                                        activeColor: orange,
                                        materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                        onChanged: (value) {
                                          if (value == null) return;

                                          setState(() {
                                            primaryCategory = value;
                                            showCategoryOptions = false;
                                          });

                                          openSubcategorySheet(value);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: v(15)),

              ...selectedCategories.keys.toList().map(categoryCard),

              SizedBox(height: v(20)),
              heading("Business & E-Commerce Details"),
              Text(
                "Enter Number of SKUs sold, average selling price and "
                    "online business details.",
                style: TextStyle(
                  fontSize: s(14),
                  height: 1.35,
                ),
              ),
              SizedBox(height: v(15)),

              Container(
                width: double.infinity,
                height: v(62),
                padding: EdgeInsets.all(s(10)),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F2DC),
                  borderRadius: BorderRadius.circular(s(10)),
                  border: Border.all(
                    color: const Color(0xFFC9E4B9),
                  ),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "Sellers who filled this section had ",
                        style: TextStyle(
                          fontSize: s(15),
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                          letterSpacing: 0.45,
                          color: Color(0xFF39842C),
                        ),
                      ),
                      TextSpan(
                        text: "80% chance of selection.",
                        style: TextStyle(
                          fontSize: s(15),
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                          letterSpacing: 0,
                          color: Color(0xFF39842C),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: v(30)),

              inputBox(
                label: "Total SKU",
                hint: "Enter SKUs...",
                controller: skuController,
                focusNode: skuFocus,
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: v(20)),

              inputBox(
                label: "Average Selling Price",
                hint: "Enter average selling price...",
                controller: sellingPriceController,
                focusNode: priceFocus,
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: v(20)),

              inputBox(
                label: "Online Business %",
                hint: "Enter your business % online...",
                controller: onlinePercentageController,
                focusNode: onlineFocus,
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: v(20)),

              heading("Business & E-Commerce Details"),

              ...marketplaces.keys.map(marketplaceRow),

              SizedBox(height: v(30)),

              inputBox(
                label: "Brand instagram link page rune by you",
                hint: "Enter Link ...",
                controller: instagramController,
                focusNode: instagramFocus,
              ),

              SizedBox(height: v(20)),

              inputBox(
                label: "Brand website url run by you",
                hint: "Enter url...",
                controller: websiteController,
                focusNode: websiteFocus,
              ),

              SizedBox(height: v(30)),

              SizedBox(
                width: double.infinity,
                height: v(45),
                child: ElevatedButton(
                  onPressed: submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(s(10)),
                    ),
                  ),
                  child: Text(
                    "SUBMIT",
                    style: TextStyle(
                      fontSize: s(16),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}