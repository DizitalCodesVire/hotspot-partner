import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'newProduct5.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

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

  bool isSaving = false;
  bool isLoadingVariants = false;

// PROVIDER BASED VARIANT DATA
  List<String> get availableColors => context.watch<UserProvider>().availableProductColors;

  List<String> get selectedColors => context.watch<UserProvider>().selectedProductColors;

  List<String> get availableSizes => [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    '2XL',
    '3XL',
    '4XL',
    '5XL',
    '6XL',
    '7XL',
    '8XL',
    '9XL',
    'Free Size',
  ];

  List<String> get selectedSizes => context.watch<UserProvider>().selectedProductSizes;

  List<Map<String, dynamic>> get productData => context.watch<UserProvider>().productVariants;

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

        final Map<String, dynamic> apiData =
        Map<String, dynamic>.from(responseData['data'] ?? {});

        final List<dynamic> rawVariants =
        apiData['product_variants'] is List
            ? apiData['product_variants']
            : [];

        // API variants convert into Provider format
        final List<Map<String, dynamic>> fetchedVariants = rawVariants.map<Map<String, dynamic>>((item) {
          return {
            'colour': item['colour']?.toString() ?? '',
            'size': item['size']?.toString() ?? '',
            'sku': item['sku']?.toString() ?? '',
            'stock': item['stock'] ?? 0,
            'price': item['price'] ?? 0,
          };
        }).toList();

        // Colours API field
        List<String> fetchedColors = apiData['colours'] is List
            ? List<String>.from(
          apiData['colours'].map((e) => e.toString()),
        )
            : [];

        // Agar colours field empty ho toh variants se derive karo
        if (fetchedColors.isEmpty) {
          fetchedColors = fetchedVariants
              .map((item) => item['colour'].toString())
              .where((value) => value.isNotEmpty)
              .toSet()
              .toList();
        }

        // Sizes API ke sizes field
        List<String> fetchedSizes = apiData['sizes'] is List
            ? List<String>.from(
          apiData['sizes'].map((e) => e.toString()),
        )
            : [];

        // Agar sizes field empty ho toh variants se derive karo
        if (fetchedSizes.isEmpty) {
          fetchedSizes = fetchedVariants
              .map((item) => item['size'].toString())
              .where((value) => value.isNotEmpty)
              .toSet()
              .toList();
        }

        if (!mounted) return;

        // Complete data Provider mein save
        userProvider.updateSelectedVariants(
          colors: fetchedColors,
          sizes: userProvider.selectedProductSizes
              .where((size) => availableSizes.contains(size))
              .toList(),
        );

        userProvider.setSelectedVariantType('colour_size');

        setState(() {
          showAll = false;
        });

        debugPrint(
          'PROVIDER COLOURS: ${userProvider.availableProductColors}',
        );
        debugPrint(
          'PROVIDER SIZES: ${userProvider.availableProductSizes}',
        );
        debugPrint(
          'PROVIDER PRODUCT VARIANTS: ${userProvider.productVariants}',
        );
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

    // Only selected colours
    final List<String> colours = List<String>.from(userProvider.selectedProductColors);

    // Only selected sizes
    final List<String> sizes = List<String>.from(userProvider.selectedProductSizes);

    if (colours.isEmpty) {
      showMessage('Please select at least one colour.');
      return;
    }

    if (sizes.isEmpty) {
      showMessage('Please select at least one size.');
      return;
    }

    // All variants from Provider
    final List<Map<String, dynamic>> allVariants = userProvider.productVariants;

    // Filter by selected colours AND selected sizes
    final List<Map<String, dynamic>> variants = allVariants.where((item) {
      final colour = item['colour']?.toString() ?? '';
      final size = item['size']?.toString() ?? '';

      return colours.contains(colour) &&
          sizes.contains(size);
    })
        .map((item) {
      return {
        'colour': item['colour'],
        'size': item['size'],
        'sku': item['sku'],
        'stock': int.tryParse(item['stock'].toString()) ?? 0,
        'price': num.tryParse(item['price'].toString()) ?? 0,
      };
    })
        .toList();

    setState(() {
      isSaving = true;
    });

    try {
      final requestBody = {
        'partner_id': partnerIdValue,
        'product_id': productIdValue,
        'variant_type': 'colour_size',
        'colours': colours,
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

        final Map<String, dynamic> apiData =
        Map<String, dynamic>.from(responseData['data'] ?? {});

        final List<String> savedColors =
        apiData['colours'] is List
            ? List<String>.from(
          apiData['colours'].map((e) => e.toString()),
        )
            : colours;

        final List<String> savedSizes =
        apiData['sizes'] is List
            ? List<String>.from(
          apiData['sizes'].map((e) => e.toString()),
        )
            : sizes;

        final List<Map<String, dynamic>> savedVariants =
        (apiData['product_variants'] is List
            ? apiData['product_variants']
            : variants)
            .map<Map<String, dynamic>>((item) {
          return Map<String, dynamic>.from(item);
        }).toList();

        if (!mounted) return;

        // Save API response in Provider
        userProvider.setProductVariantData(
          colors: savedColors,
          sizes: savedSizes,
          variants: savedVariants,
          variantType: 'colour_size',
        );

        userProvider.updateSelectedVariants(
          colors: savedColors,
          sizes: savedSizes,
        );

        userProvider.setSelectedVariantType('colour_size');

        debugPrint('VARIANTS SAVED SUCCESSFULLY');
        debugPrint('SAVED COLOURS: $savedColors');
        debugPrint('SAVED SIZES: $savedSizes');
        debugPrint('SAVED VARIANTS: ${userProvider.productVariants}');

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
              'Product variants saving failed.',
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
    // First check custom HEX colour from Provider
    final hex = context
        .read<UserProvider>()
        .productColorHexMap[colorName];

    if (hex != null) {
      return Color(
        int.parse(hex.replaceAll('#', ''), radix: 16) |
        0xFF000000,
      );
    }

    // Existing default colours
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
    final userProvider = context.read<UserProvider>();

    final List<String> updatedColors =
    List<String>.from(userProvider.selectedProductColors);

    if (updatedColors.contains(color)) {
      updatedColors.remove(color);
    } else {
      updatedColors.add(color);
    }

    userProvider.updateSelectedVariants(
      colors: updatedColors,
      sizes: userProvider.selectedProductSizes,
    );

    setState(() {});
  }

// TOGGLE SIZE
  void toggleSize(String size) {
    final userProvider = context.read<UserProvider>();

    final List<String> updatedSizes =
    List<String>.from(userProvider.selectedProductSizes);

    if (updatedSizes.contains(size)) {
      updatedSizes.remove(size);
    } else {
      updatedSizes.add(size);
    }

    userProvider.updateSelectedVariants(
      colors: userProvider.selectedProductColors,
      sizes: updatedSizes,
    );

    setState(() {});
  }

  String getColorName(Color color) {
    final hsl = HSLColor.fromColor(color);
    final hue = hsl.hue;
    final saturation = hsl.saturation;
    final lightness = hsl.lightness;

    if (lightness < 0.12) return 'Black';
    if (lightness > 0.92 && saturation < 0.15) return 'White';
    if (saturation < 0.12) return 'Grey';

    if (hue < 15 || hue >= 345) return 'Red';
    if (hue < 45) return 'Orange';
    if (hue < 70) return 'Yellow';
    if (hue < 165) return 'Green';
    if (hue < 195) return 'Cyan';
    if (hue < 255) return 'Blue';
    if (hue < 290) return 'Purple';
    if (hue < 345) return 'Pink';

    return 'Custom Colour';
  }

// ADD COLOR
  Future<void> addColor() async {
    final userProvider = context.read<UserProvider>();

    Color selectedColor = const Color(0xFF2878D0);
    final nameController = TextEditingController();
    final hexController = TextEditingController(text: '#2878D0');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(s(25)),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            void updateFromHex(String value) {
              String hex = value.trim().replaceAll('#', '');

              if (hex.length == 6 &&
                  RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(hex)) {
                setSheetState(() {
                  selectedColor = Color(
                    int.parse(hex, radix: 16) | 0xFF000000,
                  );
                });
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: s(20),
                right: s(20),
                top: v(22),
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + v(20),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Add Colour',
                          style: TextStyle(
                            fontSize: s(20),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: Icon(Icons.close, size: s(24)),
                        ),
                      ],
                    ),

                    SizedBox(height: v(10)),

                    Text(
                      'Pick a Colour',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: v(10)),

                    Center(
                      child: ColorPicker(
                        pickerColor: selectedColor,
                        onColorChanged: (color) {
                          setSheetState(() {
                            selectedColor = color;
                            hexController.text =
                            '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
                            nameController.text = getColorName(color);
                          });
                        },
                        pickerAreaHeightPercent: 0.8,
                        enableAlpha: false,
                        displayThumbColor: true,
                        showLabel: false,
                        paletteType: PaletteType.hsvWithHue,
                      ),
                    ),

                    SizedBox(height: v(10)),

                    Text(
                      'Colour Name',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: v(10)),

                    TextField(
                      controller: nameController,
                      style: TextStyle(fontSize: s(14)),
                      decoration: InputDecoration(
                        hintText: 'e.g. Royal Blue',
                        hintStyle: TextStyle(fontSize: s(14)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: BorderSide(
                            color: Colors.grey,
                            width: s(1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: BorderSide(
                            color: primaryOrange,
                            width: s(1.5),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: v(15)),

                    Text(
                      'HEX Colour Value',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: v(10)),

                    TextField(
                      controller: hexController,
                      onChanged: updateFromHex,
                      style: TextStyle(fontSize: s(14)),
                      decoration: InputDecoration(
                        hintText: '#2878D0',
                        hintStyle: TextStyle(fontSize: s(14)),
                        prefixIcon: Icon(Icons.tag, size: s(20)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: BorderSide(
                            color: Colors.grey,
                            width: s(1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                          borderSide: BorderSide(
                            color: primaryOrange,
                            width: s(1.5),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: v(15)),

                    Row(
                      children: [
                        Container(
                          height: v(34),
                          width: s(34),
                          decoration: BoxDecoration(
                            color: selectedColor,
                            borderRadius: BorderRadius.circular(s(10)),
                            border: Border.all(
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
                        SizedBox(width: s(10)),
                        Text(
                          'Colour Preview',
                          style: TextStyle(
                            fontSize: s(14),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: v(20)),

                    SizedBox(
                      width: double.infinity,
                      height: v(45),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(s(10)),
                          ),
                        ),
                        onPressed: () {
                          final hex = hexController.text
                              .trim()
                              .replaceAll('#', '')
                              .toUpperCase();

                          if (!RegExp(r'^[0-9A-F]{6}$').hasMatch(hex)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a valid HEX value.'),
                              ),
                            );
                            return;
                          }

                          final name = nameController.text.trim().isEmpty
                              ? '#$hex'
                              : nameController.text.trim();

                          final duplicate = userProvider
                              .productColorHexMap.values
                              .any(
                                (value) => value.toUpperCase() == '#$hex',
                          );

                          if (duplicate) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('This colour is already added.'),
                              ),
                            );
                            return;
                          }

                          userProvider.addCustomProductColor(
                            name: name,
                            hex: '#$hex',
                          );

                          Navigator.pop(sheetContext);
                        },
                        child: Text(
                          'ADD COLOUR',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: s(15),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: v(40)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    hexController.dispose();

    if (mounted) {
      setState(() {});
    }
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
                color: Colors.grey,
              ),
            ),
          ],
        ),

        SizedBox(height: v(12)),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: availableSizes.map((size) {
              final bool isSelected = selectedSizes.contains(size);
              return Padding(
                padding: EdgeInsets.only(right: s(8)),
                child: GestureDetector(
                  onTap: () => toggleSize(size),
                  child: Container(
                    height: v(36),
                    padding: EdgeInsets.symmetric(
                      horizontal: s(13),
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.black
                          : const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(s(9)),
                      border: Border.all(
                        color: isSelected
                            ? Colors.black
                            : borderColor,
                      ),
                    ),
                    child: Text(
                      size,
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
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
    productData.where((item) {
      final colour = item['colour']?.toString() ?? '';
      final size = item['size']?.toString() ?? '';

      return selectedColors.contains(colour) &&
          selectedSizes.contains(size);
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
                        child: Center(
                          child: SizedBox(
                            height: s(18),
                            width: s(18),
                            child: CircularProgressIndicator(
                              strokeWidth: s(2),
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
          onPressed: widget.onBack ?? () => Navigator.pop(context),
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
                        // COLOUR SECTION
                        buildColorSection(),

                        SizedBox(height: v(22)),

                        // SIZE SECTION
                        buildSizeSection(),

                        SizedBox(height: v(20)),

                        // PRODUCT VARIANT TABLE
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
