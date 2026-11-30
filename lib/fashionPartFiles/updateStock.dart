import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'stockAlert.dart';
class UpdateStockPage extends StatefulWidget {
  const UpdateStockPage({super.key});

  @override
  State<UpdateStockPage> createState() => _UpdateStockPageState();
}

class _UpdateStockPageState extends State<UpdateStockPage> {

  final Color orange = const Color(0xFFED8023);
  final Color background = const Color(0xFFF2F2F7);
  final Color darkText = const Color(0xFF171717);
  final Color greyText = const Color(0xFF777780);

  double scale = 1;

  double size(double value) => value * scale;

  bool isAddStock = true;

  final TextEditingController quantityController =
  TextEditingController();

  final TextEditingController reasonController =
  TextEditingController(text: 'Stock Replacement');

  @override
  void dispose() {
    quantityController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  void addQuantity(int value) {
    int current = int.tryParse(quantityController.text) ?? 0;

    setState(() {
      quantityController.text = (current + value).toString();
    });
  }

  void updateStock() {
    if (quantityController.text.trim().isEmpty ||
        (int.tryParse(quantityController.text) ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid quantity'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAddStock
              ? 'Stock added successfully'
              : 'Stock reduced successfully',
        ),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const StockAlertPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    double width = MediaQuery.of(context).size.width;
    scale = (width / 390).clamp(0.85, 1.2);

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.12),
        centerTitle: false,
        titleSpacing: 0,

        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: darkText,
            size: size(23),
          ),
          onPressed: () => Navigator.pop(context),
        ),

        title: Text(
          'Update Stock',
          style: TextStyle(
            color: darkText,
            fontSize: size(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  size(16),
                  size(16),
                  size(16),
                  size(20),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // PRODUCT CARD
                    productCard(),

                    SizedBox(height: size(18)),

                    // ADD / REDUCE STOCK
                    Row(
                      children: [

                        Expanded(
                          child: stockOption(
                            title: 'Add Stock',
                            selected: isAddStock,
                            onTap: () {
                              setState(() {
                                isAddStock = true;
                              });
                            },
                          ),
                        ),

                        Expanded(
                          child: stockOption(
                            title: 'Reduce Stock',
                            selected: !isAddStock,
                            onTap: () {
                              setState(() {
                                isAddStock = false;
                              });
                            },
                          ),
                        ),

                      ],
                    ),

                    SizedBox(height: size(12)),

                    // QUANTITY FIELD
                    labeledField(
                      label: 'Quantity',
                      required: true,
                      child: TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: TextStyle(
                          color: darkText,
                          fontSize: size(13),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter Quantity...',
                          hintStyle: TextStyle(
                            color: greyText,
                            fontSize: size(12),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: size(12),
                            vertical: size(13),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: size(14)),

                    // QUICK QUANTITY BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child: quickButton('+10', 10),
                        ),
                        SizedBox(width: size(8)),
                        Expanded(
                          child: quickButton('+50', 50),
                        ),
                        SizedBox(width: size(8)),
                        Expanded(
                          child: quickButton('+100', 100),
                        ),
                      ],
                    ),

                    SizedBox(height: size(18)),

                    // REASON FIELD
                    labeledField(
                      label: 'Reason (Optional)',
                      required: false,
                      child: TextField(
                        controller: reasonController,
                        style: TextStyle(
                          color: darkText,
                          fontSize: size(12),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter Reason...',
                          hintStyle: TextStyle(
                            color: greyText,
                            fontSize: size(12),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: size(12),
                            vertical: size(13),
                          ),
                        ),
                      ),
                    ),

                  ],
                ),
              ),
            ),

            // BOTTOM UPDATE BUTTON
            Padding(
              padding: EdgeInsets.fromLTRB(
                size(16),
                size(8),
                size(16),
                size(16),
              ),
              child: updateButton(),
            ),

          ],
        ),
      ),
    );
  }

  // PRODUCT CARD
  Widget productCard() {

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: size(10),
            spreadRadius: size(1),
            offset: Offset(0, size(4)),
          ),
        ],
      ),

      child: Row(
        children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(size(7)),
            child: Image.asset(
              'assets/images/mi (1).png',
              width: size(66),
              height: size(82),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: size(66),
                  height: size(84),
                  color: const Color(0xFFE8E8EC),
                  child: Icon(
                    Icons.image,
                    color: greyText,
                  ),
                );
              },
            ),
          ),

          SizedBox(width: size(12)),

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
                    fontSize: size(14),
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: size(5)),

                Text(
                  'SKU: FS0001',
                  style: TextStyle(
                    color: greyText,
                    fontSize: size(12),
                  ),
                ),

                SizedBox(height: size(5)),

                Text(
                  '₹2,499',
                  style: TextStyle(
                    color: darkText,
                    fontSize: size(14),
                    fontWeight: FontWeight.w700,
                  ),
                ),

              ],
            ),
          ),

        ],
      ),
    );
  }

  // ADD / REDUCE OPTION
  Widget stockOption({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {

    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [

          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: selected ? orange : const Color(0xFFBDBDBD),
            size: size(20),
          ),

          SizedBox(width: size(6)),

          Flexible(
            child: Text(
              title,
              style: TextStyle(
                color: darkText,
                fontSize: size(13.5),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

        ],
      ),
    );
  }

  // LABELED FIELD
  Widget labeledField({
    required String label,
    required Widget child,
    required bool required,
  }) {

    return Stack(
      clipBehavior: Clip.none,
      children: [

        Container(
          margin: EdgeInsets.only(top: size(9)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size(9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: size(9),
                spreadRadius: size(1),
                offset: Offset(0, size(4)),
              ),
            ],
          ),
          child: child,
        ),

        Positioned(
          left: size(12),
          top: -1,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: size(6),
              vertical: size(2),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(size(6)),
            ),
            child: Text.rich(
              TextSpan(
                text: label,
                style: TextStyle(
                  color: darkText,
                  fontSize: size(12),
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  if (required)
                    const TextSpan(
                      text: '*',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
          ),
        ),

      ],
    );
  }

  // QUICK BUTTON
  Widget quickButton(String title, int value) {

    return SizedBox(
      height: size(43),
      child: ElevatedButton(
        onPressed: () => addQuantity(value),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: Colors.black.withOpacity(0.20),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size(8)),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: size(12),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // UPDATE BUTTON
  Widget updateButton() {

    return SizedBox(
      width: double.infinity,
      height: size(48),
      child: ElevatedButton(
        onPressed: updateStock,
        style: ElevatedButton.styleFrom(
          backgroundColor: orange,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: orange.withOpacity(0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size(9)),
          ),
        ),
        child: Text(
          'UPDATE STOCKS',
          style: TextStyle(
            color: Colors.white,
            fontSize: size(15),
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
