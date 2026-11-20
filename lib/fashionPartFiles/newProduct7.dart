import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'newProduct8.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

class NewProductSevenScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String productId;

  const NewProductSevenScreen({
    super.key,
    required this.productId,
    this.onBack,
    this.onNext,
  });

  @override
  State<NewProductSevenScreen> createState() => _NewProductSevenScreenState();
}

class _StockVariant {
  final String colourName;
  final Color colour;
  final String size;
  final int stock;

  const _StockVariant({
    required this.colourName,
    required this.colour,
    required this.size,
    required this.stock,
  });
}

// ---------------- ADD STOCK DIALOG ----------------
class _AddStockDialog extends StatefulWidget {
  final Color orange;
  final Color borderColor;

  const _AddStockDialog({
    required this.orange,
    required this.borderColor,
  });

  @override
  State<_AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends State<_AddStockDialog> {
  final TextEditingController colourCtrl = TextEditingController();
  final TextEditingController sizeCtrl = TextEditingController();
  final TextEditingController stockCtrl = TextEditingController();

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  @override
  void dispose() {
    colourCtrl.dispose();
    sizeCtrl.dispose();
    stockCtrl.dispose();
    super.dispose();
  }

  InputDecoration decoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: s(14),
        color: Colors.grey,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(
        horizontal: s(12),
        vertical: v(10),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s(10)),
        borderSide: BorderSide(color: widget.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s(10)),
        borderSide: BorderSide(color: widget.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s(10)),
        borderSide: BorderSide(color: widget.orange),
      ),
      floatingLabelStyle: TextStyle(
        color: Colors.black,
        fontSize: s(14),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s(10)),
      ),
      title: Text(
        'Add Stock',
        style: TextStyle(
          fontSize: s(16),
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: v(45),
            child: TextField(
              controller: colourCtrl,
              cursorColor: widget.orange,
              style: TextStyle(fontSize: s(14)),
              decoration: decoration(
                label: 'Colour',
                hint: 'Enter Colour...',
              ),
            ),
          ),
          SizedBox(height: v(15)),
          SizedBox(
            height: v(45),
            child: TextField(
              controller: sizeCtrl,
              cursorColor: widget.orange,
              style: TextStyle(fontSize: s(14)),
              decoration: decoration(
                label: 'Size',
                hint: 'Enter Size...',
              ),
            ),
          ),
          SizedBox(height: v(15)),
          SizedBox(
            height: v(45),
            child: TextField(
              controller: stockCtrl,
              cursorColor: widget.orange,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: TextStyle(fontSize: s(14)),
              decoration: decoration(
                label: 'Stock',
                hint: 'Enter Qty...',
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'CANCEL',
            style: TextStyle(
              color: Colors.grey,
              fontSize: s(14),
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            if (colourCtrl.text.trim().isEmpty ||
                sizeCtrl.text.trim().isEmpty ||
                stockCtrl.text.trim().isEmpty) {
              return;
            }

            Navigator.pop(
              context,
              _StockVariant(
                colourName: colourCtrl.text.trim(),
                colour: widget.orange,
                size: sizeCtrl.text.trim(),
                stock: int.parse(stockCtrl.text.trim()),
              ),
            );
          },
          child: Text(
            'ADD',
            style: TextStyle(
              color: widget.orange,
              fontSize: s(14),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------- MAIN SCREEN ----------------
class _NewProductSevenScreenState extends State<NewProductSevenScreen> {

  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F2);
  final Color borderColor = const Color(0xFFE6E0DA);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  final TextEditingController operatingStockController = TextEditingController();
  final TextEditingController lowStockController = TextEditingController();

  final List<String> warehouses = [
    'Main Warehouse',
    'City Store',
    'Secondary Warehouse',
  ];

  String? selectedWarehouse;
  bool trackInventory = true;
  bool isSavingInventory = false;

  List<_StockVariant> variants = [];

  bool isLoadingVariants = false;
  String? variantsError;

  // ---------- FETCH VARIANTS API ----------
  @override
  void initState() {
    super.initState();
    fetchVariants();
  }


  Future<void> fetchVariants() async {
    if (!mounted) return;

    setState(() {
      isLoadingVariants = true;
      variantsError = null;
    });

    try {
      final userProvider = context.read<UserProvider>();

      final String? partnerId =
      userProvider.profileId?.toString();
      final String? token = userProvider.bearerToken;

      if (partnerId == null ||
          partnerId.isEmpty ||
          token == null ||
          token.isEmpty) {
        throw Exception('Partner ID or Token not found');
      }

      final int? parsedPartnerId = int.tryParse(partnerId);
      final int? parsedProductId = int.tryParse(widget.productId);

      if (parsedPartnerId == null || parsedProductId == null) {
        throw Exception('Invalid Partner ID or Product ID');
      }

      final url = Uri.parse(
        'https://dizitalcodes.com/api/v1/fashion/get-inventory-stock',
      );

      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'partner_id': parsedPartnerId,
          'product_id': parsedProductId,
        }),
      );

      debugPrint('GET INVENTORY REQUEST: ${jsonEncode({
        'partner_id': parsedPartnerId,
        'product_id': parsedProductId,
      })}');

      debugPrint('GET INVENTORY STATUS: ${response.statusCode}');
      debugPrint('GET INVENTORY RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {

        final data = responseData['data'];

        // API product_variants ko JSON String mein bhejti hai.
        final dynamic rawVariants = data['product_variants'];

        List<dynamic> fetchedVariants = [];

        if (rawVariants is String && rawVariants.isNotEmpty) {
          fetchedVariants = jsonDecode(rawVariants);
        } else if (rawVariants is List) {
          fetchedVariants = rawVariants;
        }

        final List<_StockVariant> loadedVariants =
        fetchedVariants.map((item) {
          final String colourName =
              item['colour']?.toString() ?? '';

          return _StockVariant(
            colourName: colourName,
            colour: getVariantColour(colourName),
            size: item['size']?.toString() ?? '',
            stock: int.tryParse(
              item['stock']?.toString() ?? '0',
            ) ??
                0,
          );
        }).toList();

        if (!mounted) return;

        setState(() {
          variants = loadedVariants;
          isLoadingVariants = false;
        });

        debugPrint('FETCHED INVENTORY VARIANTS: ${variants.length}');
      } else {
        throw Exception(
          responseData['message']?.toString() ??
              'Unable to fetch inventory stock',
        );
      }
    } catch (e) {
      debugPrint('GET INVENTORY ERROR: $e');

      if (!mounted) return;

      setState(() {
        isLoadingVariants = false;
        variantsError = e.toString();
      });
    }
  }

  Future<void> saveInventoryAndContinue() async {
    if (isSavingInventory) return;

    final userProvider = context.read<UserProvider>();

    final String? token = userProvider.bearerToken;
    final int? partnerId =
    int.tryParse(userProvider.profileId?.toString() ?? '');
    final int? productId = int.tryParse(widget.productId);

    final int? openStock =
    int.tryParse(operatingStockController.text.trim());
    final int? lowStock =
    int.tryParse(lowStockController.text.trim());

    if (partnerId == null || productId == null || token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User details not found. Please login again.')),
      );
      return;
    }

    if (openStock == null || lowStock == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid stock details')),
      );
      return;
    }

    if (selectedWarehouse == null || selectedWarehouse!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Warehouse / Store')),
      );
      return;
    }

    final List<Map<String, dynamic>> productVariants =
    trackInventory
        ? variants.map((variant) {
      return {
        'colour': variant.colourName,
        'size': variant.size,
        'stock': variant.stock,
      };
    }).toList()
        : [];

    setState(() {
      isSavingInventory = true;
    });

    try {
      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/product-inventory-stock',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'partner_id': partnerId,
          'product_id': productId,
          'open_stock': openStock,
          'low_stock_alert': lowStock,
          'warehouse_store': selectedWarehouse,
          'track_inventory': trackInventory,
          'product_variants': productVariants,
        }),
      );

      final responseData = jsonDecode(response.body);

      debugPrint('INVENTORY STATUS: ${response.statusCode}');
      debugPrint('INVENTORY RESPONSE: ${response.body}');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['message'] ??
                  'Inventory saved successfully',
            ),
          ),
        );

        if (widget.onNext != null) {
          widget.onNext!();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewProductEightScreen(
                productId: widget.productId,
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              responseData['message'] ?? 'Inventory save failed',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('INVENTORY API ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSavingInventory = false;
        });
      }
    }
  }

  // ---------- COLOUR MAPPING ----------
  Color getVariantColour(String colourName) {
    switch (colourName.toLowerCase()) {
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.grey.shade300;
      case 'blue':
        return Colors.blue;
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'pink':
        return Colors.pink;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      default:
        return orange;
    }
  }

  @override
  void dispose() {
    operatingStockController.dispose();
    lowStockController.dispose();
    super.dispose();
  }

  // ---------- ADD STOCK DIALOG ----------
  Future<void> addStock() async {
    if (!mounted) return;

    final result = await showDialog<_StockVariant>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _AddStockDialog(
          orange: orange,
          borderColor: borderColor,
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      variants.add(result);
    });
  }

  // ---------- SECTION HEADING ----------
  Widget buildSectionHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Inventory & Stock",
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: v(5)),
        Text(
          "Manage your stock and warehouse",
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

  // ---------- STEP INDICATOR ----------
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
                    color: index < 7 ? orange : Colors.white,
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
                      color: index < 7
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ),
                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: index < 6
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

  // ---------- COMMON LABEL ----------
  Widget buildLabel(String text, {bool required = false}) {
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

  InputDecoration buildDecoration({
    required String label,
    required String hint,
    bool required = false,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      label: buildLabel(label, required: required),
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

  // --------- QTY FIELD ----------
  Widget buildQtyField({
    required String label,
    required TextEditingController controller,
  }) {
    return SizedBox(
      height: v(45),
      child: TextField(
        controller: controller,
        cursorColor: orange,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        style: TextStyle(
          fontSize: s(14),
          color: Colors.black,
        ),
        decoration: buildDecoration(
          label: label,
          hint: 'Enter Qty...',
        ),
      ),
    );
  }

  // ---------- WAREHOUSE DROPDOWN ----------
  Widget buildWarehouseDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedWarehouse,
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
        'Select',
        style: TextStyle(
          fontSize: s(14),
          color: Colors.grey,
        ),
      ),
      decoration: buildDecoration(
        label: 'Warehouse / Store',
        hint: '',
      ),
      items: warehouses.map((value) {
        return DropdownMenuItem(
          value: value,
          child: Text(
            value,
            style: TextStyle(fontSize: s(14)),
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedWarehouse = value;
        });
      },
    );
  }

  // ---------- STOCK TABLE ----------
  Widget buildTableHeader() {
    final style = TextStyle(
      fontSize: s(12),
      fontWeight: FontWeight.w600,
      color: Colors.black,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: s(10),
        vertical: v(10),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(s(10)),
          topRight: Radius.circular(s(10)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text('Colour', style: style),
          ),
          Expanded(
            flex: 3,
            child: Text('Size', style: style),
          ),
          Expanded(
            flex: 2,
            child: Text('Stock', style: style),
          ),
        ],
      ),
    );
  }

  Widget buildVariantRow(_StockVariant variant) {
    final style = TextStyle(
      fontSize: s(12),
      fontWeight: FontWeight.w500,
      color: Colors.black,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: s(10),
        vertical: v(9),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: s(8),
                  height: s(8),
                  decoration: BoxDecoration(
                    color: variant.colour,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: s(8)),
                Flexible(
                  child: Text(
                    variant.colourName,
                    style: style,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(variant.size, style: style),
          ),
          Expanded(
            flex: 2,
            child: Text('${variant.stock}', style: style),
          ),
        ],
      ),
    );
  }

  Widget buildStockTable() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(color: borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(s(10)),
        child: Column(
          children: [
            buildTableHeader(),
            ...variants.map(buildVariantRow),
            InkWell(
              onTap: addStock,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: v(10)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: borderColor),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+ Add Stock',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: orange,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- TRACK INVENTORY ----------
  Widget buildTrackInventory() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Track Inventory",
          style: TextStyle(
            fontSize: s(15),
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        Transform.scale(
          scale: 0.75,
          child: Switch(
            value: trackInventory,
            onChanged: (value) {
              setState(() {
                trackInventory = value;
              });
            },
            thumbColor: WidgetStateProperty.resolveWith((states) {
              return states.contains(WidgetState.selected)
                  ? orange
                  : Colors.grey.shade400;
            }),
            trackColor: WidgetStateProperty.all(Colors.white),
            trackOutlineColor:
            WidgetStateProperty.resolveWith((states) {
              return states.contains(WidgetState.selected)
                  ? orange
                  : Colors.grey.shade400;
            }),
            materialTapTargetSize:
            MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    );
  }

  // ---------- WHITE CARD ----------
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

  // ---------- BOTTOM BUTTONS ----------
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
                onPressed:
                widget.onBack ?? () => Navigator.pop(context),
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
                onPressed: isSavingInventory
                    ? null
                    : saveInventoryAndContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),
                child: Text(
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

  // ---------- MAIN BUILD ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        toolbarHeight: v(56),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        leading: IconButton(
          onPressed:
          widget.onBack ?? () => Navigator.pop(context),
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
                  buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Stock Details",
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: v(15)),
                        Row(
                          children: [
                            Expanded(
                              child: buildQtyField(
                                label: "Operating Stock",
                                controller:
                                operatingStockController,
                              ),
                            ),
                            SizedBox(width: s(10)),
                            Expanded(
                              child: buildQtyField(
                                label: "Low Stock Alert",
                                controller: lowStockController,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: v(20)),
                        buildWarehouseDropdown(),
                        SizedBox(height: v(20)),

                        // Track Inventory
                        buildTrackInventory(),
                        SizedBox(height: v(5)),

                        // Stock table only when Track Inventory is ON
                        if (trackInventory) ...[
                          SizedBox(height: v(15)),
                          Text(
                            "Stock per variant",
                            style: TextStyle(
                              fontSize: s(16),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: v(10)),

                          if (isLoadingVariants)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (variantsError != null)
                            Column(
                              children: [
                                Text(
                                  variantsError!,
                                  style: const TextStyle(
                                    color: Colors.red,
                                  ),
                                ),
                                TextButton(
                                  onPressed: fetchVariants,
                                  child: Text(
                                    'Retry',
                                    style: TextStyle(color: orange),
                                  ),
                                ),
                              ],
                            )
                          else
                            buildStockTable(),
                        ],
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
