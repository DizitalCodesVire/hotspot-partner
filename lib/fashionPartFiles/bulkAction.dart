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
  // Colors
  final Color orange = const Color(0xFFED8023);
  final Color green = const Color(0xFF087A25);
  final Color background = const Color(0xFFF4F4F7);
  final Color darkText = const Color(0xFF1B1B1F);
  final Color greyText = const Color(0xFF858585);

  // products
  late List<Map<String, dynamic>> products;

  // Jo products select hain
  final Set<String> selectedProducts = {};

  // Neeche kaun sa action selected hai
  String selectedAction = 'Update Stock';

  // Ubhra hua (raised) look dene wala shadow - sab boxes me yahi use hoga
  List<BoxShadow> get raisedShadow {
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.12),
        blurRadius: 10,
        spreadRadius: 1,
        offset: const Offset(0, 4),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();

    // Pichle page se products aaye to wahi lo, warna 7 dummy products banao
    products = widget.products.isNotEmpty
        ? widget.products.map((e) {
      final product = Map<String, dynamic>.from(e);
      product['name'] = 'Stylish Women Dress'; // sirf ye naam dikhega
      product['stock'] = 120; // 3 ki jagah 120 unit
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

    // Jis card pe click kiya tha wo select rahe, warna sab select
    if (widget.initialSelectedProduct != null) {
      selectedProducts.add(widget.initialSelectedProduct!['sku'].toString());
    } else {
      selectedProducts.addAll(products.map((e) => e['sku'].toString()));
    }
  }

  // FUNCTIONS
  bool get allSelected =>
      products.isNotEmpty && selectedProducts.length == products.length;

  // Select All / Deselect All
  void toggleAll(bool? value) {
    setState(() {
      if (value == true) {
        selectedProducts.addAll(products.map((e) => e['sku'].toString()));
      } else {
        selectedProducts.clear();
      }
    });
  }

  // Ek product select / unselect
  void toggleProduct(String sku) {
    setState(() {
      if (selectedProducts.contains(sku)) {
        selectedProducts.remove(sku);
      } else {
        selectedProducts.add(sku);
      }
    });
  }

  // Message dikhane ke liye
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // APPLY ACTIONS dabane par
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
              (product) => selectedProducts.contains(product['sku'].toString()),
        );
        selectedProducts.clear();
      });
      showMessage('Selected products deleted');
    }
  }

  // Stock update karne wala popup
  void showUpdateStockDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Update Stock'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'Enter stock quantity',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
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
                    if (selectedProducts.contains(product['sku'].toString())) {
                      product['stock'] = quantity;
                    }
                  }
                });

                Navigator.pop(dialogContext);
                showMessage('Stock updated successfully');
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    ).then((_) => controller.dispose());
  }

  // ------------------------------------------------------------
  // MAIN PAGE
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.25),
        titleSpacing: 0,
        centerTitle: false,

        // Title ke niche patli line
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE0E0E6)),
        ),

        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, color: darkText, size: 26),
        ),
        title: Text(
          'Bulk Actions',
          style: TextStyle(
            color: darkText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ---------------- BODY ----------------
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          children: [
            buildBanner(),
            const SizedBox(height: 16),
            buildSelectProductsCard(),
          ],
        ),
      ),

      // ---------------- BOTTOM PANEL ----------------
      bottomNavigationBar: buildBottomPanel(),
    );
  }

  // ------------------------------------------------------------
  // ORANGE BANNER
  // ------------------------------------------------------------
  Widget buildBanner() {
    return Container(
      height: 90,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xFFED8023), Color(0xFFFFB15E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: orange.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),

          // Kaala gola aur uske andar orange check
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: orange, size: 20),
          ),

          const SizedBox(width: 12),

          // Text
          const Expanded(
            child: Text(
              'Select multiple products\nand perform bulk action',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),

          // Shopping bag image (na mile to icon dikhega)
          Padding(
            padding: const EdgeInsets.only(right: 1),
            child: Image.asset(
              'assets/images/shopbag.png',
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.shopping_bag,
                  size: 65,
                  color: Colors.deepOrange,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // SELECT PRODUCTS CARD (white box)
  // ------------------------------------------------------------
  Widget buildSelectProductsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: raisedShadow,
      ),
      child: Column(
        children: [
          // "Select Products" aur "Select All"
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Products',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(height: 2.5, width: 51, color: orange),
                ],
              ),

              const Spacer(),

              GestureDetector(
                onTap: () => toggleAll(!allSelected),
                child: Text(
                  allSelected ? 'Deselect All' : 'Select All',
                  style: TextStyle(
                    fontSize: 14,
                    color: orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Har product ki row
          ...products.map((product) => buildProductRow(product)),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // EK PRODUCT KI ROW
  // ------------------------------------------------------------
  Widget buildProductRow(Map<String, dynamic> product) {
    final String sku = product['sku'].toString();
    final bool isSelected = selectedProducts.contains(sku);

    return GestureDetector(
      onTap: () => toggleProduct(sku),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFEFEFF3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Green checkbox
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: isSelected,
                onChanged: (_) => toggleProduct(sku),
                activeColor: green,
                checkColor: Colors.white,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: BorderSide(color: green, width: 1.5),
              ),
            ),

            const SizedBox(width: 10),

            // Product image
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                product['image'] ?? 'assets/images/mi (1).png',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 48,
                    height: 48,
                    color: const Color(0xFFEDEDF1),
                    child: const Icon(Icons.image_outlined, color: Colors.grey),
                  );
                },
              ),
            ),

            const SizedBox(width: 10),

            // Name aur SKU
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
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SKU: ${product['sku']}',
                    style: TextStyle(color: greyText, fontSize: 11),
                  ),
                ],
              ),
            ),

            // Grey stock chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFECECEC),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '${product['stock'] ?? 0} unit',
                style: TextStyle(
                  fontSize: 10,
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

  // ------------------------------------------------------------
  // BOTTOM PANEL (3 action buttons + APPLY ACTIONS)
  // ------------------------------------------------------------
  Widget buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Teen action buttons
            Row(
              children: [
                buildActionButton(
                  title: 'Update\nStock',
                  icon: Icons.inventory_2_outlined,
                  color: green,
                  action: 'Update Stock',
                ),
                const SizedBox(width: 10),
                buildActionButton(
                  title: 'Mark\nOut of Stock',
                  icon: Icons.remove_circle_outline,
                  color: const Color(0xFFFFB52E),
                  action: 'Mark Out of Stock',
                ),
                const SizedBox(width: 10),
                buildActionButton(
                  title: 'Delete\nProducts',
                  icon: Icons.delete_outline,
                  color: Colors.red,
                  action: 'Delete Products',
                ),
              ],
            ),

            const SizedBox(height: 12),

            // APPLY ACTIONS button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: applyAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: orange.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'APPLY ACTIONS',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Ek action button (Update Stock / Mark Out of Stock / Delete)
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
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFEDEDED), // teeno boxes ka grey background
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? orange : const Color(0xFFEAEAEA),
              width: selected ? 1.5 : 1,
            ),
            boxShadow: [
              // Neeche gehra shadow (ubhaar dene ke liye)
              BoxShadow(
                color: Colors.black.withOpacity(0.22),
                blurRadius: 12,
                spreadRadius: 0.5,
                offset: const Offset(0, 6),
              ),
              // Upar halki white chamak (3D look ke liye)
              const BoxShadow(
                color: Colors.white,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: darkText,
                  fontSize: 11,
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