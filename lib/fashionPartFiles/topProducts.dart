import 'package:fashion_partner/fashionPartFiles/commissionHistory.dart';
import 'package:fashion_partner/fashionPartFiles/commissionOverview.dart';
import 'package:fashion_partner/fashionPartFiles/salesAnalytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TopProductsPage extends StatefulWidget {
  const TopProductsPage({super.key});

  @override
  State<TopProductsPage> createState() => _TopProductsPageState();
}

class _TopProductsPageState extends State<TopProductsPage> {

  int selectedTab = 2;

  late double screenWidth;
  late double screenHeight;

  double s(double value) =>
      value * (screenWidth / 360).clamp(0.85, 1.20);

  double v(double value) =>
      value * (screenHeight / 800).clamp(0.85, 1.20);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    screenWidth = media.size.width;
    screenHeight = media.size.height;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F7),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(v(56)),
          child: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            title: Row(
              children: [
                SizedBox(width: s(14)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back,
                    size: s(25),
                    color: const Color(0xFF333333),
                  ),
                ),
                SizedBox(width: s(17)),
                Text(
                  'Commissions',
                  style: TextStyle(
                    fontSize: s(16),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        ),

        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              s(15),
              v(21),
              s(15),
              v(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOP TABS
                SizedBox(
                  height: v(45),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: s(1)),
                    itemCount: 7,
                    separatorBuilder: (context, index) =>
                        SizedBox(width: s(9)),
                    itemBuilder: (context, index) {
                      final List<String> tabTitles = [
                        'Commission Overview',
                        'Commission History',
                        'Top Products',
                        'Low Stock',
                        'Out of Stock',
                        'Sales Analytics',
                        'Customer Analytics',
                      ];

                      return _buildTab(
                        tabTitles[index],
                        index,
                      );
                    },
                  ),
                ),

                SizedBox(height: v(20)),

// PRODUCTS HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Products',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: v(5)),
                        Container(
                          width: s(50),
                          height: v(3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF58220),
                            borderRadius: BorderRadius.circular(s(20)),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Total Sales',
                      style: TextStyle(
                        fontSize: s(11),
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: v(17)),

// PRODUCT LIST
                ...List.generate(6, (index) {
                  final List<Map<String, String>> products = [
                    {'name': 'Women Floral Dress',
                      'sales': '32 Sold', 'price': '₹1499',
                      'image': 'assets/images/mi (1).png'
                    },
                    {'name': 'Women Floral Dress',
                      'sales': '32 Sold',
                      'price': '₹1499',
                      'image': 'assets/images/bag1.png'
                    },
                    {'name': 'Women Floral Dress',
                      'sales': '32 Sold',
                      'price': '₹1499',
                      'image': 'assets/images/mi (4).png'
                    },
                    {'name': 'Women Floral Dress',
                      'sales': '32 Sold',
                      'price': '₹1499',
                      'image': 'assets/images/shoes.png'
                    },
                    {'name': 'Women Floral Dress',
                      'sales': '32 Sold',
                      'price': '₹1499',
                      'image': 'assets/images/girl4.png'
                    },
                    {'name': 'Women Floral Dress',
                      'sales': '32 Sold',
                      'price': '₹1499',
                      'image': 'assets/images/mi (5).png'
                    },
                  ];

                  return Container(
                    margin: EdgeInsets.only(bottom: v(12)),
                    padding: EdgeInsets.all(s(9)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(11)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: s(7),
                          offset: Offset(0, v(3)),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: s(50),
                          height: v(50),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F0EC),
                            borderRadius: BorderRadius.circular(s(8)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(s(8)),
                            child: Image.asset(
                              products[index]['image']!,
                              width: s(50),
                              height: v(50),
                              alignment: Alignment.topCenter,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                );
                              },
                            ),
                          ),
                        ),

                        SizedBox(width: s(10)),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                products[index]['name']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: s(12),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: v(3)),
                              Text(
                                products[index]['sales']!,
                                style: TextStyle(
                                  fontSize: s(12),
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: s(5)),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              products[index]['price']!,
                              style: TextStyle(
                                fontSize: s(12),
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: v(10)),
                            Row(
                              children: [
                                Transform.translate(
                                  offset: Offset(0, v(-2)),
                                  child: Text(
                                    '↑',
                                    style: TextStyle(
                                      fontSize: s(12),
                                      fontWeight: FontWeight.w700,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ),
                                SizedBox(width: s(2)),
                                Transform.translate(
                                  offset: Offset(0, -v(1)),
                                  child: Text(
                                    '12%',
                                    style: TextStyle(
                                      fontSize: s(9),
                                      fontWeight: FontWeight.w500,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                SizedBox(height: v(20)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TOP TAB
  Widget _buildTab(String title, int index) {
    final bool isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        if (index == 2) {
          setState(() {
            selectedTab = 2;
          });
          return;
        }

        Widget? page;

        switch (index) {
          case 0:
            page = const CommissionPage();
            break;

          case 1:
            page = const CommissionHistoryPage();
            break;

        // In cases ko tab uncomment karna jab respective pages
        // aur imports project mein available hon.

        // case 3:
        //   page = const LowStockPage();
        //   break;

        // case 4:
        //   page = const OutOfStockPage();
        //   break;

        case 5:
          page = const SalesAnalyticsPage();
          break;

        // case 6:
        //   page = const CustomerAnalyticsPage();
        //   break;

          default:
            return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => page!,
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: s(145),
        height: v(41),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(s(9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: s(4),
              offset: Offset(0, v(2)),
            ),
          ],
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontSize: s(11),
            fontWeight:
            isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
