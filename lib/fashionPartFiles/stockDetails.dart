import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'updateStock.dart';
class StockDetailsPage extends StatefulWidget {
  const StockDetailsPage({super.key});

  @override
  State<StockDetailsPage> createState() => _StockDetailsPageState();
}

class _StockDetailsPageState extends State<StockDetailsPage> {

  final Color orange = const Color(0xFFED8023);
  final Color background = const Color(0xFFF4F4F7);
  final Color darkText = const Color(0xFF1B1B1F);
  final Color greyText = const Color(0xFF888891);

  bool showAll = false;

  final TextEditingController stockController = TextEditingController();

  int currentStock = 120;

  final List<Map<String, dynamic>> movements = [
    {
      'title': 'Stock Added',
      'quantity': '+100 Units',
      'date': '29 Oct, 2026',
      'time': '10:30 am',
      'added': true,
    },
    {
      'title': 'Stock Sold',
      'quantity': '+100 Units',
      'date': '29 Oct, 2026',
      'time': '10:30 am',
      'added': false,
    },
    {
      'title': 'Stock Added',
      'quantity': '+100 Units',
      'date': '29 Oct, 2026',
      'time': '10:30 am',
      'added': true,
    },
    {
      'title': 'Stock Sold',
      'quantity': '+100 Units',
      'date': '29 Oct, 2026',
      'time': '10:30 am',
      'added': false,
    },
    {
      'title': 'Stock Added',
      'quantity': '+100 Units',
      'date': '29 Oct, 2026',
      'time': '10:30 am',
      'added': true,
    },
    {
      'title': 'Stock Sold',
      'quantity': '+100 Units',
      'date': '29 Oct, 2026',
      'time': '10:30 am',
      'added': false,
    },
  ];

  @override
  void dispose() {
    stockController.dispose();
    super.dispose();
  }

