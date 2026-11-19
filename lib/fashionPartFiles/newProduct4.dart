import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'newProduct5.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

class NewProductFourScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String productId;

  const NewProductFourScreen({
    super.key,
    required this.productId,
    this.onBack,
    this.onNext,
  });

  @override
  State<NewProductFourScreen> createState() => _NewProductFourScreenState();
}

class _NewProductFourScreenState extends State<NewProductFourScreen> {
  final Color primaryOrange = const Color(0xFFF58220);
  final Color backgroundColor = const Color(0xFFF2F2F7);
  final Color borderColor = const Color(0xFFE6E0DA);

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  String selectedVariant = 'Colour + Size';
  bool isSaving = false;
  bool isLoadingVariants = false;

// COLOURS
  List<String> availableColors = ['Black', 'White', 'Blue'];
  List<String> selectedColors = ['Black', 'White', 'Blue'];

// SIZES
  List<String> availableSizes = ['S', 'M', 'L', 'XL'];
  List<String> selectedSizes = [];

// PRODUCT VARIANTS
  List<Map<String, dynamic>> productData = [
    {
      'colour': 'Black',
      'size': 'M',
      'sku': 'SHIRT-BLK-M',
      'stock': 20,
      'price': 799,
    },
    {
      'colour': 'Black',
      'size': 'L',
      'sku': 'SHIRT-BLK-L',
      'stock': 15,
      'price': 799,
    },
    {
      'colour': 'White',
      'size': 'M',
      'sku': 'SHIRT-WHT-M',
      'stock': 10,
      'price': 899,
    },
    {
      'colour': 'Blue',
      'size': 'XL',
      'sku': 'SHIRT-BLU-XL',
      'stock': 12,
      'price': 999,
    },
  ];
  bool showAll = false;

  @override
  void initState() {
    super.initState();
    fetchVariants();
  }

  Future<void> fetchVariants() async {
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

    setState(() {
      isLoadingVariants = true;
    });

    try {
      final requestBody = {
        'partner_id': partnerIdValue,
        'product_id': productIdValue,
      };

      debugPrint('VARIANTS LIST REQUEST: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/variants-list',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('VARIANTS LIST STATUS: ${response.statusCode}');
      debugPrint('VARIANTS LIST RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {

        final apiData = responseData['data'];

        final List<dynamic> variants =
            apiData['product_variants'] ?? [];

        final List<Map<String, dynamic>> fetchedVariants =
        variants.map<Map<String, dynamic>>((item) {
          return {
            'colour': item['colour']?.toString() ?? '',
            'size': item['size']?.toString() ?? '',
            'sku': item['sku']?.toString() ?? '',
            'stock': item['stock'] ?? 0,
          };
        }).toList();

        final List<String> fetchedColors = fetchedVariants
            .map((item) => item['colour'].toString())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList();

        final List<String> fetchedSizes = fetchedVariants
            .map((item) => item['size'].toString())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList();

        if (!mounted) return;

        setState(() {
          // API mein variants available hain update karo
          if (fetchedVariants.isNotEmpty) {
            productData = fetchedVariants;

            availableColors = fetchedColors;
            selectedColors = List<String>.from(fetchedColors);

            final List<String> apiSizes = List<String>.from(
              apiData['sizes'] ?? [],
            );

            if (apiSizes.isNotEmpty) {
              availableSizes = apiSizes;
            }
          } else {
            // API empty hai toh existing size aur colour options
            debugPrint('No saved variants found. Keeping existing table data.');
          }
        });
        debugPrint('FETCHED VARIANTS: $productData');
      } else {
        if (!mounted) return;

        showMessage(
          responseData['message']?.toString() ??
              'Unable to fetch product variants.',
        );
      }
    } catch (e) {
      debugPrint('VARIANTS LIST API ERROR: $e');

      if (mounted) {
        showMessage('Unable to fetch product variants.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingVariants = false;
        });
      }
    }
  }

