
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BulkActionPage extends StatefulWidget {
  final List<Map<String, dynamic>> products;
  final Map<String, dynamic>? initialSelectedProduct;

  const BulkActionPage({
    super.key,
    this.products = const [],
    this.initialSelectedProduct,
  });

  @override
  State<BulkActionPage> createState() => _BulkActionPageState();
}

class _BulkActionPageState extends State<BulkActionPage> {

  final Color orange = const Color(0xFFED8023);
  final Color green = const Color(0xFF087A25);
  final Color background = const Color(0xFFF4F4F7);
  final Color darkText = const Color(0xFF1B1B1F);
  final Color greyText = const Color(0xFF858585);

  // RESPONSIVE MEDIA QUERY
  double s(double value) {
    final width = MediaQuery.of(context).size.width;
    return value * (width / 411).clamp(0.85, 1.25);
  }

  double v(double value) {
    final height = MediaQuery.of(context).size.height;
    return value * (height / 890).clamp(0.80, 1.20);
  }

  late List<Map<String, dynamic>> products;
  final Set<String> selectedProducts = {};
  String selectedAction = 'Update Stock';

  List<BoxShadow> get raisedShadow {
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.12),
        blurRadius: s(10),
        spreadRadius: s(1),
        offset: Offset(0, v(4)),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();

    products = widget.products.isNotEmpty
        ? widget.products.map((e) {
      final product = Map<String, dynamic>.from(e);
      product['name'] = 'Stylish Women Dress';
      product['stock'] = 120;
      return product;
    }).toList()
        : List.generate(7, (index) {
      return {
        'name': 'Stylish Women Dress',
        'sku': 'FS00${4 + index}',
        'stock': 120,
        'image': 'assets/images/mi (1).png',
      };
    });

