import 'package:fashion_partner/fashionPartFiles/orderDetailScreen.dart';
import 'package:flutter/material.dart';

class SaleOrderScreen extends StatefulWidget {
  const SaleOrderScreen({super.key});

  @override
  State<SaleOrderScreen> createState() => _SaleOrderScreenState();
}

class _SaleOrderScreenState extends State<SaleOrderScreen> {
  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25).toDouble();

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20).toDouble();

  final Color bgColor = const Color(0xFFF2F2F7);
  final TextEditingController searchController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();
  final TextEditingController dateRangeController = TextEditingController();

  int selectedTab = 0;
  String selectedFilter = "All Orders";
  Set<String> selectedOrderStatuses = {'All'};
  DateTime? selectedDate;

  final List<String> tabs = [
    "All Orders",
    "Pending",
    "Shipped",
    "Delivered",
  ];

  final List<Map<String, dynamic>> orders = [
    {
      "id": "#HSF12456",
      "name": "Priya Sharma",
      "date": "12 Apr 2026",
      "time": "11:36 am",
      "items": "1 Item",
      "price": "₹1499",
      "status": "Delivered",
      "image": "assets/images/girl1.png",
    },
    {
      "id": "#HSF12456",
      "name": "Priya Sharma",
      "date": "12 Apr 2026",
      "time": "11:36 am",
      "items": "1 Item",
      "price": "₹1499",
      "status": "Processing",
      "image": "assets/images/girl2.png",
    },
    {
      "id": "#HSF12456",
      "name": "Priya Sharma",
      "date": "12 Apr 2026",
      "time": "11:36 am",
      "items": "1 Item",
      "price": "₹1499",
      "status": "Cancelled",
      "image": "assets/images/girl3.png",
    },
    {
      "id": "#HSF12456",
      "name": "Priya Sharma",
      "date": "12 Apr 2026",
      "time": "11:36 am",
      "items": "1 Item",
      "price": "₹1499",
      "status": "Delivered",
      "image": "assets/images/girl4.png",
    },
  ];

  List<Map<String, dynamic>> get filteredOrders {
    String search = searchController.text.toLowerCase();

    return orders.where((order) {
      bool matchesTab;

      if (selectedTab == 0) {
        matchesTab = true;
      } else if (selectedTab == 1) {
        matchesTab = order["status"] == "Processing";
      } else if (selectedTab == 2) {
        matchesTab = order["status"] == "Shipped";
      } else if (selectedTab == 3) {
        matchesTab = order["status"] == "Delivered";
      } else {
        matchesTab = order["status"] == "Cancelled";
      }

      bool matchesSearch =
          order["id"].toString().toLowerCase().contains(search) ||
              order["name"].toString().toLowerCase().contains(search);

      return matchesTab && matchesSearch;
    }).toList();
  }

  int getTabCount(int index) {
    if (index == 0) return orders.length;

    if (index == 1) {
      return orders.where((e) => e["status"] == "Processing").length;
    }

    if (index == 2) {
      return orders.where((e) => e["status"] == "Shipped").length;
    }

    return orders.where((e) => e["status"] == "Delivered").length;
  }

  @override
  void dispose() {
    searchController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    dateRangeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: const Color(0xFF333333),
            size: s(25),
          ),
        ),
        title: Text(
          "Sales",
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF333333),
          ),
        ),
      ),

      body: Column(
        children: [
          SizedBox(height: v(15)),

          // ORDER TABS
          SizedBox(
            height: v(51),
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: s(15)),
              scrollDirection: Axis.horizontal,
              itemCount: tabs.length,
              separatorBuilder: (context, index) =>
                  SizedBox(width: s(10)),

              itemBuilder: (context, index) {
                bool isSelected = selectedTab == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTab = index;
                      selectedFilter = tabs[index];
                    });
                  },

                  child: Container(
                    width: s(86),
                    height: v(52),
                    padding: EdgeInsets.symmetric(
                      horizontal: s(5),
                      vertical: v(5),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(s(10)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: s(7),
                          offset: Offset(0, v(3)),
                        ),
                      ],
                    ),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          tabs[index],
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: s(14),
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        Text(
                          getTabCount(index).toString(),
                          style: TextStyle(
                            fontSize: s(14),
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: v(20)),

          // SEARCH AND FILTER
          Padding(
            padding: EdgeInsets.symmetric(horizontal: s(14)),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: v(45),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(10)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: s(7),
                          offset: Offset(0, v(3)),
                        ),
                      ],
                    ),

                    child: Row(
                      children: [
                        SizedBox(width: s(10)),

                        Icon(
                          Icons.search,
                          color: const Color(0xFFFF6D00),
                          size: s(25),
                        ),

                        SizedBox(width: s(10)),

                        Expanded(
                          child: TextField(
                            controller: searchController,
                            onChanged: (value) {
                              setState(() {});
                            },
                            style: TextStyle(fontSize: s(14)),
                            decoration: InputDecoration(
                              hintText: "Search by product ...",
                              hintStyle: TextStyle(
                                fontSize: s(14),
                                color: const Color(0xFF999999),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),

                        Container(
                          height: v(22),
                          width: s(1),
                          color: const Color(0xFFE5E5E5),
                        ),

                        SizedBox(width: s(10)),

                        Icon(
                          Icons.mic_none,
                          color: const Color(0xFFFF6D00),
                          size: s(25),
                        ),

                        SizedBox(width: s(10)),
                      ],
                    ),
                  ),
                ),

                SizedBox(width: s(15)),

                GestureDetector(
                  onTap: showFilter,
                  child: Container(
                    height: v(45),
                    padding: EdgeInsets.symmetric(horizontal: s(14)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E9EF),
                      borderRadius: BorderRadius.circular(s(10)),
                      border: Border.all(
                        color: const Color(0xFFD7D7DD),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "Filter",
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: v(25)),

          // ORDERS LIST
          Expanded(
            child: filteredOrders.isEmpty
                ? Center(
              child: Text(
                "No orders found",
                style: TextStyle(
                  fontSize: s(15),
                  color: Colors.grey,
                ),
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.fromLTRB(
                s(14),
                0,
                s(14),
                v(15),
              ),
              itemCount: filteredOrders.length,
              itemBuilder: (context, index) {
                return orderCard(filteredOrders[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ORDER CARD
  Widget orderCard(Map<String, dynamic> order) {
    String status = order["status"];
    Color statusColor;
    if (status == "Delivered") {
      statusColor = Colors.green;
    } else if (status == "Processing") {
      statusColor = const Color(0xFFFF8500);
    } else if (status == "Cancelled") {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.blue;
    }
    return InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const OrderDetailsScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(s(10)),
        child: Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PRODUCT IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(s(10)),
            child: Image.asset(
              order["image"],
              height: v(90),
              width: s(79),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: v(78),
                  width: s(90),
                  color: const Color(0xFFEAEAEA),
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                    size: s(25),
                  ),
                );
              },
            ),
          ),

          SizedBox(width: s(10)),

          // ORDER DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order["id"],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: v(5)),

                Text(
                  order["name"],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(14),
                    color: const Color(0xFF666666),
                  ),
                ),

                SizedBox(height: v(5)),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        order["date"],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: s(14),
                          color: const Color(0xFF666666),
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(4)),
                      child: Icon(
                        Icons.circle,
                        size: s(6),
                        color: Colors.grey,
                      ),
                    ),

                    Flexible(
                      child: Text(
                        order["time"],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: s(14),
                          color: const Color(0xFF666666),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: v(5)),

                Text(
                  order["items"],
                  style: TextStyle(
                    fontSize: s(12),
                    color: const Color(0xFF888888),
                  ),
                ),
              ],
            ),
          ),

          // STATUS AND PRICE
          SizedBox(
            width: s(78),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: s(6),
                    vertical: v(3),
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: statusColor,
                      width: s(0.8),
                    ),
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                  child: Text(
                    status,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: s(12),
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                SizedBox(height: v(15)),

                Text(
                  order["price"],
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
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
