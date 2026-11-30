import 'package:fashion_partner/fashionPartFiles/RefundInfoPage.dart';
import 'package:flutter/material.dart';

const Color orangeColor = Color(0xFFFF6D00);
const Color backgroundColor = Color(0xFFF2F2F7);

class RefundPage extends StatefulWidget {
  const RefundPage({super.key});

  @override
  State<RefundPage> createState() => _RefundPageState();
}

class _RefundPageState extends State<RefundPage> {
  late double screenWidth;
  late double screenHeight;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  int selectedTab = 1;

  final List<String> tabs = [
    'Return Requests',
    'Refunds',
    'Completed',
  ];

  final List<int> tabFlex = [1, 1, 1];

  final TextEditingController searchController = TextEditingController();
  Set<String> selectedOrderStatuses = {'All'};
  DateTime? selectedDate;
  final TextEditingController dateRangeController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();

  final List<Map<String, dynamic>> completedOrders = [
    {
      'image': 'assets/images/girl1.png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
      'status': 'Processing',
    },
    {
      'image': 'assets/images/r&r (8).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
      'status': 'Processing',
    },
    {
      'image': 'assets/images/r&r (2).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
      'status': 'Pending',
    },
    {
      'image': 'assets/images/r&r (7).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
      'status': 'Pending',
    },
    {
      'image': 'assets/images/r&r (4).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
      'status': 'Pending',
    },
    {
      'image': 'assets/images/r&r (6).png',
      'name': 'Floral Women Kurti',
      'orderId': '#HSD1028e6',
      'date': '26 Oct 2026',
      'price': '₹2,499',
      'status': 'Processing',
    },
  ];

