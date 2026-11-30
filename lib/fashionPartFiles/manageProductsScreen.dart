import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'newProduct1.dart';

class _ProductItem {
  final String title;
  final String sku;
  final String wear;
  final String category;
  final double mrp;
  final double selling;
  final String status;
  final String image;
  final int extraImages;
  final List<Color> colors;
  final List<String> sizes;

  const _ProductItem({
    required this.title,
    required this.sku,
    required this.wear,
    required this.category,
    required this.mrp,
    required this.selling,
    required this.status,
    required this.image,
    this.extraImages = 5,
    required this.colors,
    required this.sizes,
  });

  int get discount =>
      mrp > 0 ? ((mrp - selling) / mrp * 100).round() : 0;
}

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F2);
  final Color borderColor = const Color(0xFFE6E0DA);
  final Color darkGreen = const Color(0xFF0B6B0B);

  final TextEditingController searchController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();
  final TextEditingController dateRangeController = TextEditingController();

  final List<String> categories = ['All', 'Men', 'Women', 'Kids'];
  final List<String> statusOptions = [
    'All',
    'Active',
    'Pending',
    'Reject'
  ];

  String selectedCategory = 'All';
  String selectedStatus = 'All';
  Set<String> selectedOrderStatuses = {'All'};
  DateTime? selectedDate;
  String query = '';

  // MediaQuery responsive helpers
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25).toDouble();

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20).toDouble();

  static const List<Color> _dummyColors = [
    Color(0xFFF4B6B6),
    Color(0xFF9DBB9D),
    Color(0xFFD9A3A3),
    Color(0xFFD8B8A0),
    Color(0xFF9E9E9E),
  ];

  final List<_ProductItem> products = const [
    _ProductItem(
      title: "Men's Slim Fit Shirt",
      sku: 'MD-206',
      wear: "Men's Wear",
      category: 'Men',
      mrp: 2999,
      selling: 1499,
      status: 'Active',
      image: 'assets/images/oneProduct.png',
      colors: _dummyColors,
      sizes: ['M', 'XXL', 'XXL'],
    ),
    _ProductItem(
      title: "Men's Slim Fit Shirt",
      sku: 'MD-206',
      wear: "Men's Wear",
      category: 'Women',
      mrp: 2999,
      selling: 1499,
      status: 'Pending',
      image: 'assets/images/oneProduct.png',
      colors: _dummyColors,
      sizes: ['M', 'XXL', 'XXL'],
    ),
    _ProductItem(
      title: "Men's Slim Fit Shirt",
      sku: 'MD-206',
      wear: "Men's Wear",
      category: 'Women',
      mrp: 2999,
      selling: 1499,
      status: 'Reject',
      image: 'assets/images/oneProduct.png',
      colors: _dummyColors,
      sizes: ['M', 'XXL', 'XXL'],
    ),
    _ProductItem(
      title: "Men's Slim Fit Shirt",
      sku: 'MD-206',
      wear: "Men's Wear",
      category: 'Kids',
      mrp: 2999,
      selling: 1499,
      status: 'Active',
      image: 'assets/images/oneProduct.png',
      colors: _dummyColors,
      sizes: ['M', 'XXL', 'XXL'],
    ),
  ];

  @override
  void dispose() {
    searchController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    dateRangeController.dispose();
    super.dispose();
  }

  String fmt(double value) =>
      value % 1 == 0
          ? value.toStringAsFixed(0)
          : value.toStringAsFixed(2);

  List<_ProductItem> get filtered {
    final q = query.trim().toLowerCase();

    return products.where((p) {
      final okCategory =
          selectedCategory == 'All' || p.category == selectedCategory;

      final okStatus =
          selectedStatus == 'All' || p.status == selectedStatus;

      final okQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);

      return okCategory && okStatus && okQuery;
    }).toList();
  }

  int countFor(String category) => category == 'All'
      ? products.length
      : products.where((p) => p.category == category).length;

  int countStatus(String status) =>
      products.where((p) => p.status == status).length;

  Color statusColor(String status) {
    switch (status) {
      case 'Active':
        return darkGreen;
      case 'Pending':
        return orange;
      default:
        return Colors.red;
    }
  }

  // FILTER BOTTOM SHEET
  void showFilter() {
    Set<String> tempStatuses = {...selectedOrderStatuses};
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (bottomSheetContext) {
        final double sheetWidth = s(410) > screenWidth ? screenWidth : s(410);
        final double sheetHeight =
        v(540) > screenHeight * 0.90
            ? screenHeight * 0.90
            : v(540);

        return StatefulBuilder(
          builder: (context, setSheetState) {

            return Align(
              alignment: Alignment.bottomCenter,

              child: Container(
                width: sheetWidth,
                height: sheetHeight,

                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(s(20)),
                    topRight: Radius.circular(s(20)),
                  ),
                ),

                child: Column(
                  children: [
                    // TOP HANDLE
                    SizedBox(height: v(10)),

                    Container(
                      width: s(80),
                      height: v(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D9D9),
                        borderRadius: BorderRadius.circular(s(5)),
                      ),
                    ),

                    SizedBox(height: v(10)),

                    // TITLE
                    Text(
                      'Filter',
                      style: TextStyle(
                        fontSize: s(16),
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),

                    SizedBox(height: v(15)),

                    // FILTER CONTENT
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: s(20),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // ORDER STATUS CARD

                            Container(
                              width: double.infinity,
                              height: v(220),
                              padding: EdgeInsets.all(s(10)),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(s(10)),
                                border: Border.all(
                                  color: const Color(0xFFE7E7E7),
                                  width: s(1),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order Status',
                                    style: TextStyle(
                                      fontSize: s(17),
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),

                                  SizedBox(height: v(5)),

                                  Container(
                                    width: s(50),
                                    height: v(3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF7417),
                                      borderRadius: BorderRadius.circular(s(20)),
                                    ),
                                  ),

                                  SizedBox(height: v(16)),

                                  ...[
                                    'All',
                                    'Pending',
                                    'Shipped',
                                    'Delivered',
                                    'Cancelled',
                                  ].map((status) {

                                    bool isChecked =
                                    tempStatuses.contains(status);

                                    return GestureDetector(
                                      onTap: () {
                                        setSheetState(() {

                                          if (status == 'All') {
                                            tempStatuses = {'All'};
                                          } else {
                                            tempStatuses.remove('All');

                                            if (tempStatuses.contains(status)) {
                                              tempStatuses.remove(status);
                                            } else {
                                              tempStatuses.add(status);
                                            }

                                            if (tempStatuses.isEmpty) {
                                              tempStatuses.add('All');
                                            }
                                          }
                                        });
                                      },
                                      child: SizedBox(
                                        height: v(30),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: s(20),
                                              height: s(20),

                                              decoration: BoxDecoration(
                                                color: isChecked
                                                    ? const Color(0xFFFF7417)
                                                    : Colors.white,

                                                borderRadius:
                                                BorderRadius.circular(s(4)),

                                                border: Border.all(
                                                  color: isChecked
                                                      ? const Color(0xFFFF7417)
                                                      : const Color(0xFFD0D0D0),
                                                  width: s(1),
                                                ),
                                              ),

                                              child: isChecked
                                                  ? Icon(
                                                Icons.check,
                                                color: Colors.white,
                                                size: s(17),
                                              )
                                                  : null,
                                            ),

                                            SizedBox(width: s(10)),

                                            Text(
                                              status,
                                              style: TextStyle(
                                                fontSize: s(15),
                                                color: Colors.black,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),

                            SizedBox(height: v(20)),

                            // DATE RANGE FIELD
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    DateTime? pickedDate = await showDatePicker(
                                      context: bottomSheetContext,
                                      initialDate: selectedDate ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2100),
                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme: const ColorScheme.light(
                                              primary: Color(0xFFF58220),
                                              onPrimary: Colors.white,
                                              surface: Colors.white,
                                              onSurface: Colors.black,
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );

                                    if (pickedDate != null) {
                                      selectedDate = pickedDate;

                                      dateRangeController.text =
                                      '${pickedDate.day.toString().padLeft(2, '0')}/'
                                          '${pickedDate.month.toString().padLeft(2, '0')}/'
                                          '${pickedDate.year}';

                                      setSheetState(() {});
                                    }
                                  },

                                  child: Container(
                                    height: v(45),
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(horizontal: s(15)),

                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(s(10)),
                                      border: Border.all(
                                        color: const Color(0xFFE5E5E5),
                                      ),
                                    ),

                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          dateRangeController.text.isEmpty
                                              ? 'Select Date'
                                              : dateRangeController.text,
                                          style: TextStyle(
                                            fontSize: s(14),
                                            color: dateRangeController.text.isEmpty
                                                ? const Color(0xFF999999)
                                                : Colors.black,
                                          ),
                                        ),

                                        Icon(
                                          Icons.keyboard_arrow_down,
                                          size: s(25),
                                          color: Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                Positioned(
                                  left: s(10),
                                  top: -v(7),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: s(5)),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(s(5)),
                                    ),
                                    child: Text(
                                      'Date Range',
                                      style: TextStyle(
                                        fontSize: s(12),
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: v(20)),

                            // MIN PRICE AND MAX PRICE
                            Row(
                              children: [
                                Expanded(
                                  child: buildPriceField(
                                    label: 'Min Price',
                                    controller: minPriceController,
                                  ),
                                ),

                                SizedBox(width: s(15)),

                                Expanded(
                                  child: buildPriceField(
                                    label: 'Max Price',
                                    controller: maxPriceController,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // BOTTOM BUTTONS
                    Container(
                      color: Colors.white,
                      padding: EdgeInsets.fromLTRB(
                        s(14),
                        v(12),
                        s(14),
                        v(20),
                      ),

                      child: Row(
                        children: [
                          // RESET BUTTON
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedOrderStatuses = {'All'};
                                });

                                setSheetState(() {
                                  tempStatuses = {'All'};

                                  selectedDate = null;

                                  dateRangeController.clear();
                                  minPriceController.clear();
                                  maxPriceController.clear();
                                });
                              },

                              child: Container(
                                height: v(45),

                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(s(10)),
                                  border: Border.all(
                                    color: const Color(0xFFE7E7E7),
                                  ),
                                ),

                                alignment: Alignment.center,

                                child: Text(
                                  'RESET',
                                  style: TextStyle(
                                    fontSize: s(16),
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF777777),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(width: s(15)),

                          // APPLY BUTTON

                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedOrderStatuses = {...tempStatuses};
                                });
                                Navigator.pop(bottomSheetContext);
                              },
                              child: Container(
                                height: v(45),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF58220),
                                  borderRadius: BorderRadius.circular(s(10)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.12),
                                      blurRadius: s(5),
                                      offset: Offset(0, v(2)),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'APPLY',
                                  style: TextStyle(
                                    fontSize: s(16),
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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
  }

  // PRICE TEXT FIELD
  Widget buildPriceField({
    required String label,
    required TextEditingController controller,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: v(45),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(s(10)),
            border: Border.all(
              color: const Color(0xFFE5E5E5),
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontSize: s(14),
              color: Colors.black,
            ),
            decoration: InputDecoration(
              hintText: 'Enter Price',
              hintStyle: TextStyle(
                fontSize: s(14),
                color: const Color(0xFFAAAAAA),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: s(12),
                vertical: v(13),
              ),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
        Positioned(
          left: s(10),
          top: -v(7),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: s(5),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(5)),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: s(12),
                color: Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Header ----------
  Widget buildHeader() {
    return Container(
      height: v(80),
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        s(15),
        v(10),
        s(15),
        v(15),
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Color(0xFFFCE8D7),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(s(20)),
          bottomRight: Radius.circular(s(20)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: s(8),
            offset: Offset(0, v(3)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manage  Products',
            style: TextStyle(
              fontSize: s(17),
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: v(5)),
          Text(
            'Add, Update, Edit or remove your products',
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Stats Card ----------
  Widget buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String percent,
    required Color percentColor,
    required IconData arrow,
    required String label,
  }) {
    return Expanded(
      child: Container(
        height: v(110),
        padding: EdgeInsets.fromLTRB(
          s(5),
          v(6),
          s(5),
          v(6),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F0E1),
          borderRadius: BorderRadius.circular(s(10)),
          border: Border.all(
            color: const Color(0xFFE3DFBD),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: s(24),
              width: s(24),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(s(5)),
              ),
              child: Icon(
                icon,
                size: s(20),
                color: iconColor,
              ),
            ),
            SizedBox(height: v(10)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: s(16),
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(width: s(30)),
                  Icon(
                    arrow,
                    size: s(12),
                    color: percentColor,
                  ),
                  Text(
                    percent,
                    style: TextStyle(
                      fontSize: s(12),
                      fontWeight: FontWeight.w600,
                      color: percentColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: v(5)),
            Text(
              label,
              style: TextStyle(
                fontSize: s(12),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF555555),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStats() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(17)),
      child: Row(
        children: [
          buildStatCard(
            icon: Icons.inventory_2_outlined,
            iconColor: Colors.deepPurple,
            value: '${products.length}',
            percent: '12%',
            percentColor: darkGreen,
            arrow: Icons.arrow_upward,
            label: 'Total\nProducts',
          ),
          SizedBox(width: s(8)),
          buildStatCard(
            icon: Icons.check_circle_outline,
            iconColor: darkGreen,
            value: '${countStatus('Active')}',
            percent: '12%',
            percentColor: darkGreen,
            arrow: Icons.arrow_upward,
            label: 'Active\nProducts',
          ),
          SizedBox(width: s(8)),
          buildStatCard(
            icon: Icons.access_time,
            iconColor: orange,
            value: '${countStatus('Pending')}',
            percent: '12%',
            percentColor: darkGreen,
            arrow: Icons.arrow_upward,
            label: 'Pending\nApproval',
          ),
          SizedBox(width: s(8)),
          buildStatCard(
            icon: Icons.cancel_outlined,
            iconColor: Colors.red,
            value: '${countStatus('Reject')}',
            percent: '12%',
            percentColor: Colors.red,
            arrow: Icons.arrow_upward,
            label: 'Rejected\nProduct',
          ),
        ],
      ),
    );
  }

  // ---------- Search + Filter ----------
  Widget buildSearchRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(17)),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: v(45),
              padding: EdgeInsets.symmetric(horizontal: s(12)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: s(6),
                    offset: Offset(0, v(2)),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: orange,
                    size: s(25),
                  ),
                  SizedBox(width: s(10)),
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      cursorColor: orange,
                      style: TextStyle(fontSize: s(14)),
                      onChanged: (value) {
                        setState(() => query = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search by product ...',
                        hintStyle: TextStyle(
                          fontSize: s(14),
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  Container(
                    height: v(24),
                    width: s(1),
                    color: const Color(0xFFDDDDDD),
                  ),
                  SizedBox(width: s(10)),
                  Icon(
                    Icons.mic,
                    color: orange,
                    size: s(25),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: s(10)),
          GestureDetector(
            onTap: showFilter,
            child: Container(
              height: v(45),
              padding: EdgeInsets.symmetric(horizontal: s(18)),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE4E4E6),
                borderRadius: BorderRadius.circular(s(10)),
                border: selectedStatus != 'All'
                    ? Border.all(color: orange, width: s(1.2))
                    : Border.all(
                  color: const Color(0x1A000000),
                  width: s(1.2),
                ),
              ),
              child: Text(
                'Filter',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Category Chips ----------
  Widget buildCategoryChips() {
    return SizedBox(
      height: v(37),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: s(17)),
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: s(10)),
        itemBuilder: (context, index) {
          final category = categories[index];
          final bool isSel = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() => selectedCategory = category);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: s(18)),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSel ? Colors.black : Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                border: Border.all(
                  color: isSel ? Colors.black : borderColor,
                ),
              ),
              child: Text(
                '$category (${countFor(category)})',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w500,
                  color: isSel ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------- Product Image ----------
  Widget buildImage(String path, {double radius = 8}) {
    final placeholder = Container(
      color: const Color(0xFFE9E3DD),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: Colors.grey,
        size: s(22),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(s(radius)),
      child: SizedBox.expand(
        child: path.startsWith('http')
            ? Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        )
            : Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );
  }

  // ---------- Status Badge ----------
  Widget buildStatusBadge(String status) {
    final Color color = statusColor(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: s(10),
        vertical: v(3),
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(s(20)),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: s(12),
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ---------- More Button ----------
  Widget buildMoreButton() {
    return GestureDetector(
      onTap: () {
        // More options yahan (edit / delete etc.)
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: s(12),
          vertical: v(4),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFE4E4E6),
          borderRadius: BorderRadius.circular(s(5)),
        ),
        child: Text(
          'More',
          style: TextStyle(
            fontSize: s(12),
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  // ---------- Image Column ----------
  Widget buildImageColumn(_ProductItem p) {
    return SizedBox(
      width: s(76),
      child: Column(
        children: [
          SizedBox(
            width: s(76),
            height: v(88),
            child: buildImage(p.image),
          ),
          SizedBox(height: v(10)),
          Container(
            width: s(70),
            height: v(30),
            padding: EdgeInsets.all(s(1)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(s(5)),
                bottomLeft: Radius.circular(s(5)),
              ),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0x332D74FF),
                  Color(0x002D74FF),
                ],
                stops: [0.0301, 1.0],
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: s(21),
                  height: v(29),
                  child: buildImage(p.image, radius: 5),
                ),
                SizedBox(width: s(5)),
                Expanded(
                  child: Text(
                    '+${p.extraImages}\nImages',
                    style: TextStyle(
                      fontSize: s(10),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF3D4F7C),
                      height: 1.2,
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

  // ---------- Color Dots ----------
  Widget buildColorDots(List<Color> colors) {
    return Row(
      children: colors.map((color) {
        return Container(
          margin: EdgeInsets.only(right: s(5)),
          width: s(15),
          height: s(15),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(s(5)),
          ),
        );
      }).toList(),
    );
  }

  // ---------- Size Chips ----------
  Widget buildSizeChips(List<String> sizes) {
    return Row(
      children: [
        Text(
          'Size',
          style: TextStyle(
            fontSize: s(14),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(width: s(10)),
        Expanded(
          child: Wrap(
            spacing: s(6),
            runSpacing: v(4),
            children: sizes.map((size) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(11),
                  vertical: v(4),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E9E9),
                  borderRadius: BorderRadius.circular(s(10)),
                ),
                child: Text(
                  size,
                  style: TextStyle(
                    fontSize: s(12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ---------- Product Info Column ----------
  Widget buildInfoColumn(_ProductItem p) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Status
          Row(
            children: [
              Expanded(
                child: Text(
                  p.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(15),
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(width: s(6)),
              buildStatusBadge(p.status),
            ],
          ),
          SizedBox(height: v(10)),

          // SKU + More
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        'SKU: ${p.sku}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: s(14),
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    SizedBox(width: s(5)),
                    Container(
                      width: s(5),
                      height: s(5),
                      decoration: BoxDecoration(
                        color: orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: s(5)),
                    Flexible(
                      child: Text(
                        p.wear,
                        maxLines: 1,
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
              ),
              SizedBox(width: s(5)),
              buildMoreButton(),
            ],
          ),
          SizedBox(height: v(5)),

          // Price + Discount
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: s(5),
            runSpacing: v(4),
            children: [
              Text(
                '₹${fmt(p.selling)}',
                style: TextStyle(
                  fontSize: s(15),
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              Text(
                '₹${fmt(p.mrp)}',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(8),
                  vertical: v(2),
                ),
                decoration: BoxDecoration(
                  color: darkGreen,
                  borderRadius: BorderRadius.circular(s(5)),
                ),
                child: Text(
                  '${p.discount}% off',
                  style: TextStyle(
                    fontSize: s(13),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: v(8)),

          buildColorDots(p.colors),
          SizedBox(height: v(8)),
          buildSizeChips(p.sizes),
        ],
      ),
    );
  }

  // ---------- Product Card ----------
  Widget buildProductCard(_ProductItem p) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: v(14)),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildImageColumn(p),
          SizedBox(width: s(10)),
          buildInfoColumn(p),
        ],
      ),
    );
  }

  // ---------- Product List ----------
  Widget buildProductList() {
    final list = filtered;
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: v(40)),
        child: Center(
          child: Text(
            'No products found',
            style: TextStyle(
              fontSize: s(14),
              color: Colors.grey,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(17)),
      child: Column(
        children: list.map(buildProductCard).toList(),
      ),
    );
  }

  // ---------- Build ----------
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
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(24),
          ),
        ),
        title: Text(
          'Manage',
          style: TextStyle(
            color: Colors.black,
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NewProductOneScreen(),
                ),
              );
            },
            child: Padding(
              padding: EdgeInsets.only(right: s(17)),
              child: Center(
                child: Text(
                  '+ Add Products',
                  style: TextStyle(
                    color: orange,
                    fontSize: s(16),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          buildHeader(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: v(20)),
                buildStats(),
                SizedBox(height: v(20)),
                buildSearchRow(),
                SizedBox(height: v(20)),
                buildCategoryChips(),
                SizedBox(height: v(20)),
                buildProductList(),
                SizedBox(height: v(60)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
