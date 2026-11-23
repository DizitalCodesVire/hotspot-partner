import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../user_provider.dart';
import 'homePageScreen.dart';

class NewProductNineScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSubmit;
  final VoidCallback? onSaveDraft;

  final String productId;

  const NewProductNineScreen({
    super.key,
    required this.productId,
    this.onBack,
    this.onSubmit,
    this.onSaveDraft,
  });

  @override
  State<NewProductNineScreen> createState() => _NewProductNineScreenState();
}

class _NewProductNineScreenState extends State<NewProductNineScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F2);
  final Color borderColor = const Color(0xFFE6E0DA);
  final Color darkGreen = const Color(0xFF0B6B0B);

  // ---------- MediaQuery Responsive Helpers ----------
  double get screenWidth => MediaQuery.of(context).size.width;

  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25).toDouble();

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20).toDouble();

  String get title => productData['product_name']?.toString() ?? '';

  String get brandName =>
      productData['brand_name']?.toString() ??
          productData['brand']?.toString() ??
          '';

  // ---------- Category / Subcategory ----------
  String _readName(dynamic value) {
    if (value == null) return '';
    if (value is Map) {
      return (value['name'] ??
          value['category_name'] ??
          value['subcategory_name'] ??
          '')
          .toString()
          .trim();
    }
    return value.toString().trim();
  }

  String _firstNonEmpty(List<String> keys) {
    for (final key in keys) {
      final value = _readName(productData[key]);
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  String get categoryName {
    final fromApi = _firstNonEmpty([
      'category_name',
      'categoryName',
      'category',
    ]);
    if (fromApi.isNotEmpty) return fromApi;

    return context.read<UserProvider>().selectedCategoryName ?? '';
  }

  String get subcategoryName {
    final fromApi = _firstNonEmpty([
      'subcategory_name',
      'sub_category_name',
      'subCategoryName',
      'subcategory',
      'sub_category',
    ]);
    if (fromApi.isNotEmpty) return fromApi;

    return context.read<UserProvider>().selectedSubcategoryName ?? '';
  }

  String get productType => productData['product_type']?.toString() ?? '';

  double get mrp => double.tryParse(productData['mrp']?.toString() ?? '') ?? 0;

  double get selling =>
      double.tryParse(productData['selling_price']?.toString() ?? '') ?? 0;

  List<String> get images => context.watch<UserProvider>().productImages;

  List<Map<String, dynamic>> get variants {
    try {
      final raw = productData['product_variants'];

      if (raw == null) return [];

      final decoded = raw is String ? jsonDecode(raw) : raw;

      if (decoded is List) {
        return decoded
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (e) {
      debugPrint('VARIANTS PARSE ERROR: $e');
    }

    return [];
  }

  List<String> get colors {
    return variants
        .map((item) => item['colour']?.toString() ?? '')
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();
  }

  List<String> get sizes {
    return variants
        .map((item) => item['size']?.toString() ?? '')
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();
  }

  Color getVariantColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      case 'blue':
        return Colors.blue;
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }

  final List<String> checklist = const [
    'Images Added (10)',
    'Basic Details Competed',
    'Variant & SKU Completed',
    'Size chart & fit guide set',
    'Price & tex Details added',
    'Inventory Stocks set',
    'Delivery & return policy set',
  ];

  int selectedThumb = 0;
  int selectedColor = 0;
  int selectedSize = 0;

  String fmt(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  int get discountPercent {
    if (mrp > 0 && selling <= mrp) {
      return ((mrp - selling) / mrp * 100).round();
    }
    return 0;
  }

  int get productStepStatus =>
      int.tryParse(
        productData['product_step_status']?.toString() ?? '',
      ) ??
          0;

  bool isSubmitting = false;
  Map<String, dynamic> productData = {};
  bool previewDataLoaded = false;

  Future<void> submitProduct() async {
    if (isSubmitting) return;

    final userProvider = context.read<UserProvider>();

    final int? partnerId = int.tryParse(userProvider.profileId.toString());

    final int? productIdValue = int.tryParse(widget.productId);

    final String token = userProvider.bearerToken ?? '';

    if (partnerId == null || productIdValue == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Partner ID, Product ID or Token missing')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/product-final-submit',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'partner_id': partnerId,
          'product_id': productIdValue,
        }),
      );

      debugPrint('FINAL SUBMIT STATUS: ${response.statusCode}');
      debugPrint('FINAL SUBMIT RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        final int? step9Status = int.tryParse(
          responseData['data']?['product_step_status']?.toString() ?? '',
        );

        if (step9Status != 9) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Product submission verification failed. Status: $step9Status',
              ),
            ),
          );
          return;
        }
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['message'] ?? 'Product submitted successfully',
            ),
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomePageScreen(),
          ),
              (route) => false,
        );
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['message'] ?? 'Product submission failed',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('FINAL SUBMIT ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!previewDataLoaded) {
      final userProvider = context.read<UserProvider>();

      productData = Map<String, dynamic>.from(
        userProvider.productPreviewData,
      );

      debugPrint(
        'PROVIDER CATEGORY: ${userProvider.selectedCategoryName}',
      );
      debugPrint(
        'PROVIDER SUBCATEGORY: ${userProvider.selectedSubcategoryName}',
      );

      previewDataLoaded = true;

      debugPrint('STEP 9 PREVIEW DATA: ${jsonEncode(productData)}');
      debugPrint('STEP 9 PREVIEW IMAGES: ${userProvider.productImages}');
      debugPrint(
        'STEP 9 CATEGORY: "$categoryName" | SUBCATEGORY: "$subcategoryName"',
      );
    }
  }

  // ---------- Section Heading ----------
  Widget buildSectionHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Preview your Product",
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: v(5)),
        Text(
          "Check all details before submitting",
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

  // ---------- Step Indicator (9 Steps Active) ----------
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
                    color: orange,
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
                      color: Colors.white,
                    ),
                  ),
                ),
                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: orange,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ---------- Image Helpers ----------
  Widget buildImage(String? path, {double radius = 10}) {
    Widget placeholder = Container(
      color: const Color(0xFFE9E3DD),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: Colors.grey,
        size: s(24),
      ),
    );

    Widget child;

    if (path == null || path.isEmpty) {
      child = placeholder;
    } else if (path.startsWith('http')) {
      child = Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    } else {
      child = Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.expand(child: child),
    );
  }

  String? imageAt(int index) => index < images.length ? images[index] : null;

  Widget buildImageSection() {
    final thumbCount =
    images.isEmpty ? 1 : (images.length < 3 ? images.length : 3);
    return SizedBox(
      width: s(100),
      child: Column(
        children: [
          SizedBox(
            width: s(100),
            height: v(130),
            child: buildImage(imageAt(selectedThumb), radius: s(10)),
          ),
          SizedBox(height: v(10)),
          Row(
            children: List.generate(thumbCount, (i) {
              final bool isSelected = selectedThumb == i;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == thumbCount - 1 ? 0 : s(4),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => selectedThumb = i);
                    },
                    child: Container(
                      height: v(41),
                      width: s(31),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(s(5)),
                        border: Border.all(
                          color: isSelected ? orange : Colors.transparent,
                          width: s(1.5),
                        ),
                      ),
                      child: buildImage(
                        imageAt(i),
                        radius: s(5),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---------- Right Side Information ----------
  Widget buildColorDots() {
    // Only selected colors from product_variants
    final List<String> previewColors = colors;

    if (previewColors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: previewColors.map((colorName) {
        final bool isWhite = colorName.toLowerCase() == 'white';

        return Container(
          margin: EdgeInsets.only(right: s(5)),
          padding: EdgeInsets.all(s(2)),
          child: Container(
            width: s(20),
            height: s(20),
            decoration: BoxDecoration(
              color: isWhite
                  ? const Color(0xFFF2F2F2)
                  : getVariantColor(colorName),
              borderRadius: BorderRadius.circular(s(5)),
              border: Border.all(
                color: isWhite
                    ? const Color(0xFF999999)
                    : Colors.grey.shade300,
                width: 1,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildSizeChips() {
    // Only selected sizes from product_variants
    final List<String> previewSizes = sizes;

    if (previewSizes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Text(
          'Size',
          style: TextStyle(
            fontSize: s(14),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(width: s(10)),
        Flexible(
          child: Wrap(
            spacing: s(6),
            runSpacing: v(6),
            children: previewSizes.map((size) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(12),
                  vertical: v(5),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E9E9),
                  borderRadius: BorderRadius.circular(s(10)),
                ),
                child: Text(
                  size,
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildInfoSection() {
    final String previewCategory = categoryName;
    final String previewProductType = subcategoryName;

    // Product Name directly from Step 8 API response
    final String previewTitle = productData['product_name']?.toString() ?? '';

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Name
          Text(
            previewTitle,
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),

          SizedBox(height: v(10)),

          // Category • Product Type
          Row(
            children: [
              Flexible(
                child: Text(
                  previewCategory,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
              ),

              if (previewCategory.isNotEmpty &&
                  previewProductType.isNotEmpty) ...[
                SizedBox(width: s(6)),
                Container(
                  width: s(4),
                  height: s(4),
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: s(6)),
              ],

              Flexible(
                child: Text(
                  previewProductType,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: v(10)),

          // Selling Price and MRP
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  '₹${fmt(selling)}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(22),
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(width: s(10)),
              Padding(
                padding: EdgeInsets.only(bottom: v(5)),
                child: Text(
                  '₹${fmt(mrp)}',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: v(10)),

          // Discount
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: s(12),
              vertical: v(4),
            ),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(s(20)),
            ),
            child: Text(
              '$discountPercent% off',
              style: TextStyle(
                fontSize: s(14),
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),

          SizedBox(height: v(10)),

          // Dynamic Colours
          buildColorDots(),

          SizedBox(height: v(10)),

          // Dynamic Sizes
          buildSizeChips(),
        ],
      ),
    );
  }

  // ---------- Dashed Divider ----------
  Widget buildDashedDivider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dashWidth = s(4);
        final dashSpace = s(3);

        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(count, (_) {
            return SizedBox(
              width: dashWidth,
              height: v(1),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFFCFCFCF),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // ---------- Checklist ----------
  Widget buildCheckItem(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(7)),
      child: Row(
        children: [
          Container(
            width: s(18),
            height: s(18),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(s(4)),
            ),
            child: Icon(
              Icons.check,
              size: s(14),
              color: Colors.white,
            ),
          ),
          SizedBox(width: s(10)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: s(14),
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProductDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Details',
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: Colors.black,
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
        SizedBox(height: v(15)),
        ...checklist.map(buildCheckItem),
      ],
    );
  }

  // ---------- White Card With Shadow ----------
  Widget buildCard({required Widget child}) {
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

  // ---------- Bottom Buttons ----------
  Widget buildBottomButtons() {
    return Container(
      color: background,
      padding: EdgeInsets.fromLTRB(
        s(14),
        v(15),
        s(14),
        v(60),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: v(45),
            child: ElevatedButton(
              onPressed: isSubmitting ? null : submitProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                elevation: s(2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(s(10)),
                ),
              ),
              child: isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                "SUBMIT",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: s(16),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
        ],
      ),
    );
  }

  // ---------- Main Build ----------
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
          onPressed: widget.onBack ?? () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(24),
          ),
        ),
        title: Text(
          "New Products",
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
              padding: EdgeInsets.symmetric(horizontal: s(17)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionHeading(),
                  SizedBox(height: v(25)),

                  // ---------- Card: Preview ----------
                  buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildImageSection(),
                            SizedBox(width: s(15)),
                            buildInfoSection(),
                          ],
                        ),
                        SizedBox(height: v(15)),
                        buildDashedDivider(),
                        SizedBox(height: v(15)),
                        buildProductDetails(),
                        SizedBox(height: v(5)),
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