  void updateStocks() {
    stockController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          title: const Text(
            'Update Stocks',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          content: TextField(
            controller: stockController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter stock quantity',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: orange),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final quantity =
                int.tryParse(stockController.text.trim());

                if (quantity == null || quantity <= 0) {
                  return;
                }

                setState(() {
                  currentStock += quantity;

                  movements.insert(0, {
                    'title': 'Stock Added',
                    'quantity': '+$quantity Units',
                    'date': '12 Nov, 2026',
                    'time': '10:30 am',
                    'added': true,
                  });
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double scale = (width / 390).clamp(0.85, 1.2);
    double size(double value) => value * scale;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.15),
        titleSpacing: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: darkText,
            size: size(25),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          'Stock Details',
          style: TextStyle(
            color: darkText,
            fontSize: size(16),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            size(15),
            size(12),
            size(15),
            size(20),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // PRODUCT INFORMATION CARD
              productCard(size),

              SizedBox(height: size(20)),

              // STOCK MOVEMENTS CARD
              movementsCard(size),

              SizedBox(height: size(15)),

              // UPDATE STOCK BUTTON
              updateButton(size),
            ],
          ),
        ),
      ),
    );
  }

  // PRODUCT INFORMATION CARD
  Widget productCard(double Function(double) size) {
    return Container(
      padding: EdgeInsets.all(size(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: size(8),
            offset: Offset(0, size(3)),
          ),
        ],
      ),

      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size(10)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.20),
                      blurRadius: size(9),
                      spreadRadius: size(1),
                      offset: Offset(0, size(4)),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(size(8)),
                  child: Image.asset(
                    'assets/images/mi (1).png',
                    width: size(80),
                    height: size(80),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: size(80),
                        height: size(80),
                        color: const Color(0xFFEDEDF1),
                        child: const Icon(Icons.image_outlined),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(width: size(15)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(
                      'Stylish Women Floral Dress',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: darkText,
                        fontSize: size(16),
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: size(5)),

                    Text(
                      'SKU: FS006',
                      style: TextStyle(
                        color: greyText,
                        fontSize: size(14),
                      ),
                    ),

                    SizedBox(height: size(5)),

                    Text(
                      '₹2,499',
                      style: TextStyle(
                        color: darkText,
                        fontSize: size(16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: size(10)),

          // STOCK SUMMARY
          Row(
            children: [
              Expanded(
                child: stockInfoBox(
                  size: size,
                  icon: Icons.account_balance,
                  title: 'Current Stock',
                  value: '$currentStock',
                ),
              ),

              SizedBox(width: size(10)),

              Expanded(
                child:stockInfoBox(
                  size: size,
                  icon: Icons.shopping_cart_outlined,
                  title: 'Available for Sale',
                  value: '$currentStock',
                  highlighted: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // STOCK SUMMARY BOX
  Widget stockInfoBox({
    required double Function(double) size,
    required IconData icon,
    required String title,
    required String value,
    bool highlighted = false,
  }) {
    return Container(
      height: size(112),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E9),
        borderRadius: BorderRadius.circular(size(10)),
        border: Border.all(
          color: const Color(0xFFFFD4B8),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: orange,
            size: size(30),
          ),

          SizedBox(height: size(10)),

          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: size(14),
              fontWeight: FontWeight.w500,
            ),
          ),

          SizedBox(height: size(10)),

          Text(
            value,
            style: TextStyle(
              color: Colors.black,
              fontSize: size(20),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
  // STOCK MOVEMENTS CARD
  Widget movementsCard(double Function(double) size) {

    final visibleMovements = showAll
        ? movements
        : movements.take(6).toList();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size(12),
        vertical: size(10),
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: size(8),
            offset: Offset(0, size(3)),
          ),
        ],
      ),

      child: Column(
        children: [
          // HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stock Movements',
                    style: TextStyle(
                      color: darkText,
                      fontSize: size(16),
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: size(5)),

                  Container(
                    width: size(50),
                    height: size(3),
                    color: orange,
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    showAll = !showAll;
                  });
                },
                child: Text(
                  showAll ? 'See Less' : 'See All',
                  style: TextStyle(
                    color: orange,
                    fontSize: size(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: size(10)),

          // MOVEMENT LIST
          ...visibleMovements.map((movement) {
            return movementItem(
              movement,
              size,
            );
          }),
        ],
      ),
    );
  }
// SINGLE MOVEMENT ITEM
  Widget movementItem(
      Map<String, dynamic> movement,
      double Function(double) size,
      ) {
    final bool added = movement['added'] as bool;
    final int index = movements.indexOf(movement);
    final bool isLast = index == movements.length - 1;
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: size(10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // MOVEMENT ICON
              Container(
                width: size(28),
                height: size(28),
                decoration: BoxDecoration(
                  color: added
                      ? const Color(0xFFDCEEDC)
                      : const Color(0xFFFFE0E2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  added
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  color: added
                      ? const Color(0xFF288A36)
                      : Colors.redAccent,
                  size: size(20),
                ),
              ),

              SizedBox(width: size(10)),

              // TITLE AND QUANTITY
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movement['title'],
                      style: TextStyle(
                        color: darkText,
                        fontSize: size(13),
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: size(10)),

                    Text(
                      movement['quantity'],
                      style: TextStyle(
                        color: added
                            ? const Color(0xFF288A36)
                            : Colors.redAccent,
                        fontSize: size(10),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // DATE AND TIME
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    movement['date'],
                    style: TextStyle(
                      color: greyText,
                      fontSize: size(12),
                    ),
                  ),

                  SizedBox(height: size(10)),

                  Text(
                    movement['time'],
                    style: TextStyle(
                      color: greyText,
                      fontSize: size(12),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // DOTTED DIVIDER
          if (!isLast) ...[
            SizedBox(height: size(10)),

            Row(
              children: List.generate(
                60,
                    (index) => Expanded(
                  child: Container(
                    height: 1,
                    color: index.isEven
                        ? const Color(0xFFE0E0E0)
                        : Colors.transparent,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // UPDATE STOCK BUTTON
  Widget updateButton(double Function(double) size) {
    return Container(
      width: double.infinity,
      height: size(45),
      decoration: BoxDecoration(
        color: orange,
        borderRadius: BorderRadius.circular(size(10)),
        boxShadow: [
          BoxShadow(
            color: orange.withOpacity(0.3),
            blurRadius: size(8),
            offset: Offset(0, size(3)),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(size(10)),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const UpdateStockPage(),
              ),
            );
          },

          child: Center(
            child: Text(
              'UPDATE STOCKS',
              style: TextStyle(
                color: Colors.white,
                fontSize: size(16),
                fontWeight: FontWeight.w900,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