  List<Map<String, dynamic>> get filteredOrders {
    final query = searchController.text.toLowerCase().trim();

    return completedOrders.where((order) {
      return order['name'].toString().toLowerCase().contains(query) ||
          order['orderId'].toString().toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    dateRangeController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    screenWidth = media.size.width;
    screenHeight = media.size.height;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            size: s(25),
            color: Colors.black,
          ),
        ),
        title: Text(
          'Return & Refunds',
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // TABS SECTION - FIXED
            SizedBox(height: v(15)),
            SizedBox(
              height: v(58),
              child: Container(
                color: backgroundColor,
                child: SizedBox(
                  height: v(44),
                  child: CustomPaint(
                    painter: TabLinePainter(
                      selectedTab: selectedTab,
                      tabFlex: tabFlex,
                      lineColor: orangeColor,
                      scale: s(1),
                      verticalScale: v(1),
                    ),
                    child: Row(
                      children: List.generate(tabs.length, (index) {
                        bool isSelected = selectedTab == index;

                        return Expanded(
                          flex: tabFlex[index],
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              setState(() {
                                selectedTab = index;
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              child: Text(
                                tabs[index],
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: s(14),
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? orangeColor
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),

            // SEARCH AND FILTER - FIXED
            Padding(
              padding: EdgeInsets.fromLTRB(
                s(15),
                v(15),
                s(15),
                v(15),
              ),
              child: Row(
                children: [
                  // SEARCH BOX
                  Expanded(
                    child: Container(
                      height: v(45),
                      padding: EdgeInsets.symmetric(
                        horizontal: s(15),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(s(10)),
                        border: Border.all(
                          color: Colors.white,
                          width: s(1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.09),
                            blurRadius: s(7),
                            offset: Offset(0, v(3)),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: orangeColor,
                            size: s(25),
                          ),
                          SizedBox(width: s(10)),
                          Expanded(
                            child: TextField(
                              controller: searchController,
                              onChanged: (value) {
                                setState(() {});
                              },
                              style: TextStyle(
                                fontSize: s(14),
                                color: Colors.black,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search by product ...',
                                hintStyle: TextStyle(
                                  fontSize: s(14),
                                  color: Colors.black45,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.mic,
                            color: orangeColor,
                            size: s(25),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(width: s(10)),

                  // FILTER BUTTON
                  GestureDetector(
                    onTap: () {
                      showFilter();
                    },
                    child: Container(
                      height: v(45),
                      padding: EdgeInsets.symmetric(horizontal: s(10)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E8ED),
                        borderRadius: BorderRadius.circular(s(10)),
                        border: Border.all(
                          color: const Color(0xFFD6D6DC),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Filter',
                          style: TextStyle(
                            fontSize: s(14),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ONLY PRODUCT CARDS WILL SCROLL
            Expanded(
              child: filteredOrders.isEmpty
                  ? Center(
                child: Text(
                  'No orders found',
                  style: TextStyle(
                    fontSize: s(14),
                    color: Colors.grey,
                  ),
                ),
              )
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  s(17),
                  0,
                  s(17),
                  v(15),
                ),
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = filteredOrders[index];

                  return buildOrderCard(order);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // COMPLETED ORDER CARD
  Widget buildOrderCard(Map<String, dynamic> order) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const RefundInformationScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(s(10)),
      child: Container(
        height: v(110),
        margin: EdgeInsets.only(bottom: v(15)),
        padding: EdgeInsets.all(s(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.09),
              blurRadius: s(8),
              offset: Offset(0, v(3)),
            ),
          ],
        ),
        child: Row(
          children: [
            // PRODUCT IMAGE
        Transform.translate(
        offset: Offset(0, -v(5)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(s(8)),
              child: Image.asset(
                order['image'],
                width: s(68),
                height: v(68),
                alignment: Alignment.topCenter,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: s(68),
                    height: v(68),
                    color: const Color(0xFFF1E6E0),
                    child: Icon(
                      Icons.image_outlined,
                      color: Colors.grey,
                      size: s(25),
                    ),
                  );
                },
              ),
            ),
        ),

            SizedBox(width: s(10)),

            // PRODUCT DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order['name'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: s(12),
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(height: v(8)),

                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Order Id: ',
                          style: TextStyle(
                            fontSize: s(11),
                            color: Colors.grey.shade600,
                          ),
                        ),
                        TextSpan(
                          text: order['orderId'],
                          style: TextStyle(
                            fontSize: s(11),
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: v(8)),

                  Text(
                    order['price'],
                    style: TextStyle(
                      fontSize: s(13),
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(height: v(8)),

                  Row(
                    children: [
                      Text(
                        'initiated',
                        style: TextStyle(
                          fontSize: s(11),
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(width: s(10)),
                      Icon(
                        Icons.circle,
                        size: s(5),
                        color: Colors.grey.shade400,
                      ),
                      SizedBox(width: s(10)),
                      Flexible(
                        child: Text(
                          order['date'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: s(11),
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(width: s(5)),

            // STATUS AND PRICE
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: s(6),
                    vertical: v(2),
                  ),
                  decoration: BoxDecoration(
                    color: order['status'] == 'Processing'
                        ? const Color(0x1AFF0004)
                        : const Color(0x1AE39730),
                    borderRadius: BorderRadius.circular(s(3)),
                  ),
                  child: Text(
                    order['status'] ?? 'Processing',
                    style: TextStyle(
                      fontSize: s(9),
                      fontWeight: FontWeight.w600,
                      color: order['status'] == 'Processing'
                          ? const Color(0xFFFF0004)
                          : const Color(0xFFE39730),
                    ),
                  ),
                ),
                SizedBox(height: v(25)),
              ],
            ),
          ],
        ),
      ),
    );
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
}

// TAB BORDER PAINTER
class TabLinePainter extends CustomPainter {
  final int selectedTab;
  final List<int> tabFlex;
  final Color lineColor;
  final double scale;
  final double verticalScale;

  TabLinePainter({
    required this.selectedTab,
    required this.tabFlex,
    required this.lineColor,
    required this.scale,
    required this.verticalScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (tabFlex.isEmpty ||
        selectedTab < 0 ||
        selectedTab >= tabFlex.length) {
      return;
    }

    int total = tabFlex.fold(0, (sum, value) => sum + value);

    int before = 0;

    for (int i = 0; i < selectedTab; i++) {
      before += tabFlex[i];
    }

    double left = size.width * before / total;

    double right =
        size.width * (before + tabFlex[selectedTab]) / total;

    double top = 2 * verticalScale;
    double bottom = size.height - verticalScale;

    // SELECTED TAB CURVED BACKGROUND
    Path fillPath = Path();

    fillPath.moveTo(left - 8 * scale, bottom);

    fillPath.cubicTo(
      left + 4 * scale,
      bottom,
      left + 6 * scale,
      top + 24 * verticalScale,
      left + 12 * scale,
      top + 10 * verticalScale,
    );

    fillPath.quadraticBezierTo(
      left + 16 * scale,
      top,
      left + 30 * scale,
      top,
    );

    fillPath.lineTo(right - 30 * scale, top);

    fillPath.quadraticBezierTo(
      right - 16 * scale,
      top,
      right - 12 * scale,
      top + 10 * verticalScale,
    );

    fillPath.cubicTo(
      right - 6 * scale,
      top + 24 * verticalScale,
      right - 4 * scale,
      bottom,
      right + 8 * scale,
      bottom,
    );

    fillPath.close();

    // GRADIENT BACKGROUND
    Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withOpacity(0.2),
          lineColor.withOpacity(0),
        ],
      ).createShader(
        Rect.fromLTRB(
          left - 10 * scale,
          top,
          right + 10 * scale,
          bottom,
        ),
      );

    canvas.drawPath(fillPath, fillPaint);

    // CURVED ORANGE OUTLINE
    Path linePath = Path();

    linePath.moveTo(-14 * scale, bottom);
    linePath.lineTo(left - 8 * scale, bottom);

    linePath.cubicTo(
      left + 4 * scale,
      bottom,
      left + 6 * scale,
      top + 24 * verticalScale,
      left + 12 * scale,
      top + 10 * verticalScale,
    );

    linePath.quadraticBezierTo(
      left + 16 * scale,
      top,
      left + 30 * scale,
      top,
    );

    linePath.lineTo(right - 30 * scale, top);

    linePath.quadraticBezierTo(
      right - 16 * scale,
      top,
      right - 12 * scale,
      top + 10 * verticalScale,
    );

    linePath.cubicTo(
      right - 6 * scale,
      top + 24 * verticalScale,
      right - 4 * scale,
      bottom,
      right + 8 * scale,
      bottom,
    );

    linePath.lineTo(size.width + 14 * scale, bottom);

    Paint linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant TabLinePainter oldDelegate) {
    return oldDelegate.selectedTab != selectedTab ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.scale != scale ||
        oldDelegate.verticalScale != verticalScale ||
        oldDelegate.tabFlex != tabFlex;
  }
}

