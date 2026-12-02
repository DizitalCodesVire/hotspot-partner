import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../user_provider.dart';
import 'managemenu.dart';
import 'login.dart';
// ============================================================
// 1. COLORS + DESIGN WIDTH
// ============================================================
const Color kDashOrange = Color(0xFFFF5A00);
const Color kDashOrangeLight = Color(0xFFFF8A1F);
const Color kDashYellow = Color(0xFFFFD21F);
const Color kDashText = Color(0xFF17182B);
const Color kDashGreen = Color(0xFF1FA84F);
const Color kDashPeach = Color(0xFFFDEFE2);
const Color kNavText = Color(0xFF0B0E26);
// Image 738px width pe bani hai. Sab size isi ke hisaab se hain.
// Poora UI chhota/bada karna ho to sirf ye number badlo.
const double kDesignWidth = 738;

// Pizza Hub card orange header ke upar kitna chadha hua dikhe.
// Kam karoge to gradient zyada dikhega, zyada karoge to card ke peeche chhup jayega.
const double kCardOverlap = 30;

// ============================================================
// 2. DASHBOARD SCREEN
// ============================================================
class EatDashboardScreen extends StatefulWidget {
  const EatDashboardScreen({super.key});

  @override
  State<EatDashboardScreen> createState() => _EatDashboardScreenState();
}

