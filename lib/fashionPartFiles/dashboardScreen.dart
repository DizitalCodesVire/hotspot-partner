import 'package:fashion_partner/foodpartner/dashboard.dart';
import 'package:flutter/material.dart';
import 'fashionPageScreen.dart';
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

const Color primaryOrange = Color(0xFFF58220);
const Color pageBackground = Color(0xFFFFF8F2);

class DashboardScreen extends StatefulWidget {
  final String? bearerToken;
  final String? profileId;

  const DashboardScreen({
    super.key,
    this.bearerToken,
    this.profileId,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  double s(double value) {
    final width = MediaQuery.of(context).size.width;
    return value * (width / 411).clamp(0.85, 1.25);
  }

  double v(double value) {
    final height = MediaQuery.of(context).size.height;
    return value * (height / 890).clamp(0.80, 1.20);
  }

  int selectedNavIndex = 2;
  final PageController _offerPageController = PageController(viewportFraction: 0.98);
  final PageController _rankPageController = PageController();

  final List<Map<String, dynamic>> bottomItems = [
    {'label': 'Home', 'icon': Icons.home_outlined},
    {'label': 'Order', 'icon': Icons.shopping_bag_outlined},
    {'label': '', 'icon': Icons.grid_view_rounded},
    {'label': 'Favorite', 'icon': Icons.favorite_border},
    {'label': 'Search', 'icon': Icons.search},
  ];

  final List<Map<String, dynamic>> offers = [
    {
      'icon': Icons.local_offer_outlined,
      'title': 'Enjoy Flat ₹100 OFF',
      'subtitle': 'On Your First Order Above ₹199',
    },
    {
      'icon': Icons.delivery_dining,
      'title': 'Enjoy Free Delivery',
      'subtitle': 'On Your First Order',
    },
  ];

  bool showAllServices = false;

  Widget _rankCard({
    required String title,
    required String points,
    required String message,
    required String image,
    required double progress,
    required Color backgroundColor,
    required Color borderColor,
    required Color titleColor,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: s(2)),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(s(10)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: s(62),
            height: v(62),
            child: Image.asset(
              image,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: s(12)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: titleColor,
                          fontSize: s(16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      points,
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: v(5)),
                ClipRRect(
                  borderRadius: BorderRadius.circular(s(10)),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: v(5),
                    backgroundColor: const Color(0xFFD1DDE0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF15AD78),
                    ),
                  ),
                ),
                SizedBox(height: v(5)),
                Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: s(11)),
                ),
              ],
            ),
          ),
          SizedBox(width: s(30)),
          GestureDetector(
            onTap: () {
              if (_rankPageController.hasClients) {
                final currentPage = _rankPageController.page?.round() ?? 0;
                final nextPage = (currentPage + 1) % 2;
                _rankPageController.animateToPage(
                  nextPage,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            child: Container(
              height: v(30),
              width: s(30),
              decoration: const BoxDecoration(
                color: Color(0xFF15B58A),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: s(25),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _offerPageController.dispose();
    _rankPageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<UserProvider>().fetchDashboardServices(
        tokenOverride: widget.bearerToken,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final services = userProvider.dashboardServices;
    final isServicesLoading = userProvider.isDashboardLoading;
    final servicesError = userProvider.dashboardError;
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBE0C9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.menu,
            size: s(25),
            color: const Color(0xFF333333),
          ),
          onPressed: () {},
        ),
        title: Text(
          "Hotspot Logo",
          style: TextStyle(
            color: const Color(0xFF333333),
            fontSize: s(18),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.notifications_none,
              size: s(25),
              color: const Color(0xFF333333),
            ),
          ),
          SizedBox(width: s(8)),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(s(15), 0, s(15), v(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PROMOTIONAL BANNER
              Container(
                height: v(100),
                width: double.infinity,
                margin: EdgeInsets.only(top: v(20)),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFFCA34B),
                              Color(0xFFF58220),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(s(10)),
                          child: Opacity(
                            opacity: 0.18,
                            child: Image.asset(
                              "assets/images/curvePattern.png",
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: s(8),
                      bottom: 0,
                      child: Image.asset(
                        "assets/images/shopping.png",
                        width: s(106),
                        height: v(117),
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                    // Text
                    Padding(
                      padding: EdgeInsets.only(
                        left: s(17),
                        top: v(13),
                        bottom: v(12),
                        right: s(125),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: "Welcome to ",
                              children: [
                                TextSpan(
                                  text: "HOTSPOT",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: s(14),
                              height: 1.25,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: v(3)),
                          Text(
                            "Start your Journey India's\nBiggest Brand",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: s(16),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: v(15)),

              // SERVICES GRID
              Container(
                padding: EdgeInsets.fromLTRB(s(5), v(12), s(5), v(15)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(s(10)),
                ),
                child: Column(
                  children: [
                    if (isServicesLoading)
                      const Padding(
                        padding: EdgeInsets.all(25),
                        child: CircularProgressIndicator(
                          color: primaryOrange,
                        ),
                      )
                    else if (servicesError != null)
                      Padding(
                        padding: EdgeInsets.all(s(15)),
                        child: Column(
                          children: [
                            Text(
                              servicesError,
                              style: const TextStyle(color: Colors.red),
                            ),
                            SizedBox(height: v(10)),
                            ElevatedButton(
                              onPressed: () {
                                context.read<UserProvider>().fetchDashboardServices(
                                  tokenOverride: widget.bearerToken,
                                );
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    else if (services.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No services available.'),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: showAllServices
                              ? services.length
                              : (services.length < 8 ? services.length : 8),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: v(8),
                            crossAxisSpacing: s(3),
                            childAspectRatio: 0.92,
                          ),
                          itemBuilder: (context, index) {
                            final service = services[index];

                            final apiName = service['role_name']?.toString() ?? '';

                            final serviceName =
                            apiName == 'Fashoin' ? 'Fashion' : apiName;

                            final imageUrl = service['image']?.toString() ?? '';

                            return InkWell(
                              onTap: () {
                                switch (serviceName.toLowerCase()) {
                                  case 'fashion':
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => FashionPageScreen(
                                          bearerToken: widget.bearerToken,
                                          partnerId: widget.profileId?.toString(),
                                        ),
                                      ),
                                    );
                                    break;

                                  case 'eats':
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => EatDashboardScreen(),
                                      ),
                                    );
                                    break;

                                  default:
                                    Navigator.pop(context);
                                }
                              },
                              borderRadius: BorderRadius.circular(s(10)),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    height: v(55),
                                    width: s(55),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF5F5F5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: imageUrl.isNotEmpty
                                        ? Image.network(
                                      imageUrl,
                                      width: s(35),
                                      height: v(35),
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(
                                          Icons.image_not_supported_outlined,
                                          color: Colors.grey,
                                        );
                                      },
                                    )
                                        : const Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  SizedBox(height: v(5)),
                                  Text(
                                    serviceName,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: s(11),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                    SizedBox(height: v(5)),

                    // ALL SERVICES BUTTON
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(3)),
                      child: SizedBox(
                        height: v(42),
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: isServicesLoading || services.isEmpty
                              ? null
                              : () {
                            setState(() {
                              showAllServices = !showAllServices;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFF5EC),
                            foregroundColor: primaryOrange,
                            side: const BorderSide(
                              color: Color(0xFFFFD6B8),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(s(40)),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.grid_view, size: s(25)),
                              SizedBox(width: s(9)),
                              Text(
                                showAllServices ? 'Show Less' : 'All Services',
                                style: TextStyle(fontSize: s(17)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: v(15)),

              // OFFER CARDS
              SizedBox(
                height: v(72),
                width: double.infinity,
                child: PageView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: offers.length,
                  controller: _offerPageController,
                  itemBuilder: (context, index) {
                    final offer = offers[index];
                    return Padding(
                      padding: EdgeInsets.only(right: s(10)),
                      child: _offerCard(
                        icon: offer['icon'] as IconData,
                        title: offer['title'] as String,
                        subtitle: offer['subtitle'] as String,
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: v(15)),

              // GOLD RANK CARD
              SizedBox(
                height: v(100),
                child: PageView(
                  controller: _rankPageController,
                  children: [
                    _rankCard(
                      title: "GOLD RANK",
                      points: "201 Points",
                      message: "Earn 30 Points more to reach Platinum",
                      image: "assets/images/gold.png",
                      progress: 0.65,
                      backgroundColor: const Color(0xFFE5F8FA),
                      borderColor: const Color(0xFFBCE9EE),
                      titleColor: const Color(0xFFE6A300),
                    ),
                    _rankCard(
                      title: "PLATINUM RANK",
                      points: "301 Points",
                      message: "Earn 50 Points more to reach Diamond",
                      image: "assets/images/gold.png",
                      progress: 0.45,
                      backgroundColor: const Color(0xFFF0ECFF),
                      borderColor: const Color(0xFFD7CCFF),
                      titleColor: const Color(0xFF7652D6),
                    ),
                  ],
                ),
              ),

              SizedBox(height: v(12)),

              // RECHARGE / PROMOTION BANNER
              Container(
                height: v(82),
                padding: EdgeInsets.symmetric(
                  horizontal: s(9),
                  vertical: v(5),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2E7),
                  border: Border.all(
                    color: const Color(0xFFF4E1D0),
                  ),
                  borderRadius: BorderRadius.circular(s(10)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: s(200),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.centerLeft,
                        children: [
                          Positioned(
                            left: s(35),
                            bottom: v(-20),
                            child: Image.asset(
                              "assets/images/coupon.png",
                              width: s(115),
                              height: v(55),
                              fit: BoxFit.contain,
                            ),
                          ),
                          Positioned(
                            left: s(5),
                            top: 0,
                            bottom: v(-7),
                            child: Image.asset(
                              "assets/images/mobile.png",
                              width: s(80),
                              fit: BoxFit.contain,
                              alignment: Alignment.centerLeft,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Text on the right
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Recharge on Hotspot",
                              style: TextStyle(
                                fontSize: s(14),
                                color: Colors.black,
                              ),
                            ),
                          ),
                          SizedBox(height: v(3)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Get a Free Movie Ticket",
                              style: TextStyle(
                                fontSize: s(23),
                                height: 1.5,
                                letterSpacing: s(0.2),
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.italic,
                                color: const Color(0xFF151D85),
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: s(3),
                                    offset: Offset(s(1), v(2)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: v(3)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text.rich(
                              TextSpan(
                                text: "Promo Code ",
                                style: TextStyle(
                                  fontSize: s(14),
                                  color: Colors.black,
                                ),
                                children: [
                                  TextSpan(
                                    text: "HSPT123",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: v(18)),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: s(12),
              offset: Offset(0, -v(3)),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: v(64),
            child: Row(
              children: List.generate(bottomItems.length, (index) {
                final isSelected = selectedNavIndex == index;
                final isCenter = index == 2;

                return Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedNavIndex = index;
                      });
                    },
                    child: isCenter
                        ? Transform.translate(
                      offset: Offset(0, -v(12)),
                      child: Center(
                        child: Container(
                          height: v(100),
                          width: s(100),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.07),
                                blurRadius: s(16),
                                spreadRadius: s(2),
                                offset: Offset(0, v(3)),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Container(
                              height: v(36),
                              width: s(36),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                BorderRadius.circular(s(6)),
                              ),
                              child: Icon(
                                Icons.grid_view_rounded,
                                color: primaryOrange,
                                size: s(35),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                        : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          bottomItems[index]['icon'] as IconData,
                          color: isSelected
                              ? primaryOrange
                              : Colors.grey.shade700,
                          size: s(25),
                        ),
                        SizedBox(height: v(2)),
                        Text(
                          bottomItems[index]['label'] as String,
                          style: TextStyle(
                            fontSize: s(14),
                            fontWeight: FontWeight.w400,
                            color: isSelected
                                ? primaryOrange
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _offerCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: s(15),
        vertical: v(8),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8D6),
        borderRadius: BorderRadius.circular(s(10)),
      ),
      child: Row(
        children: [
          Container(
            height: v(36),
            width: s(36),
            decoration: BoxDecoration(
              color: primaryOrange,
              borderRadius: BorderRadius.circular(s(50)),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: s(21),
            ),
          ),
          SizedBox(width: s(12)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(16),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: v(4)),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(16),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