  Future<void> saveVariants() async {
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

    if (productData.isEmpty) {
      showMessage('Please add product variants.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // Table data se unique colours aur sizes
      final List<String> colours =
      selectedVariant == 'Colour + Size'
          ? List<String>.from(selectedColors)
          : [];

      final List<String> sizes =
      List<String>.from(availableSizes);

      // Table data ko API format mein convert karna
      final List<Map<String, dynamic>> variants =
      productData.map((item) {
        final priceText = item['price']
            .toString()
            .replaceAll(RegExp(r'[^0-9.]'), '');

        return {
          'colour': item['colour'],
          'size': item['size'],
          'sku': item['sku'],
          'stock': int.tryParse(item['stock'].toString()) ?? 0,
          // 'price': num.tryParse(priceText) ?? 0,
        };
      }).toList();

      final requestBody = {
        'partner_id': partnerIdValue,
        'product_id': productIdValue,
        'variant_type': selectedVariant == 'Colour + Size'
            ? 'colour_size'
            : 'size_only',
        'colours': selectedVariant == 'Colour + Size'
            ? colours
            : [],
        'sizes': sizes,
        'product_variants': variants,
      };

      debugPrint('VARIANTS REQUEST: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/variants',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('VARIANTS STATUS: ${response.statusCode}');
      debugPrint('VARIANTS RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        debugPrint('VARIANTS SAVED SUCCESSFULLY');
        final apiData = responseData['data'];

        if (!mounted) return;

        setState(() {
          // API COLOURS
          availableColors = List<String>.from(
            apiData['colours'] ?? [],
          );

          selectedColors = List<String>.from(
            apiData['colours'] ?? [],
          );

          // API SIZES
          final List<String> apiSizes = List<String>.from(
            apiData['sizes'] ?? [],
          );

          if (apiSizes.isNotEmpty) {
            availableSizes = apiSizes;
          }

          // API PRODUCT VARIANTS
          productData = List<Map<String, dynamic>>.from(
            apiData['product_variants'] ?? [],
          );
        });

        if (!mounted) return;

        if (widget.onNext != null) {
          widget.onNext!();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewProductFiveScreen(
                productId: widget.productId,
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;

        showMessage(
          responseData['message']?.toString() ??
              'Product variants saving failed',
        );
      }
    } catch (e) {
      debugPrint('VARIANTS API ERROR: $e');

      if (mounted) {
        showMessage('Unable to save product variants.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Color getColorFromName(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'pink':
        return const Color(0xFFFF4CE7);
      case 'blue':
        return const Color(0xFF001497);
      case 'yellow':
        return const Color(0xFFEEFF00);
      case 'green':
        return const Color(0xFF0D7000);
      case 'orange':
        return const Color(0xFFFF5900);
      case 'red':
        return const Color(0xFFFF0000);
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      default:
        return Colors.grey;
    }
  }

// TOGGLE COLOR
  void toggleColor(String color) {
    setState(() {
      if (selectedColors.contains(color)) {
        selectedColors.remove(color);
      } else {
        selectedColors.add(color);
      }
    });
  }

// TOGGLE SIZE
  void toggleSize(String size) {
    setState(() {
      if (selectedSizes.contains(size)) {
        selectedSizes.remove(size);
      } else {
        selectedSizes.add(size);
      }
    });
  }

// ADD COLOR
  void addColor() {
    final remainingColors = availableColors
        .where((color) => !selectedColors.contains(color))
        .toList();

    if (remainingColors.isEmpty) return;

    setState(() {
      selectedColors.add(remainingColors.first);
    });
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
                    color: index < 4
                        ? primaryOrange
                        : Colors.white,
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
                      color: index < 4
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ),
                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: index < 3
                          ? primaryOrange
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

  // SECTION HEADING
  Widget buildSectionHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Variant & Size Charts",
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: v(5)),
        Text(
          "Add Colour, Size and SKU Details",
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
            color: const Color(0xFFF58220),
          ),
        ),
      ],
    );
  }

  // VARIANT BUTTON
  Widget buildVariantButton(String title) {
    bool isSelected = selectedVariant == title;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedVariant = title;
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
              fontSize: s(15),
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  // COLOR SECTION
  Widget buildColorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Colours",
              style: TextStyle(
                fontSize: s(16),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: s(5)),
            Text(
              '(${selectedColors.length}/6 Selected)',
              style: TextStyle(
                fontSize: s(14),
                fontWeight: FontWeight.w400,
                color: Colors.grey,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: addColor,
              child: Text(
                "+ Add Colour",
                style: TextStyle(
                  color: primaryOrange,
                  fontSize: s(15),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: v(10)),

        // AVAILABLE COLORS
        Wrap(
          spacing: s(10),
          runSpacing: v(10),
          children: availableColors.map((color) {
            final bool isSelected = selectedColors.contains(color);

            return GestureDetector(
              onTap: () => toggleColor(color),
              child: Container(
                width: s(25),
                height: v(25),
                decoration: BoxDecoration(
                  color: getColorFromName(color),
                  borderRadius: BorderRadius.circular(s(10)),
                  border: Border.all(
                    color: isSelected
                        ? primaryOrange
                        : Colors.transparent,
                    width: s(1),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // SIZE SECTION
  Widget buildSizeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Size",
              style: TextStyle(
                fontSize: s(16),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: s(5)),
            Text(
              '(${selectedSizes.length}/${availableSizes.length} Selected)',
              style: TextStyle(
                fontSize: s(14),
                fontWeight: FontWeight.w400,
                color: Colors.grey,
              ),
            ),
          ],
        ),

        SizedBox(height: v(10)),

        Row(
          children: List.generate(availableSizes.length, (index) {
            String size = availableSizes[index];
            bool isSelected = selectedSizes.contains(size);

            return Expanded(
              child: GestureDetector(
                onTap: () => toggleSize(size),
                child: Container(
                  height: v(31),
                  margin: EdgeInsets.only(right: s(10)),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.black
                        : const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                  child: Text(
                    size,
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // TABLE CELL
  Widget buildTableCell(String value) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: s(2),
        vertical: v(8),
      ),
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: s(12),
          color: Colors.black87,
        ),
      ),
    );
  }

  // PRODUCT TABLE
  Widget buildProductTable() {
    final List<Map<String, dynamic>> filteredData =
    selectedSizes.isEmpty
        ? productData
        : productData.where((item) {
      return selectedSizes.contains(
        item['size']?.toString() ?? '',
      );
    }).toList();

    // Show All / Show Less
    final List<Map<String, dynamic>> visibleData =
    showAll ? filteredData : filteredData.take(5).toList();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(s(10)),
            ),
            child: Table(
              border: TableBorder(
                verticalInside: BorderSide(
                  color: const Color(0xFFE6E0DA),
                  width: s(0.7),
                ),
                horizontalInside: BorderSide(
                  color: const Color(0xFFE6E0DA),
                  width: s(0.7),
                ),
              ),
              columnWidths: const {
                0: FlexColumnWidth(1.05),
                1: FlexColumnWidth(0.85),
                2: FlexColumnWidth(1.5),
                3: FlexColumnWidth(0.8),
              },
              children: [
                // HEADER
                TableRow(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0F0F0),
                  ),
                  children: [
                    'Colour',
                    'Size',
                    'SKU',
                    'Stock',
                  ].map((title) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: s(3),
                        vertical: v(9),
                      ),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: s(13),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // API LOADING
                if (isLoadingVariants)
                  TableRow(
                    children: List.generate(
                      4,
                          (index) => Padding(
                        padding: EdgeInsets.all(s(12)),
                        child: const Center(
                          child: SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )

                // EMPTY DATA
                else if (visibleData.isEmpty)
                  TableRow(
                    children: [
                      '—',
                      '—',
                      'No variants found',
                      '—',
                    ].map((value) {
                      return buildTableCell(value);
                    }).toList(),
                  )

                // FILTERED API DATA
                else
                  ...visibleData.map((item) {
                    final Color dotColor = getColorFromName(
                      item['colour']?.toString() ?? '',
                    );

                    return TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: borderColor.withOpacity(0.7),
                          ),
                        ),
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: s(4),
                            vertical: v(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: s(9),
                                height: v(9),
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: s(4)),
                              Flexible(
                                child: Text(
                                  item['colour']?.toString() ?? '',
                                  style: TextStyle(
                                    fontSize: s(11),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        buildTableCell(
                          item['size']?.toString() ?? '',
                        ),
                        buildTableCell(
                          item['sku']?.toString() ?? '',
                        ),
                        buildTableCell(
                          item['stock']?.toString() ?? '0',
                        ),
                      ],
                    );
                  }),
              ],
            ),
          ),

          // SHOW ALL / SHOW LESS
          if (filteredData.length > 5)
            GestureDetector(
              onTap: () {
                setState(() {
                  showAll = !showAll;
                });
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  vertical: v(7),
                ),
                alignment: Alignment.center,
                child: Text(
                  showAll ? 'Show Less' : 'Show All',
                  style: TextStyle(
                    color: primaryOrange,
                    fontSize: s(14),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // BOTTOM BUTTONS
  Widget buildBottomButtons() {
    return Container(
      color: backgroundColor,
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
                onPressed: isSaving ? null : saveVariants,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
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
                    color: Colors.white,
                    strokeWidth: s(2),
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

  // MAIN BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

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
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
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

                  // MAIN VARIANT CARD
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(s(10)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(10)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: s(9),
                          offset: Offset(0, v(4)),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Select variant type",
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(10)),

                        Row(
                          children: [
                            buildVariantButton("Colour + Size"),
                            SizedBox(width: s(5)),
                            buildVariantButton("Size Only"),
                          ],
                        ),

                        SizedBox(height: v(20)),

                        if (selectedVariant == 'Colour + Size') ...[
                          buildColorSection(),
                          SizedBox(height: v(20)),
                        ],

                        buildSizeSection(),

                        SizedBox(height: v(20)),

                        buildProductTable(),
                      ],
                    ),
                  ),

                  SizedBox(height: v(20)),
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
