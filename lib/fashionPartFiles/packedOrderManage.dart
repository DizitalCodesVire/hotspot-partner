import 'package:fashion_partner/fashionPartFiles/packedOrderDetail.dart';
import 'package:flutter/material.dart';

class PackedOrderManageScreen extends StatefulWidget {
  const PackedOrderManageScreen({super.key});

  @override
  State<PackedOrderManageScreen> createState() => _PackedOrderManageScreenState();
}

class _PackedOrderManageScreenState extends State<PackedOrderManageScreen> {

  final Color orange = const Color(0xFFF58220);
  final Color pageBg = const Color(0xFFF2F2F7);

  int selectedTab = 2;

  final TextEditingController searchController = TextEditingController();
  Set<String> selectedOrderStatuses = {'All'};
  DateTime? selectedDate;
  final TextEditingController dateRangeController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  // RESPONSIVE WIDTH AND FONT
  double s(double value) {
    return value * (screenWidth / 411).clamp(0.78, 1.25);
  }

  // RESPONSIVE HEIGHT
  double v(double value) {
    return value * (screenHeight / 890).clamp(0.80, 1.15);
  }

  final List<String> tabs = [
    'New',
    'Packing',
    'packed',
    'Shipped',
    'Delivered',
  ];

  final List<Map<String, dynamic>> orders = [
    {
      'image': 'assets/images/girl1.png',
      'id': '#HSD1028e6',
      'items': '2 Items',
      'price': '₹2,499',
      'partnerImage': 'assets/images/boy.png',
      'partnerLabel': 'Partner',
    },
    {
      'image': 'assets/images/girl2.png',
      'id': '#HSD1028e6',
      'items': '2 Items',
      'price': '₹2,499',
      'partnerImage': 'assets/images/boy.png',
      'partnerLabel': 'Partner',
    },
    {
      'image': 'assets/images/girl3.png',
      'id': '#HSD1028e6',
      'items': '2 Items',
      'price': '₹2,499',
      'partnerImage': 'assets/images/boy.png',
      'partnerLabel': 'Partner',
    },
    {
      'image': 'assets/images/girl4.png',
      'id': '#HSD1028e6',
      'items': '2 Items',
      'price': '₹2,499',
      'partnerImage': 'assets/images/boy.png',
      'partnerLabel': 'Partner',
    },
    {
      'image': 'assets/images/bag1.png',
      'id': '#HSD1028e6',
      'items': '2 Items',
      'price': '₹2,499',
      'partnerImage': 'assets/images/boy.png',
      'partnerLabel': 'Partner',
    },
  ];

