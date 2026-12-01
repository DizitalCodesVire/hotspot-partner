import 'package:fashion_partner/fashionPartFiles/manageProductsScreen.dart';
import 'package:fashion_partner/fashionPartFiles/newProduct1.dart';
import 'package:fashion_partner/fashionPartFiles/offerAndCampaignScreen.dart';
import 'package:fashion_partner/fashionPartFiles/orderManage.dart';
import 'package:fashion_partner/fashionPartFiles/saleScreenPage.dart';
import 'package:fashion_partner/fashionPartFiles/walletPage.dart';
import 'package:flutter/material.dart';
import 'managementInventory.dart';
import 'productRetRefPage.dart';
import 'package:flutter/services.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {

  bool isDrawerOpen = false;
  int selectedNavIndex = 0;
  int selectedDrawerIndex = 0;
  bool isSelected = false;

  final Color primaryOrange = const Color(0xFFF58220);
  final Color backgroundColor = const Color(0xFFFFF7F0);
  final Color borderColor = const Color(0xFFE6E0DA);

  // RESPONSIVE WIDTH AND HEIGHT
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double get drawerWidth =>
      (screenWidth * (300 / 411))
          .clamp(260.0, 360.0)
          .toDouble();

  double s(double value) {
    return value * (screenWidth / 411).clamp(0.82, 1.18);
  }

  double v(double value) {
    return value * (screenHeight / 890).clamp(0.80, 1.20);
  }

  double get _bottomNavigationHeight {
    return v(64) + MediaQuery.of(context).padding.bottom;
  }

  final List<Map<String, dynamic>> drawerItems = [
    {'icon': Icons.home_outlined, 'title': 'Dashboard'},
    {'icon': Icons.shopping_bag_outlined, 'title': 'Manage Orders'},
    {'icon': Icons.inventory_2_outlined, 'title': 'Manage Products'},
    {'icon': Icons.local_offer_outlined, 'title': 'Offers & Campaign'},
    {'icon': Icons.bar_chart, 'title': 'Sales Analytics'},
    {'icon': Icons.undo, 'title': 'Return & Complaints'},
    {'icon': Icons.account_balance_wallet_outlined, 'title': 'Payment & Payouts'},
    {'icon': Icons.store_outlined, 'title': 'Store Profile'},
    {'icon': Icons.headset_mic_outlined, 'title': 'Supports & Help'},
    {'icon': Icons.settings_outlined, 'title': 'Settings'},
    {'icon': Icons.logout, 'title': 'Logout'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(237, 128, 35, 0.3),
                    Color.fromRGBO(255, 255, 255, 0.3),
                  ],
                  stops: [0.0, 1.0],
                ),
              ),
            ),
          ),
          // MAIN DASHBOARD
          SafeArea(
            child: Column(
              children: [

                // HEADER
                _buildHeader(),

                const SizedBox(height: 10,),

                // SEARCH BAR
                _buildSearchBar(),

                const SizedBox(height: 10,),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 650),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            SizedBox(height: v(18)),

                            // PARTNER DASHBOARD TITLE
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: s(16)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Partner Dashboard',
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
                                      color: primaryOrange,
                                      borderRadius: BorderRadius.circular(s(20)),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: v(20)),

                            // STATISTICS CARDS
                            _buildStatistics(),

                            SizedBox(height: v(20)),

                            // MANAGE BRAND
                            _buildManageBrand(),

                            SizedBox(height: v(20)),

                            // OFFER BANNER
                            _buildOfferBanner(),

                            SizedBox(height: v(20)),

                            // REFERRAL CARDS
                            _buildReferralCards(),

                            SizedBox(height: v(25)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // BOTTOM NAVIGATION
                _buildBottomNavigation(),
              ],
            ),
          ),

          // DRAWER BACKGROUND OVERLAY
          if (isDrawerOpen)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isDrawerOpen = false;
                  });
                },
                child: Container(
                  color: Colors.black.withOpacity(0.42),
                ),
              ),
            ),

          // CUSTOM DRAWER
          AnimatedPositioned(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            left: isDrawerOpen ? 0 : -drawerWidth,
            top: 0,
            bottom: MediaQuery.of(context).padding.bottom,
            width: drawerWidth,
            child: _buildDrawer(),
          ),
        ],
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(15, 13, 15, 13),
      child: Row(
        children: [

          GestureDetector(
            onTap: () {
              setState(() {
                isDrawerOpen = true;
              });
            },
            child: Icon(
              Icons.menu,
              size: s(25),
            ),
          ),

          SizedBox(width: s(30)),

          const Text(
            'Hotspot',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(width: s(5)),

          Text(
            'Partner',
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),

          const Spacer(),

          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none,
                size: s(25),
              ),
              Positioned(
                right: 5,
                top: 2,
                child: Container(
                  height: s(6),
                  width: s(6),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SEARCH BAR
  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(15)),
      child: Container(
        height: v(50),
        padding: EdgeInsets.symmetric(horizontal: s(15)),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEADB),
          borderRadius: BorderRadius.circular(s(30)),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: primaryOrange,
              size: s(25),
            ),

            SizedBox(width: s(10)),

            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search ...',
                  hintStyle: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),

            Icon(
              Icons.qr_code_scanner,
              color: Colors.black54,
              size: s(25),
            ),
          ],
        ),
      ),
    );
  }

  // STATISTICS CARDS
  Widget _buildStatistics() {
    final List<Map<String, dynamic>> stats = [
      {
        'icon': Icons.pie_chart,
        'gradient': const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF311DB8),
            Color(0xFF10007E),
          ],
        ),
        'number': '76538',
        'title': 'Today Sale',
      },
      {
        'icon': Icons.shopping_cart,
        'gradient': const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF90CD00),
            Color(0xFF006800),
          ],
        ),
        'number': '256',
        'title': 'Total Orders',
      },
      {
        'icon': Icons.people,
        'gradient': const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFB009F),
            Color(0xFF7B0144),
          ],
        ),
        'number': '12495',
        'title': 'Customers',
      },
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(15)),
      child: Row(
        children: stats.map((item) {
          return Expanded(
          child: GestureDetector(
          onTap: () {
            if (item['title'] == 'Today Sale') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SalesScreen(),
                ),
              );
            }
          },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: s(3)),
              padding: EdgeInsets.all(s(10)),
              width: s(106),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                border: Border.all(
                  color: const Color(0xFFF0E7DF),
                  width: s(1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(s(5)),
                        decoration: BoxDecoration(
                          gradient: item['gradient'],
                          borderRadius: BorderRadius.circular(s(5)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x4D000000),
                              blurRadius: s(5),
                              offset: Offset(s(0), v(3)),
                            ),
                          ],
                        ),
                        child: Icon(
                          item['icon'],
                          color: Colors.white,
                          size: s(25),
                        ),
                      ),

                      SizedBox(width: s(10)),

                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item['number'],
                            style: TextStyle(
                              fontSize: s(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: v(8)),

                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item['title'],
                      style: TextStyle(
                        fontSize: s(13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          );
        }).toList(),
      ),
    );
  }

  // MANAGE YOUR BRAND
  Widget _buildManageBrand() {

    final List<Map<String, dynamic>> dashboardItems = [
      {
        'image': 'assets/images/add product.png',
        'title': 'Add\nProducts',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NewProductOneScreen(),
            ),
          );
        },
      },
      {
        'image': 'assets/images/manage inventory.png',
        'title': 'Manage\nInventory',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ManagementInventoryScreen(),
            ),
          );
        },
      },
      {
        'image': 'assets/images/view orders.png',
        'title': 'View\nOrders',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const OrderManageScreen(),
            ),
          );
        },
      },
      {
        'image': 'assets/images/manageProduct.png',
        'title': 'Manage\nProducts',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ManageProductsScreen(),
            ),
          );
        },
      },
      {
        'image': 'assets/images/Offers.png',
        'title': 'Offers &\nCampaign',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const OffersCampaignScreen(),
            ),
          );
        },
      },
      {
        'image': 'assets/images/cancellation.png',
        'title': 'Cancellation\n& Refunds',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProductReturnRefundPage(),
            ),
          );
        },
      },
      {
        'image': 'assets/images/reports.png',
        'title': 'Reports',
        'onTap': () {},
      },
      {
        'image': 'assets/images/support.png',
        'title': 'Support',
        'onTap': () {},
      },
      {
        'image': 'assets/images/wallet.png',
        'title': 'Wallet',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const WalletPage(),),
          );
        },
      },
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manage your Brand',
            style: TextStyle(
              fontSize: s(17),
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: v(5)),

          Container(
            width: s(50),
            height: v(3),
            decoration: BoxDecoration(
              color: primaryOrange,
              borderRadius: BorderRadius.circular(s(20)),
            ),
          ),

          SizedBox(height: v(15)),

          LayoutBuilder(
            builder: (context, constraints) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: dashboardItems.length,
                gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: s(6),
                  mainAxisSpacing: v(6),
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (context, index) {
                  final item = dashboardItems[index];

                  return GestureDetector(
                    onTap: () {
                      final action = item['onTap'];
                      if (action != null) {
                        action();
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(s(10)),
                      height: 89,
                      width: 106,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFAF6),
                        borderRadius:
                        BorderRadius.circular(s(10)),
                        border: Border.all(
                          color: const Color(0xFFFFDFC8),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            item['image'],
                            height: s(55),
                            width: s(55),
                            fit: BoxFit.contain,
                          ),

                          SizedBox(height: v(5)),

                          Flexible(
                            child: Text(
                              item['title'],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: s(13),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  // OFFER BANNER
  Widget _buildOfferBanner() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(15)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(15)),
          boxShadow: [
            BoxShadow(
              color: const Color(0x33000000),
              offset: Offset(0, v(4)),
              blurRadius: s(10),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(s(15)),
          child: Image.asset(
            'assets/images/fb807ca368a95a61ccc63c7b17456f14d3ff4b0e (1).png',
            width: double.infinity,
            height: v(89),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // REFERRAL CARDS
  Widget _buildReferralCards() {
    final List<Map<String, dynamic>> items = [
      {
        'image': 'assets/images/gift.png',
        'title': 'Refer & Earn',
        'subtitle': 'Earn Rewards',
        'width': 142.0,
      },
      {
        'image': 'assets/images/partnership.png',
        'title': 'Become a User',
        'subtitle': 'Join Hotspot',
        'width': 160.0,
      },
      {
        'image': 'assets/images/servicing.png',
        'title': 'Community',
        'subtitle': 'Community Help',
        'width': 156.0,
      },
    ];

    return SizedBox(
      height: v(70),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.of(context).size.width;

          // Responsive horizontal scaling
          final scale = (screenWidth / 411).clamp(0.85, 1.25);

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            reverse: false,
            padding: EdgeInsets.symmetric(horizontal: s(15)),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];

              final cardWidth = (item['width'] as double) * scale;

              return Container(
                width: cardWidth,
                height: v(60),
                margin: EdgeInsets.only(
                  right: s(10),
                ),
                padding: EdgeInsets.all(s(10)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(s(10)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x1A000000),
                      offset: const Offset(0, 0),
                      blurRadius: s(6),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Image.asset(
                      item['image']!,
                      width: s(40),
                      height: s(40),
                      fit: BoxFit.contain,
                    ),

                    SizedBox(width: s(5)),

                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: s(12),
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),

                          SizedBox(height: v(5)),

                          Text(
                            item['subtitle']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: s(11),
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // BOTTOM NAVIGATION
  Widget _buildBottomNavigation() {
    final List<Map<String, dynamic>> items = [
      {'icon': Icons.home_outlined, 'title': 'Home'},
      {'icon': Icons.person_outline, 'title': 'Profile'},
      {'icon': Icons.favorite_border, 'title': 'Favorite'},
      {'icon': Icons.search, 'title': 'Search'},
    ];

    return Container(
      width: double.infinity,
      height: v(64),
      padding: EdgeInsets.only(
        top: v(1),
        bottom: v(4),
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 7,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          _bottomItem(items[0], 0),
          _bottomItem(items[1], 1),

          // CENTER BUTTON
      Transform.translate(
        offset: Offset(0, -v(10)),
        child: GestureDetector(
          onTap: () {
            setState(() {
              selectedNavIndex = 2;
            });
          },
          child: Container(
            height: s(64),
            width: s(64),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 9,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.grid_view_rounded,
              color: primaryOrange,
              size: s(25),
            ),
          ),
        ),
      ),
          _bottomItem(items[2], 3),
          _bottomItem(items[3], 4),
        ],
      ),
    );
  }

  Widget _bottomItem(Map<String, dynamic> item, int index) {
    bool selected = selectedNavIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedNavIndex = index;
        });
      },
      child: SizedBox(
        width: screenWidth * 0.17,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              item['icon'] as IconData,
              size: s(25),
              color: selected ? primaryOrange : Colors.black,
            ),

            SizedBox(height: v(3)),

            Text(
              item['title'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: s(12),
                color: selected ? primaryOrange : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CUSTOM DRAWER
  Widget _buildDrawer() {
    return SizedBox(
      width: drawerWidth,
      height: double.infinity,
      child: Material(
        color: Colors.white,
        elevation: 12,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(s(30)),
          bottomRight: Radius.circular(s(30)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [

            // ORANGE PROFILE HEADER
            Container(
              width: double.infinity,
              height: v(189) + MediaQuery.of(context).padding.top,
              padding: EdgeInsets.fromLTRB(
                s(30),
                MediaQuery.of(context).padding.top + v(30),
                s(30),
                v(30),
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFED8023),
                    Color(0xFFD36100),
                    Color(0xFFFFA456),
                  ],
                  stops: [0.0166, 0.4886, 0.9909],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // HOTSPOT LOGO
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_outlined,
                        color: Colors.white,
                        size: s(30),
                      ),

                      SizedBox(width: s(10)),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hotspot',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: s(21),
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),

                          SizedBox(width: s(5)),

                          Padding(
                            padding: EdgeInsets.only(left: s(23)),
                            child: Text(
                              'Partner',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: s(16),
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Spacer(),

                  // PROFILE DETAILS
                  Row(
                    children: [
                      Container(
                        height: s(60),
                        width: s(60),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.storefront,
                          color: primaryOrange,
                          size: s(38),
                        ),
                      ),

                      SizedBox(width: s(10)),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fashion World',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: s(16),
                              ),
                            ),

                            SizedBox(height: v(5)),

                            Text(
                              'Mobile No: 1234567890',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: s(13),
                              ),
                            ),

                            SizedBox(height: v(5)),

                            Row(
                              children: [
                                Text(
                                  'Active',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: s(15),
                                  ),
                                ),

                                SizedBox(width: s(10)),

                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      isSelected = !isSelected;
                                    });
                                  },
                                  child: Container(
                                    height: v(20),
                                    width: s(37),
                                    padding: EdgeInsets.all(s(1)),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(s(20)),
                                      border: Border.all(
                                        color: isSelected ? primaryOrange : Colors.grey,
                                        width: s(1),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        AnimatedAlign(
                                          duration: const Duration(milliseconds: 200),
                                          curve: Curves.easeInOut,
                                          alignment: isSelected
                                              ? Alignment.centerRight
                                              : Alignment.centerLeft,
                                          child: Container(
                                            width: s(16),
                                            height: s(16),
                                            decoration: BoxDecoration(
                                              color: primaryOrange,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // DRAWER MENU ITEMS
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: s(10),
                  vertical: v(10),
                ),
                children: [

                  ...List.generate(drawerItems.length, (index) {
                    final item = drawerItems[index];

                    final bool selected =
                        selectedDrawerIndex == index;

                    return GestureDetector(
                      onTap: () {
                        // Close custom drawer without removing HomePageScreen
                        setState(() {
                          selectedDrawerIndex = index;
                          isDrawerOpen = false;
                        });

                        // Navigate according to selected item
                        switch (item['title']) {
                          case 'Dashboard':
                          // Only close drawer.
                          // HomePageScreen is already visible.
                            break;

                          case 'Manage Orders':
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OrderManageScreen(),
                              ),
                            );
                            break;

                          case 'Manage Products':
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ManageProductsScreen(),
                              ),
                            );
                            break;

                          case 'Offers & Campaign':
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OffersCampaignScreen(),
                              ),
                            );
                            break;

                          case 'Sales Analytics':
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SalesScreen(),
                              ),
                            );
                            break;

                          case 'Return & Complaints':
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ProductReturnRefundPage(),
                              ),
                            );
                            break;

                          case 'Payment & Payouts':
                          // Connect your payment screen here
                            break;

                          case 'Store Profile':
                          // Connect your store profile screen here
                            break;

                          case 'Supports & Help':
                          // Connect your support screen here
                            break;

                          case 'Settings':
                          // Connect your settings screen here
                            break;

                          case 'Logout':
                          // Add logout functionality here
                            break;
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: v(35),
                        margin: EdgeInsets.only(
                          bottom: v(10), // menu item ki gap set
                        ),
                        padding: EdgeInsets.only(
                          left: s(15),
                          right: s(10),
                          top: v(5),
                          bottom: v(5),
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0x1AED8023)
                              : Colors.white,

                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(s(10)),
                            bottomRight: Radius.circular(s(10)),
                          ),

                          border: selected
                              ? Border(
                            left: BorderSide(
                              color: const Color(0xFFED8023),
                              width: s(2),
                            ),
                          )
                              : null,
                        ),

                        child: Row(
                          children: [
                            Container(
                              height: s(30),
                              width: s(30),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F0F0),
                                borderRadius:
                                BorderRadius.circular(s(8)),
                              ),
                              child: Icon(
                                item['icon'] as IconData,
                                size: s(25),
                                color: selected
                                    ? const Color(0xFFED8023)
                                    : Colors.black87,
                              ),
                            ),

                            SizedBox(width: s(10)),

                            Expanded(
                              child: Text(
                                item['title'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: s(15),
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: Colors.black87,
                                ),
                              ),
                            ),

                            Icon(
                              Icons.chevron_right,
                              size: s(25),
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

// GROW YOUR BUSINESS CARD
            Padding(
              padding: EdgeInsets.fromLTRB(
                s(10),
                v(30),
                s(10),
                v(20),
              ),
              child: Container(
                height: v(53),
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: s(10),
                  vertical: 0, // Vertical padding removed
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E5),
                  borderRadius: BorderRadius.circular(s(10)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.campaign,
                      color: primaryOrange,
                      size: s(25),
                    ),

                    SizedBox(width: s(10)),

                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grow Your Business',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: primaryOrange,
                              fontSize: s(13),
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          SizedBox(height: v(2)),

                          Text(
                            'With Hotspot Partner',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: primaryOrange,
                              fontSize: s(10),
                              height: 1.0,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: EdgeInsets.fromLTRB(
                        s(10), v(4), s(7), v(4),
                      ),
                      decoration: BoxDecoration(
                        color: primaryOrange,
                        borderRadius: BorderRadius.circular(s(30)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Offers',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: s(12),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: s(3)),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                            size: s(22),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