    if (widget.initialSelectedProduct != null) {
      selectedProducts.add(
        widget.initialSelectedProduct!['sku'].toString(),
      );
    } else {
      selectedProducts.addAll(
        products.map((e) => e['sku'].toString()),
      );
    }
  }

  // FUNCTIONS

  bool get allSelected =>
      products.isNotEmpty &&
          selectedProducts.length == products.length;

  // Select All / Deselect All
  void toggleAll(bool? value) {
    setState(() {
      if (value == true) {
        selectedProducts.addAll(
          products.map((e) => e['sku'].toString()),
        );
      } else {
        selectedProducts.clear();
      }
    });
  }

  void toggleProduct(String sku) {
    setState(() {
      if (selectedProducts.contains(sku)) {
        selectedProducts.remove(sku);
      } else {
        selectedProducts.add(sku);
      }
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void applyAction() {
    if (selectedProducts.isEmpty) {
      showMessage('Please select a product');
      return;
    }

    if (selectedAction == 'Update Stock') {
      showUpdateStockDialog();
    } else if (selectedAction == 'Mark Out of Stock') {
      setState(() {
        for (var product in products) {
          if (selectedProducts.contains(product['sku'].toString())) {
            product['stock'] = 0;
          }
        }
      });

      showMessage('Selected products marked Out of Stock');
    } else {
      setState(() {
        products.removeWhere(
              (product) =>
              selectedProducts.contains(product['sku'].toString()),
        );

        selectedProducts.clear();
      });

      showMessage('Selected products deleted');
    }
  }

  // UPDATE STOCK DIALOG
  void showUpdateStockDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        final dialogWidth = MediaQuery.of(dialogContext).size.width;

        return AlertDialog(
          title: Text(
            'Update Stock',
            style: TextStyle(fontSize: s(18)),
          ),
          content: SizedBox(
            width: dialogWidth * 0.75,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter stock quantity',
                border: const OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: s(12),
                  vertical: v(12),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(fontSize: s(14)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final quantity = int.tryParse(controller.text);

                if (quantity == null || quantity < 0) return;

                setState(() {
                  for (var product in products) {
                    if (selectedProducts.contains(
                      product['sku'].toString(),
                    )) {
                      product['stock'] = quantity;
                    }
                  }
                });

                Navigator.pop(dialogContext);
                showMessage('Stock updated successfully');
              },
              child: Text(
                'Update',
                style: TextStyle(fontSize: s(14)),
              ),
            ),
          ],
        );
      },
    ).then((_) => controller.dispose());
  }

  // MAIN PAGE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.25),
        titleSpacing: 0,
        centerTitle: false,

        bottom: PreferredSize(
          preferredSize: Size.fromHeight(v(1)),
          child: Container(
            height: v(1),
            color: const Color(0xFFE0E0E6),
          ),
        ),

        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),

        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back,
            color: darkText,
            size: s(25),
          ),
        ),

        title: Text(
          'Bulk Actions',
          style: TextStyle(
            color: darkText,
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // BODY
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          s(15),
          v(15),
          s(15),
          v(20),
        ),
        child: Column(
          children: [
            buildBanner(),

            SizedBox(height: v(15)),

            buildSelectProductsCard(),
          ],
        ),
      ),

      // BOTTOM PANEL
      bottomNavigationBar: buildBottomPanel(),
    );
  }

  // ORANGE BANNER
  Widget buildBanner() {
    return Container(
      height: v(86),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(10)),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFED8023),
            Color(0xFFFFB15E),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: orange.withOpacity(0.4),
            blurRadius: s(12),
            offset: Offset(0, v(5)),
          ),
        ],
      ),

      child: Row(
        children: [
          SizedBox(width: s(14)),

          Container(
            width: s(30),
            height: v(30),
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              color: orange,
              size: s(20),
            ),
          ),

          SizedBox(width: s(10)),

          // TEXT
          Expanded(
            child: Text(
              'Select multiple products\nand perform bulk action',
              style: TextStyle(
                color: Colors.white,
                fontSize: s(14),
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),

          // SHOPPING BAG IMAGE
          Transform.translate(
            offset: Offset(0, v(8)),
            child: Padding(
              padding: EdgeInsets.only(right: s(1)),
              child: Image.asset(
                'assets/images/shopbag.png',
                width: s(90),
                height: v(90),
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.shopping_bag,
                    size: s(65),
                    color: Colors.deepOrange,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SELECT PRODUCTS CARD
  Widget buildSelectProductsCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(15)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: raisedShadow,
      ),

      child: Column(
        children: [
          // SELECT PRODUCTS AND SELECT ALL
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Products',
                    style: TextStyle(
                      fontSize: s(16),
                      fontWeight: FontWeight.w700,
                      color: darkText,
                    ),
                  ),

                  SizedBox(height: v(4)),

                  Container(
                    height: v(2.5),
                    width: s(51),
                    color: orange,
                  ),
                ],
              ),

              const Spacer(),

              GestureDetector(
                onTap: () => toggleAll(!allSelected),
                child: Text(
                  allSelected ? 'Deselect All' : 'Select All',
                  style: TextStyle(
                    fontSize: s(14),
                    color: orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: v(15)),

          // PRODUCT ROWS
          ...products.map(
                (product) => buildProductRow(product),
          ),
        ],
      ),
    );
  }

  // PRODUCT ROW
  Widget buildProductRow(Map<String, dynamic> product) {
    final String sku = product['sku'].toString();

    final bool isSelected = selectedProducts.contains(sku);

    return GestureDetector(
      onTap: () => toggleProduct(sku),

      child: Container(
        margin: EdgeInsets.only(bottom: v(12)),
        padding: EdgeInsets.all(s(8)),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          border: Border.all(
            color: const Color(0xFFEFEFF3),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: s(8),
              offset: Offset(0, v(3)),
            ),
          ],
        ),

        child: Row(
          children: [
            // GREEN CHECKBOX
            SizedBox(
              width: s(24),
              height: v(24),

              child: Checkbox(
                value: isSelected,
                onChanged: (_) => toggleProduct(sku),
                activeColor: green,
                checkColor: Colors.white,
                materialTapTargetSize:
                MaterialTapTargetSize.shrinkWrap,
                side: BorderSide(
                  color: green,
                  width: s(1.5),
                ),
              ),
            ),

            SizedBox(width: s(10)),

            // PRODUCT IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(s(8)),

              child: Image.asset(
                product['image'] ?? 'assets/images/mi (1).png',
                width: s(50),
                height: v(50),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,

                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: s(50),
                    height: v(50),
                    color: const Color(0xFFEDEDF1),

                    child: Icon(
                      Icons.image_outlined,
                      color: Colors.grey,
                      size: s(22),
                    ),
                  );
                },
              ),
            ),

            SizedBox(width: s(10)),

            // PRODUCT NAME AND SKU
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      color: darkText,
                      fontSize: s(12),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: v(10)),

                  Text(
                    'SKU: ${product['sku']}',
                    style: TextStyle(
                      color: greyText,
                      fontSize: s(12),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // GREY STOCK CHIP
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: s(8),
                vertical: v(4),
              ),

              decoration: BoxDecoration(
                color: const Color(0xFFECECEC),
                borderRadius: BorderRadius.circular(s(5)),
              ),

              child: Text(
                '${product['stock'] ?? 0} unit',
                style: TextStyle(
                  fontSize: s(10),
                  color: darkText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BOTTOM PANEL
  Widget buildBottomPanel() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        s(15),
        v(12),
        s(15),
        v(12),
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(s(16)),
          topRight: Radius.circular(s(16)),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: s(14),
            offset: Offset(0, -v(4)),
          ),
        ],
      ),

      child: SafeArea(
        top: false,

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            // THREE ACTION BUTTONS
            Row(
              children: [
                buildActionButton(
                  title: 'Update\nStock',
                  icon: Icons.inventory_2_outlined,
                  color: green,
                  action: 'Update Stock',
                ),

                SizedBox(width: s(10)),

                buildActionButton(
                  title: 'Mark\nOut of Stock',
                  icon: Icons.remove_circle_outline,
                  color: const Color(0xFFFFB52E),
                  action: 'Mark Out of Stock',
                ),

                SizedBox(width: s(10)),

                buildActionButton(
                  title: 'Delete\nProducts',
                  icon: Icons.delete_outline,
                  color: Colors.red,
                  action: 'Delete Products',
                ),
              ],
            ),

            SizedBox(height: v(10)),

            // APPLY ACTIONS BUTTON
            SizedBox(
              width: double.infinity,
              height: v(50),

              child: ElevatedButton(
                onPressed: applyAction,

                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: orange.withOpacity(0.5),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),

                child: Text(
                  'APPLY ACTIONS',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w700,
                    letterSpacing: s(0.4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ACTION BUTTON
  Widget buildActionButton({
    required String title,
    required IconData icon,
    required Color color,
    required String action,
  }) {
    final bool selected = selectedAction == action;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedAction = action;
          });
        },

        child: Container(
          height: v(72),

          decoration: BoxDecoration(
            color: const Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(s(10)),

            border: Border.all(
              color: selected
                  ? orange
                  : const Color(0xFFEAEAEA),
              width: selected ? s(1.5) : s(1),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.22),
                blurRadius: s(12),
                spreadRadius: s(0.5),
                offset: Offset(0, v(6)),
              ),

              BoxShadow(
                color: Colors.white,
                blurRadius: s(6),
                offset: Offset(0, -v(2)),
              ),
            ],
          ),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(
                icon,
                color: color,
                size: s(22),
              ),

              SizedBox(height: v(4)),

              Text(
                title,
                textAlign: TextAlign.center,

                style: TextStyle(
                  color: darkText,
                  fontSize: s(11),
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