  List<Map<String, dynamic>> get filteredOrders {
    final query = searchController.text.toLowerCase();

    return orders.where((order) {
      return order['id'].toString().toLowerCase().contains(query);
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
    return Scaffold(
      backgroundColor: pageBg,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        toolbarHeight: v(55),

        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: const Color(0xFF333333),
            size: s(24),
          ),
        ),

        title: Text(
          'Orders Manage',
          style: TextStyle(
            color: const Color(0xFF333333),
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),

            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: s(12),
                vertical: v(12),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // HEADING
                  Text(
                    'Order Management',
                    style: TextStyle(
                      fontSize: s(17),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(height: v(5)),

                  Text(
                    'Track your Manage and fulfil your orders',
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),

                  // ORANGE DIVIDER
                  SizedBox(height: v(5)),

                  SizedBox(
                    width: s(50),
                    child: Divider(
                      height: v(3),
                      thickness: v(3),
                      color: orange,
                    ),
                  ),

                  SizedBox(height: v(20)),

                  // STATISTICS CARDS
                  _buildStatistics(),

                  SizedBox(height: v(20)),

                  // ORDER TABS
                  _buildTabs(),

                  SizedBox(height: v(20)),

                  // SEARCH AND FILTER
                  _buildSearch(),

                  SizedBox(height: v(20)),

                  // ORDER LIST
                  ...filteredOrders.map(
                        (order) => _buildOrderCard(order),
                  ),

                  SizedBox(height: v(20)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // STATISTICS
  Widget _buildStatistics() {
    final List<Map<String, dynamic>> stats = [
      {
        'icon': Icons.inventory_2_outlined,
        'color': Colors.deepPurple,
        'number': '248',
        'title': 'Total Orders',
        'growth': '↑ 12%',
      },
      {
        'icon': Icons.access_time,
        'color': Colors.orange,
        'number': '248',
        'title': 'Packing',
        'growth': '↑ 12%',
      },
      {
        'icon': Icons.local_shipping_outlined,
        'color': Colors.green,
        'number': '248',
        'title': 'Shipped',
        'growth': '↑ 12%',
      },
      {
        'icon': Icons.cancel_outlined,
        'color': Colors.red,
        'number': '248',
        'title': 'Delivered',
        'growth': '↑ 12%',
      },
    ];

    return Row(
      children: stats.map((item) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: s(5)),

            padding: EdgeInsets.fromLTRB(
              s(5),
              v(6),
              s(5),
              v(6),
            ),

            constraints: BoxConstraints(
              minHeight: v(92),
            ),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(10)),
              border: Border.all(
                color: const Color(0xFFECE5DF),
              ),
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  padding: EdgeInsets.all(s(3)),
                  decoration: BoxDecoration(
                    color: item['color'].withOpacity(0.12),
                    borderRadius: BorderRadius.circular(s(5)),
                  ),
                  child: Icon(
                    item['icon'],
                    color: item['color'],
                    size: s(23),
                  ),
                ),

                SizedBox(height: v(5)),

                Text(
                  item['number'],
                  style: TextStyle(
                    fontSize: s(13),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: v(5)),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item['title'],
                    style: TextStyle(
                      fontSize: s(11),
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                ),

                SizedBox(height: v(5)),

                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.arrow_upward,
                        size: s(12),
                        color: Colors.green,
                      ),
                      Text(
                        "12%",
                        style: TextStyle(
                          fontSize: s(11),
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // TABS
  Widget _buildTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedTab == index;

          return Container(
            width: s(76),
            height: v(37),
            margin: EdgeInsets.only(right: s(10)),
            padding: EdgeInsets.all(s(10)),
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(s(10)),
              border: Border.all(
                color: isSelected ? Colors.black : const Color(0xFFE6E0DA),
                width: s(1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: s(5),
                  offset: Offset(0, v(2)),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: s(14),
                  color: isSelected ? Colors.white : Colors.grey,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // SEARCH BAR
  Widget _buildSearch() {
    return Row(
      children: [

        Expanded(
          child: Container(
            height: v(45),

            padding: EdgeInsets.symmetric(
              horizontal: s(10),
            ),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(s(10)),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: s(5),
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

                    onChanged: (value) {
                      setState(() {});
                    },

                    style: TextStyle(
                      fontSize: s(14),
                    ),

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

                Icon(
                  Icons.mic_none,
                  color: orange,
                  size: s(25),
                ),
              ],
            ),
          ),
        ),

        SizedBox(width: s(15)),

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
    );
  }

  // ORDER CARD
  Widget _buildOrderCard(Map<String, dynamic> order) {
    return InkWell(
      borderRadius: BorderRadius.circular(s(12)),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PackedOrderDetailScreen(order: order),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: v(12)),
        padding: EdgeInsets.symmetric(horizontal: s(10), vertical: v(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(12)),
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
            // PRODUCT IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(s(8)),
              child: Image.asset(
                order['image'],
                height: s(52),
                width: s(52),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: s(52),
                    width: s(52),
                    color: const Color(0xFFF2F2F2),
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: s(24),
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),

            SizedBox(width: s(12)),

            // ORDER ID + ITEMS • PRICE
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    order['id'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: v(8)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          order['items'],
                          style: TextStyle(
                            fontSize: s(14),
                            fontWeight: FontWeight.w500,
                            color: Colors.black54,
                          ),
                        ),
                        Container(
                          width: s(5),
                          height: s(5),
                          margin: EdgeInsets.symmetric(horizontal: s(6)),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          order['price'],
                          style: TextStyle(
                            fontSize: s(14),
                            fontWeight: FontWeight.w500,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: s(8)),

            // PARTNER AVATAR + LABEL
            SizedBox(
              width: s(56),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipOval(
                    child: Image.asset(
                      order['partnerImage'] ?? '',
                      height: s(34),
                      width: s(34),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: s(34),
                          width: s(34),
                          color: const Color(0xFFF2F2F2),
                          child: Icon(
                            Icons.person,
                            size: s(20),
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: v(4)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      order['partnerLabel'] ?? 'Partner',
                      style: TextStyle(
                        fontSize: s(11),
                        fontWeight: FontWeight.w500,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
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
