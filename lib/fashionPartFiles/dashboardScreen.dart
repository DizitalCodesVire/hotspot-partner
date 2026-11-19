import 'package:flutter/material.dart';
import 'fashionPageScreen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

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
  int selectedNavIndex = 2;
  final PageController _offerPageController = PageController(viewportFraction: 0.98);
  final PageController _rankPageController = PageController();

  List<Map<String, dynamic>> services = [];

  bool isServicesLoading = true;
  String? servicesError;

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
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: Image.asset(
              image,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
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
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      points,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: const Color(0xFFD1DDE0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF15AD78),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 30),
          GestureDetector(
            onTap: () {
              if (_rankPageController.hasClients) {
                final currentPage = _rankPageController.page?.round() ?? 0;
                final nextPage = (currentPage + 1) % 2;_rankPageController.animateToPage(
                  nextPage,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            child: Container(
              height: 30,
              width: 30,
              decoration: const BoxDecoration(
                color: Color(0xFF15B58A),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: 25,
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
    super.dispose();
  }

  bool showAllServices = false;

  @override
  void initState() {
    super.initState();
    fetchDashboardServices();
  }

  Future<void> fetchDashboardServices() async {
    final token = widget.bearerToken?.trim();

    if (token == null || token.isEmpty) {
      setState(() {
        isServicesLoading = false;
        servicesError = 'Authentication token is missing.';
      });
      return;
    }
    try {
      final response = await http.get(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/partner-dashboard',
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      debugPrint('Dashboard API Status: ${response.statusCode}');
      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Dashboard API failed: ${response.statusCode}',
        );
      }
      debugPrint('DASHBOARD RESPONSE: ${response.body}');
      final decoded = jsonDecode(response.body);
      if (decoded is! Map ||
          decoded['success'] != true ||
          decoded['data'] is! List) {
        throw Exception('Invalid dashboard response.');
      }
      final List<Map<String, dynamic>> loadedServices =
      (decoded['data'] as List)
          .whereType<Map>()
          .map(
            (item) => Map<String, dynamic>.from(item),
      )
          .toList();

      if (!mounted) return;
      debugPrint('SERVICES LOADED: ${loadedServices.length}');
      debugPrint('FIRST IMAGE: ${loadedServices.isNotEmpty ? loadedServices.first['image'] : 'No services'}');

      setState(() {
        services = loadedServices;
        isServicesLoading = false;
        servicesError = null;
      });
    } catch (e) {
      debugPrint('Dashboard API Error: $e');

      if (!mounted) return;

      setState(() {
        isServicesLoading = false;
        servicesError = 'Unable to load services.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBE0C9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.menu,
              size: 25,
              color: Color(0xFF333333),
          ),
          onPressed: () {},
        ),
        title: const Text(
          "Hotspot Logo",
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              size: 25,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PROMOTIONAL BANNER
              Container(
                height: 100,
                width: double.infinity,
                margin: const EdgeInsets.only(top: 20),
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
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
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
                      right: 8,
                      bottom: 0,
                      child: Image.asset(
                        "assets/images/shopping.png",
                        width: 106,
                        height: 117,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                      ),
                    ),

                    // Text
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 17,
                        top: 13,
                        bottom: 12,
                        right: 125,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text.rich(
                            TextSpan(
                              text: "Welcome to ",
                              children: [
                                TextSpan(
                                  text: "HOTSPOT",
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.25,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            "Start your Journey India's\nBiggest Brand",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // SERVICES GRID
              Container(
                padding: const EdgeInsets.fromLTRB(5, 12, 5, 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: showAllServices
                          ? services.length
                          : (services.length < 8 ? services.length : 8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 3,
                        childAspectRatio: 0.92,
                      ),
                      itemBuilder: (context, index) {
                        final service = services[index];

                        // Service name API
                        final apiName = service['role_name']?.toString() ?? '';

                        final serviceName =
                        apiName == 'Fashoin' ? 'Fashion' : apiName;

                        // Service image API
                        final imageUrl = service['image']?.toString() ?? '';

                        return InkWell(
                          onTap: () {
                            if (serviceName == 'Fashion') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FashionPageScreen(
                                    bearerToken: widget.bearerToken,
                                    partnerId: widget.profileId?.toString(),
                                  ),
                                ),
                              );
                            } else {
                              debugPrint('$serviceName tapped');
                            }
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                height: 55,
                                width: 55,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF5F5F5),
                                  shape: BoxShape.circle,
                                ),
                                child: imageUrl.isNotEmpty
                                    ? Image.network(
                                  imageUrl,
                                  width: 35,
                                  height: 35,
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
                              const SizedBox(height: 5),
                              Text(
                                serviceName,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 5),

                    // ALL SERVICES BUTTON
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: SizedBox(
                        height: 42,
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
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
                              borderRadius: BorderRadius.circular(40),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.grid_view, size: 25),
                              const SizedBox(width: 9),
                              Text(
                                showAllServices ? 'Show Less' : 'All Services',
                                style: const TextStyle(fontSize: 17),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // OFFER CARDS
              SizedBox(
                height: 72,
                width: double.infinity,
                child: PageView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: offers.length,
                  controller: _offerPageController,
                  itemBuilder: (context, index) {
                    final offer = offers[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _offerCard(
                        icon: offer['icon'] as IconData,
                        title: offer['title'] as String,
                        subtitle: offer['subtitle'] as String,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 15),

              // GOLD RANK CARD
              SizedBox(
                height: 100,
                child: PageView(
                  controller: _rankPageController,
                  children: [
                    // GOLD RANK CARD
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

                    // PLATINUM RANK CARD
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

              const SizedBox(height: 12),

              // RECHARGE / PROMOTION BANNER
              Container(
                height: 82,
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2E7),
                  border: Border.all(
                    color: const Color(0xFFF4E1D0),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 200,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.centerLeft,
                        children: [
                          Positioned(
                            left: 35,
                            bottom: -20,
                            child: Image.asset(
                              "assets/images/coupon.png",
                              width: 115,
                              height: 55,
                              fit: BoxFit.contain,
                            ),
                          ),
                          Positioned(
                            left: 5,
                            top: 0,
                            bottom: -7,
                            child: Image.asset(
                              "assets/images/mobile.png",
                              width: 80,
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
                        children: const [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Recharge on Hotspot",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Get a Free Movie Ticket",
                              style: TextStyle(
                                fontSize: 23,
                                height: 1.5,
                                letterSpacing: 0.2,
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.italic,
                                color: Color(0xFF151D85),
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 3,
                                    offset: Offset(1, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text.rich(
                              TextSpan(
                                text: "Promo Code ",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                                children: [
                                  TextSpan(
                                    text: "HSPT123",
                                    style: TextStyle(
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
              const SizedBox(height: 18),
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
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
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
                      offset: const Offset(0, -12),
                      child: Center(
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.07),
                                blurRadius: 16,
                                spreadRadius: 2,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.grid_view_rounded,
                                color: primaryOrange,
                                size: 35,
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
                          size: 25,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bottomItems[index]['label'] as String,
                          style: TextStyle(
                            fontSize: 14,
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
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 8
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8D6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: primaryOrange,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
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