class _EatDashboardScreenState extends State<EatDashboardScreen> {
  int currentTab = 0; // 0 = Dashboard

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double s = size.width / kDesignWidth; // scale

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        extendBody: true,
        drawer: _buildDrawer(size),
        bottomNavigationBar: _buildBottomNav(s),
        body: _buildBody(s),
      ),
    );
  }

  // ----------------------------------------------------------
  // Poora scroll hone wala page: upar se neeche order mein
  // ----------------------------------------------------------
  Widget _buildBody(double s) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: 162 * s),
      child: Column(
        children: [
          _buildTopSection(s), // sirf orange header

          // Pizza Hub card: ab alag section hai (header se bahar).
          // Overlap kCardOverlap se control hota hai (upar top me likha hai).
          SizedBox(
            height: (145 - kCardOverlap + 11) * s, // card height - overlap + neeche ka gap
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -kCardOverlap * s,
                  left: 2 * s,
                  right: 2 * s,
                  child: _buildRestaurantCard(s, 155 * s),
                ),
              ],
            ),
          ),

          // Stats (4 cards)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 25 * s),
            child: _buildStatsRow(s),
          ),
          SizedBox(height: 25 * s),

          // Banner (thoda wide hai, isliye padding 14)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 25 * s),
            child: _buildBanner(s),
          ),
          SizedBox(height: 25 * s),

          // Live orders + order card + quick grid + trend/top selling
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 25 * s),
            child: Column(
              children: [
                _buildLiveOrdersTitle(s),
                SizedBox(height: 25 * s),
                _buildOrderCard(s),
                SizedBox(height: 25 * s),
                _buildQuickGrid(s),
                SizedBox(height: 25 * s),
                _buildTrendAndTop(s),
                SizedBox(height: 25 * s),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 3. IMAGE HELPER (image na mile to grey icon dikhega)
  // ============================================================
  Widget _img(String name, double w, double h, {BoxFit fit = BoxFit.contain}) {
    return Image.asset(
      'assets/images2/$name.png',
      width: w,
      height: h,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: w,
          height: h,
          child: const Icon(Icons.image_outlined, color: Colors.grey),
        );
      },
    );
  }

  // ============================================================
  // 4. TOP SECTION (orange header + restaurant card)
  // ============================================================
  Widget _buildTopSection(double s) {
    final double topPad = MediaQuery.of(context).padding.top;
    final double cardTop = topPad + 117 * s; // header ka hissa card ke peeche tak

    return SizedBox(
      height: cardTop + kCardOverlap * s, // header ki height
      child: Stack(
        children: [
          // ---------- Orange background ----------
          Container(
            height: cardTop + kCardOverlap * s,
            width: double.infinity,
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(
              // Header: image wala orange (left se right)
              gradient: LinearGradient(
                colors: [Color(0xFFFF5A00), Color(0xFFFF7A00)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Stack(
              children: [
                // halke gol shapes (decoration)
                Positioned(
                  top: -110 * s,
                  left: -60 * s,
                  child: Container(
                    width: 300 * s,
                    height: 230 * s,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(150 * s),
                    ),
                  ),
                ),
                Positioned(
                  top: -100 * s,
                  right: -70 * s,
                  child: Container(
                    width: 300 * s,
                    height: 220 * s,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB000).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(150 * s),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---------- Menu + Title + Bell + Store ----------
          Positioned(
            top: topPad + 23 * s,
            left: 30 * s,
            right: 30 * s,
            child: Row(
              children: [
                // Menu icon (drawer kholta hai)
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Icon(Icons.menu, color: Colors.white, size: 52 * s),
                  ),
                ),

                Expanded(child: _buildTitle(s)),

                // Bell + red badge
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(Icons.notifications_none,
                        color: Colors.white, size: 52 * s),
                    Positioned(
                      right: -4 * s,
                      top: -2 * s,
                      child: Container(
                        width: 28 * s,
                        height: 28 * s,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20 * s,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(width: 15 * s),

                // Store icon (white circle)
                Container(
                  width: 55 * s,
                  height: 55 * s,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.storefront, color: kDashOrange, size: 40 * s),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // "Hotspot Eats" + "— Partner —"
  Widget _buildTitle(double s) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 50 * s,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.0,
              ),
              children: [
                const TextSpan(text: 'H'),
                WidgetSpan(
                  alignment: PlaceholderAlignment.bottom,
                  child: Icon(Icons.location_on, size: 44 * s, color: Colors.white),
                ),
                const TextSpan(text: 'tspot '),
                const TextSpan(
                  text: 'Eats',
                  style: TextStyle(color: kDashYellow),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 5 * s),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 82 * s, height: 1.5 * s, color: Colors.white),
            SizedBox(width: 10 * s),
            Text(
              'Partner',
              style: TextStyle(
                fontSize: 28 * s,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.0,
              ),
            ),
            SizedBox(width: 10 * s),
            Container(width: 85 * s, height: 1.5 * s, color: Colors.white),
          ],
        ),
      ],
    );
  }

  Widget _buildRestaurantCard(double s, double height) {
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 34 * s),
      decoration: BoxDecoration(
        // Pizza Hub card: upar light orange -> neeche white
        // (neeche white hone se ye 4 cards ke white background me mix ho jata hai)
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD6B0), Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(50 * s),
        // border aur shadow hata diye (card ke neeche line wahi se aa rahi thi)
      ),
      child: Row(
        children: [
          // Restaurant image (gol)
          Container(
            width: 116 * s,
            height: 116 * s,
            padding: EdgeInsets.all(2 * s),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: ClipOval(
              child: _img('restaurant_burger', 112 * s, 112 * s,
                  fit: BoxFit.cover),
            ),
          ),
          SizedBox(width: 24 * s),

          // Naam, ID, location
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Pizza Hub',
                      style: TextStyle(
                        fontSize: 33 * s,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF11152D),
                      ),
                    ),
                    SizedBox(width: 14 * s),
                    // Open badge
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 9 * s, vertical: 3 * s),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F8E5),
                        borderRadius: BorderRadius.circular(20 * s),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle,
                              color: const Color(0xFF00A83B), size: 24 * s),
                          SizedBox(width: 4 * s),
                          Text(
                            'Open',
                            style: TextStyle(
                              fontSize: 20 * s,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF009B36),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1 * s),
                Text(
                  'Restaurant ID: HSE24876',
                  style: TextStyle(
                    fontSize: 21 * s,
                    color: const Color(0xFF4A4E69),
                  ),
                ),
                SizedBox(height: 1 * s),
                Row(
                  children: [
                    Icon(Icons.location_on,
                        color: const Color(0xFF11152D), size: 25 * s),
                    SizedBox(width: 4 * s),
                    Text(
                      'Gorakhpur, UP',
                      style: TextStyle(
                        fontSize: 21 * s,
                        color: const Color(0xFF11152D),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Icon(Icons.chevron_right, size: 55 * s, color: const Color(0xFF11152D)),
        ],
      ),
    );
  }

  // ============================================================
  // 5. STATS ROW (4 cards)
  // ============================================================
  Widget _buildStatsRow(double s) {
    return Row(
      children: [
        _statCard(s, const Color(0xFFFFF1E5), 'ic_total_orders',
            'Total Orders', '248', '+12%'),
        SizedBox(width: 10 * s),
        _statCard(s, const Color(0xFFEAF8EE), 'ic_earnings_today',
            "Today's Earning", '₹18,750', '+15%'),
        SizedBox(width: 10 * s),
        _statCard(s, const Color(0xFFF4EEFF), 'ic_this_week', 'This Week',
            '₹1,25,430', '+18%'),
        SizedBox(width: 10 * s),
        _statCard(s, const Color(0xFFEAF4FF), 'ic_rating', 'Rating', '4.6 ★',
            '(1.2k reviews)',
            isRating: true),
      ],
    );
  }

  Widget _statCard(
      double s,
      Color bg,
      String icon,
      String label,
      String value,
      String bottom, {
        bool isRating = false,
      }) {
    return Expanded(
      child: Container(
        height: 170 * s,
        padding: EdgeInsets.symmetric(horizontal: 4 * s, vertical: 12 * s),
        decoration: _cardDecoration(s, color: bg, radius: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _img(icon, 46 * s, 46 * s),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 18 * s,
                  color: kDashText,
                ),
              ),
            ),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 28 * s,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF11152D),
                ),
              ),
            ),

            // Neeche ka chhota text (rating me grey, baaki me green + arrow)
            isRating
                ? Text(
              bottom,
              style: TextStyle(fontSize: 16 * s, color: kDashText),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_upward, size: 21 * s, color: kDashGreen),
                const SizedBox(width: 2,),
                Text(
                  bottom,
                  style: TextStyle(
                    fontSize: 18 * s,
                    fontWeight: FontWeight.w500,
                    color: kDashGreen,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 6. BANNER (Grow Your Business)
  // ============================================================

  Widget _buildBanner(double s) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22 * s),
      child: SizedBox(
        height: 240 * s,
        width: double.infinity,
        child: Stack(
          children: [
            // ---------- BACKGROUND IMAGE ----------
            // Poore banner me image failegi.
            // alignment: centerRight => pizza hamesha pura dikhega
            Positioned.fill(
              child: Image.asset(
                'assets/images2/pizzabanner.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              ),
            ),

            // ---------- LEFT SIDE TEXT (image ke upar) ----------
            Positioned(
              left: 30 * s,
              top: 24 * s,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grow Your Business',
                    style: TextStyle(
                      fontSize: 30 * s,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),

                  Text(
                    'with Hotspot Eats',
                    style: TextStyle(
                      fontSize: 30 * s,
                      fontWeight: FontWeight.w800,
                      color: kDashYellow,
                      height: 1.05,
                    ),
                  ),

                  SizedBox(height: 10 * s),

                  Text(
                    'Reach more customers & get more orders!',
                    style: TextStyle(
                      fontSize: 17 * s,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 14 * s),

                  // ---------- VIEW GROWTH TIPS BUTTON ----------
                  Container(
                    height: 49 * s,
                    padding: EdgeInsets.symmetric(horizontal: 20 * s),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30 * s),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Growth Tips',
                          style: TextStyle(
                            fontSize: 19 * s,
                            fontWeight: FontWeight.w700,
                            color: kDashOrange,
                          ),
                        ),
                        SizedBox(width: 8 * s),
                        Icon(
                          Icons.arrow_forward,
                          color: kDashOrange,
                          size: 22 * s,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------- SLIDER DOTS ----------
            Positioned(
              bottom: 8 * s,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _dot(s, true),
                  _dot(s, false),
                  _dot(s, false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _dot(double s, bool active) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5 * s),
      width: 12 * s,
      height: 12 * s,
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white54,
        shape: BoxShape.circle,
      ),
    );
  }

  // ============================================================
  // 7. LIVE ORDERS (title + card)
  // ============================================================
  Widget _buildLiveOrdersTitle(double s) {
    return Row(
      children: [
        SizedBox(width: 8 * s),
        _img('ic_live_orders', 40 * s, 40 * s),
        SizedBox(width: 12 * s),
        Text(
          'Live Orders',
          style: TextStyle(
            fontSize: 24 * s,
            fontWeight: FontWeight.w700,
            color: kDashText,
          ),
        ),
        const Spacer(),
        Text(
          'View All',
          style: TextStyle(
            fontSize: 20 * s,
            fontWeight: FontWeight.w700,
            color: kDashOrange,
          ),
        ),
        SizedBox(width: 7 * s),
        Icon(Icons.arrow_forward, color: kDashOrange, size: 23 * s),
        SizedBox(width: 8 * s),
      ],
    );
  }

  Widget _buildOrderCard(double s) {
    return Container(
      height: 130 * s,
      padding: EdgeInsets.symmetric(horizontal: 18 * s),
      decoration: _cardDecoration(s, color: kDashPeach, radius: 18),
      child: Row(
        children: [
          // Scooter image
          _img('scooter', 140 * s, 100 * s, fit: BoxFit.contain),
          SizedBox(width: 20 * s),

          // Order details
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                  EdgeInsets.symmetric(horizontal: 9 * s, vertical: 3 * s),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE3CC),
                    borderRadius: BorderRadius.circular(6 * s),
                  ),
                  child: Text(
                    'Order #HE24876',
                    style: TextStyle(fontSize: 16 * s, color: kDashOrange),
                  ),
                ),
                SizedBox(height: 4 * s),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Preparing Your Order',
                    style: TextStyle(
                      fontSize: 24 * s,
                      fontWeight: FontWeight.w700,
                      color: kDashText,
                    ),
                  ),
                ),
                SizedBox(height: 3 * s),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 25 * s, color: kDashText),
                    SizedBox(width: 6 * s),
                    Text('ETA: 12 mins',
                        style: TextStyle(fontSize: 20 * s, color: kDashText)),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 18 * s),
          // Beech ki line
          Container(width: 1 * s, height: 100 * s, color: Colors.black12),

          // Price
          SizedBox(
            width: 130 * s,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '₹349',
                  style: TextStyle(
                    fontSize: 33 * s,
                    fontWeight: FontWeight.w800,
                    color: kDashText,
                  ),
                ),
                Text('2 items',
                    style: TextStyle(fontSize: 20 * s, color: kDashText)),
              ],
            ),
          ),

          // View button
          SizedBox(
            width: 96 * s,
            height: 64 * s,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: kDashOrange,
                foregroundColor: Colors.white,
                elevation: 2,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20 * s),
                ),
              ),
              child: Text(
                'View',
                style: TextStyle(fontSize: 25 * s, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 8. QUICK GRID (4 + 4)
  // ============================================================
  Widget _buildQuickGrid(double s) {
    return Column(
      children: [
        Row(
          children: [
            _quickTile(s, 'ic_manage_menu', 'Manage Menu'),
            SizedBox(width: 10 * s),
            _quickTile(s, 'ic_orders', 'Orders'),
            SizedBox(width: 10 * s),
            _quickTile(s, 'ic_offer', 'Offer & Discount'),
            SizedBox(width: 10 * s),
            _quickTile(s, 'ic_earnings', 'Earnings'),
          ],
        ),
        SizedBox(height: 13 * s),
        Row(
          children: [
            _quickTile(s, 'ic_inventory', 'Inventory'),
            SizedBox(width: 10 * s),
            _quickTile(s, 'ic_settings', 'Restaurant\nSettings'),
            SizedBox(width: 10 * s),
            _quickTile(s, 'ic_support', 'Support'),
            SizedBox(width: 10 * s),
            _quickTile(s, 'ic_analytics', 'Analytics'),
          ],
        ),
      ],
    );
  }

  Widget _quickTile(double s, String icon, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (label == 'Manage Menu') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageMenuScreen()),
            );
          }
        },
        child: Container(
          height: 135 * s,
          padding: EdgeInsets.symmetric(horizontal: 4 * s),
          decoration: _cardDecoration(s, color: Colors.grey.shade100  , radius: 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _img(icon, 55 * s, 55 * s),
              SizedBox(height: 5 * s),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 21 * s, color: kDashText, height: 1.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 9. ORDER TREND + TOP SELLING ITEMS
  // ============================================================
  Widget _buildTrendAndTop(double s) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildTrendCard(s)),
        SizedBox(width: 10 * s),
        Expanded(child: _buildTopSellingCard(s)),
      ],
    );
  }

  // ---------- ORDER TREND (bar chart) ----------
  Widget _buildTrendCard(double s) {
    final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final List<double> heights = [32, 42, 50, 58, 64, 80, 64];

    return Container(
      height: 220 * s,
      padding: EdgeInsets.fromLTRB(18 * s, 15 * s, 18 * s, 15 * s),
      decoration: _cardDecoration(s, color: kDashPeach, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              _img('ic_trend', 45 * s, 45 * s),
              SizedBox(width: 6 * s),
              Text(
                'Order Trend',
                style: TextStyle(
                  fontSize: 22 * s,
                  fontWeight: FontWeight.w700,
                  color: kDashText,
                ),
              ),
              const Spacer(),
              Icon(Icons.chevron_right, size: 35 * s, color: kDashText),
            ],
          ),
          SizedBox(height: 9 * s),
          const Spacer(),

          // Bars
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(days.length, (i) {
              final bool isSat = days[i] == 'Sat';
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        width: 28 * s,
                        height: heights[i] * s,
                        decoration: BoxDecoration(
                          color: isSat ? kDashOrange : const Color(0xFFFFB347),
                          borderRadius: BorderRadius.circular(5 * s),
                        ),
                      ),
                      // Sat ke upar "248" tag
                      if (isSat)
                        Positioned(
                          top: -35 * s,
                          left: -14 * s,
                          right: -14 * s,
                          child: Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8 * s, vertical: 2 * s),
                              decoration: BoxDecoration(
                                color: kDashOrange,
                                borderRadius: BorderRadius.circular(6 * s),
                              ),
                              child: Text(
                                '248',
                                style: TextStyle(
                                    fontSize: 16 * s, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 5 * s),
                  Text(days[i],
                      style: TextStyle(fontSize: 16 * s, color: kDashText)),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---------- TOP SELLING ITEMS ----------
  Widget _buildTopSellingCard(double s) {
    return Container(
      height: 220 * s,
      padding: EdgeInsets.fromLTRB(18 * s, 15 * s, 18 * s, 15 * s),
      decoration: _cardDecoration(s, color: Colors.white, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(5 * s),
                decoration: const BoxDecoration(
                  color: kDashGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.star, color: Colors.white, size: 24 * s),
              ),
              SizedBox(width: 10 * s),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Top Selling Items',
                    style: TextStyle(
                      fontSize: 22 * s,
                      fontWeight: FontWeight.w700,
                      color: kDashText,
                    ),
                  ),
                ),
              ),
              Icon(Icons.chevron_right, size: 35 * s, color: kDashText),
            ],
          ),
          const Spacer(),
          _topItem(s, 'top_margherita', 'Margherita Pizza', '324 Orders'),
          SizedBox(height: 8 * s),
          _topItem(s, 'top_burger', 'Classic Burger', '210 Orders'),
        ],
      ),
    );
  }

  Widget _topItem(double s, String image, String name, String orders) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10 * s),
          child: _img(image, 100 * s, 62 * s, fit: BoxFit.contain),
        ),
        SizedBox(width: 24 * s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(name,
                    style: TextStyle(fontSize: 21 * s, color: kDashText)),
              ),
              SizedBox(height: 2 * s),
              Text(
                orders,
                style: TextStyle(
                  fontSize: 20 * s,
                  fontWeight: FontWeight.w700,
                  color: kDashOrange,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 10. BOTTOM NAVIGATION
  // ============================================================
  Widget _buildBottomNav(double s) {
    return SizedBox(
      height: 170 * s,
      child: Stack(
        children: [
          // White bar (beech me ubhaar + shadow)
          Positioned.fill(
            child: CustomPaint(painter: _NavBarPainter(s)),
          ),

          // Chaar tabs
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _navItem(s, 0, 'nav_dashboard', 'Dashboard'),
                _navItem(s, 1, 'nav_orders', 'Orders'),
                const Expanded(child: SizedBox()),
                _navItem(s, 3, 'nav_menu', 'Menu'),
                _navItem(s, 4, 'nav_profile', 'Profile'),
              ],
            ),
          ),

          // Go Online
          Positioned(
            top: 14 * s,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: () {},
              child: Column(
                children: [
                  Container(
                    width: 78 * s,
                    height: 78 * s,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF7A0A), Color(0xFFFF6600)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x4DFF6A00),
                          blurRadius: 14 * s,
                          offset: Offset(0, 4 * s),
                        ),
                      ],
                    ),
                    // Plus: do moti rounded patti
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 36 * s,
                          height: 7.5 * s,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4 * s),
                          ),
                        ),
                        Container(
                          width: 7.5 * s,
                          height: 36 * s,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4 * s),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8 * s),
                  Text(
                    'Go Online',
                    style: TextStyle(
                      fontSize: 21 * s,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: kNavText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(double s, int index, String icon, String label) {
    final bool isActive = currentTab == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => currentTab = index),
        child: SizedBox(
          height: 150 * s,
          child: Column(
            children: [
              SizedBox(height: 43.5 * s),
              _img(icon, 45 * s, 45 * s),
              SizedBox(height: (isActive ? 5 : 8.6) * s),
              Text(
                label,
                style: TextStyle(
                  fontSize: 21 * s,
                  height: 1.2,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? kDashOrange : kNavText,
                ),
              ),
              if (isActive) ...[
                SizedBox(height: 5.6 * s),
                Container(
                  width: 103 * s,
                  height: 4 * s,
                  decoration: BoxDecoration(
                    color: kDashOrange,
                    borderRadius: BorderRadius.circular(2 * s),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 11. DRAWER (naya design) - design 162px width pe bana hai
  // ============================================================
  Widget _buildDrawer(Size size) {
    final double dw = size.width * 0.78; // drawer ki width (screen ka 90%)
    final double d = dw / 162; // drawer ka scale
    const Color orange = Color(0xFFED8023);

    return Drawer(
      width: dw,
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      child: ClipRRect(
        // neeche right corner gol
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(15 * d)),
        child: Container(
          color: Colors.white,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ---------- 1. ORANGE PART (upar se curve wala) ----------
              Positioned(
                top: 91 * d,
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipPath(
                  clipper: _DrawerOrangeClipper(d),
                  child: Container(
                    color: orange,
                    child: Column(
                      children: [
                        SizedBox(height: 47 * d),
                        _menuItem(d, Icons.person, 'My Profile'),
                        _menuItem(d, Icons.shopping_bag, 'Your Orders'),
                        _menuItem(d, Icons.credit_card, 'Payment'),
                        _menuItem(d, Icons.account_balance_wallet, 'My Wallet'),
                        _menuItem(d, Icons.call, 'Emergency Contact'),
                        _menuItem(d, Icons.group, 'Invite Friends'),
                        _menuItem(d, Icons.notifications, 'Notifications'),
                        _menuItem(d, Icons.headset_mic, 'Support'),
                        _menuItem(d, Icons.logout, 'Logout',
                            onTap: _handleLogout),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------- 2. PROFILE (photo + naam + number + gear) ----------
              Positioned(
                top: 30 * d,
                left: 8 * d,
                right: 11 * d,
                child: Row(
                  children: [
                    // Gol photo (white border + ubhra hua shadow)
                    Container(
                      width: 28 * d,
                      height: 28 * d,
                      padding: EdgeInsets.all(1.5 * d), // white border ki motai
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white, // ye white border banata hai
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 5 * d, // shadow kitna phailega
                            spreadRadius: 0.5 * d,
                            offset: Offset(0, 2 * d), // shadow neeche ki taraf
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _img('user_avatar', 25 * d, 25 * d,
                            fit: BoxFit.cover),
                      ),
                    ),
                    SizedBox(width: 7 * d),

                    // Naam + number
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'User Name',
                            style: TextStyle(
                              fontSize: 8.5 * d,
                              fontWeight: FontWeight.w700,
                              color: kDashText,
                            ),
                          ),
                          SizedBox(height: 2 * d),
                          Text(
                            '9876543210',
                            style: TextStyle(
                              fontSize: 7.5 * d,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Gear icon
                    Icon(
                      Icons.settings_outlined,
                      size: 12 * d,
                      color: Colors.grey.shade700,
                    ),
                  ],
                ),
              ),

              // ---------- 3. HALKI LINE ----------
              Positioned(
                top: 65 * d,
                left: 8 * d,
                right: 8 * d,
                child: Container(height: 1, color: Colors.grey.shade200),
              ),

              // ---------- 4. WALLET BALANCE ----------
              Positioned(
                top: 73 * d,
                left: 8 * d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹ 500.00',
                      style: TextStyle(
                        fontSize: 9 * d,
                        fontWeight: FontWeight.w500,
                        color: kDashText,
                      ),
                    ),
                    SizedBox(height: 2 * d),
                    Text(
                      'Your wallet balance',
                      style: TextStyle(
                        fontSize: 7.5 * d,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // Orange part ki ek row (white icon + white text)
  // ----------------------------------------------------------
  Widget _menuItem(double d, IconData icon, String title,
      {VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () {},
      child: SizedBox(
        height: 22.3 * d,
        child: Row(
          children: [
            SizedBox(width: 16 * d),
            SizedBox(
              width: 14 * d,
              child: Icon(icon, size: 9.5 * d, color: Colors.white),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 8.5 * d,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // Logout (pehle wala hi logic, bas alag function me rakha hai)
  // ----------------------------------------------------------
  Future<void> _handleLogout() async {
    final userProvider = context.read<UserProvider>();

    if (userProvider.isLogoutLoading) return;

    final success = await userProvider.logoutUser();

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userProvider.logoutErrorMessage ?? 'Logout failed'),
        ),
      );
    }
  }

  // ============================================================
  // 12. CARD DECORATION (border + halka shadow - sab cards me same)
  // ============================================================
  BoxDecoration _cardDecoration(double s,
      {required Color color, required double radius}) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius * s),
      border: Border.all(color: const Color(0xFFECEAF0), width: 1 * s),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF222244).withValues(alpha: 0.07),
          blurRadius: 8 * s,
          offset: Offset(0, 3 * s),
        ),
      ],
    );
  }
}

// ============================================================
// BOTTOM NAV BAR ka shape (beech me ubhaar + shadow)
// ============================================================
class _NavBarPainter extends CustomPainter {
  final double s;
  _NavBarPainter(this.s);

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double top = 24 * s;

    final Path path = Path()
      ..moveTo(0, top)
      ..lineTo(cx - 72 * s, top)
      ..cubicTo(cx - 44 * s, top, cx - 40 * s, 0, cx, 0)
      ..cubicTo(cx + 40 * s, 0, cx + 44 * s, top, cx + 72 * s, top)
      ..lineTo(size.width, top)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // halka shadow
    canvas.drawPath(
      path.shift(Offset(0, -2 * s)),
      Paint()
        ..color = const Color(0x24101030)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * s),
    );

    // white bar
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// DRAWER ke orange part ka shape (upar left curve + tirchi line + right curve)
// ============================================================
class _DrawerOrangeClipper extends CustomClipper<Path> {
  final double d;
  _DrawerOrangeClipper(this.d);

  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path path = Path();

    // Left side se start (thoda neeche)
    path.moveTo(0, 72 * d);

    // Left upar ka gol curve
    path.cubicTo(0, 55 * d, 18 * d, 35 * d, 30 * d, 31 * d);

    // Tirchi line (upar ki taraf)
    path.lineTo(120 * d, 3 * d);

    // Right upar ka gol curve
    path.cubicTo(140 * d, 0, w, 6 * d, w, 28 * d);

    // Neeche ke corners band karo
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}