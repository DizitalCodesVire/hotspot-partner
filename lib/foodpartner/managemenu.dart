
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'addproduct.dart';

// ======================================================
// COLORS
// ======================================================

const Color kOrange = Color(0xFFFF6900);
const Color kDark = Color(0xFF242424);
const Color kGrey = Color(0xFF777777);
const Color kBackground = Color(0xFFF4F4F4);
const Color kBorder = Color(0xFFECECEC);
const Color kGreen = Color(0xFF168C25);

// ======================================================
// MANAGE MENU SCREEN
// ======================================================

class ManageMenuScreen extends StatefulWidget {
  final Widget? drawer;

  const ManageMenuScreen({
    super.key,
    this.drawer,
  });

  @override
  State<ManageMenuScreen> createState() =>
      _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {

  bool isRestaurantOpen = true;

  @override
  Widget build(BuildContext context) {

    final double width = MediaQuery.of(context).size.width;
    final double s = (width / 390).clamp(0.75, 1.4);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),

      child: Scaffold(
        backgroundColor: kBackground,
        drawer: widget.drawer,

        body: SafeArea(
          child: Column(
            children: [

              // HEADER
              _buildHeader(context, s),

              // PAGE CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: 15 * s,
                  ),

                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 600,
                      ),

                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 17 * s,
                        ),

                        child: Column(
                          children: [

                            SizedBox(height: 12 * s),

                            // RESTAURANT CARD
                            _buildRestaurantCard(s),

                            SizedBox(height: 15 * s),

                            // STATS CARD
                            _buildStatsCard(s),

                            SizedBox(height: 20 * s),

                            // BANNER
                            _buildBanner(s),

                            SizedBox(height: 13 * s),

                            // QUICK MENU
                            _buildQuickGrid(context, s),

                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // BOTTOM NAVIGATION
        bottomNavigationBar: _buildBottomNavigation(
          context,
          s,
        ),
      ),
    );
  }

  // ======================================================
  // IMAGE HELPER
  // ======================================================
  Widget _image(
      String name,
      double width,
      double height, {
        BoxFit fit = BoxFit.contain,
        Alignment alignment = Alignment.center,
      }) {
    return Image.asset(
      'assets/images2/$name.png',
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,

      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: width,
          height: height,
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  // ======================================================
  // COMMON CARD DESIGN
  // ======================================================

  BoxDecoration _cardDecoration({
    double radius = 12,
    Color color = Colors.white,
  }) {
    return BoxDecoration(
      color: color,

      borderRadius: BorderRadius.circular(radius),

      border: Border.all(
        color: kBorder,
        width: 0.8,
      ),

      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 9,
          spreadRadius: 0.5,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  // ======================================================
  // HEADER
  // ======================================================

  Widget _buildHeader(
      BuildContext context,
      double s,
      ) {
    return Container(
      height: 70 * s,
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      child: Row(
        children: [

          // BACK BUTTON
          IconButton(
            onPressed: () {
              Navigator.maybePop(context);
            },

            icon: Icon(
              Icons.arrow_back,
              size: 25 * s,
              color: kDark,
            ),
          ),

          // TITLE
          Expanded(
            child: Text(
              'Manage Menu',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19 * s,
                fontWeight: FontWeight.w800,
                color: kDark,
              ),
            ),
          ),

          // OPEN / CLOSE
          Text(
            isRestaurantOpen ? 'Open' : 'Closed',

            style: TextStyle(
              fontSize: 13 * s,
              fontWeight: FontWeight.w600,
              color: kDark,
            ),
          ),

          Transform.scale(
            scale: 0.80 * s.clamp(0.9, 1.1),

            child: Switch(
              value: isRestaurantOpen,

              activeThumbColor: kOrange,
              activeTrackColor: const Color(0xFFFFDCC7),
              inactiveThumbColor: Colors.grey,
              inactiveTrackColor: Colors.grey.shade300,

              onChanged: (value) {
                setState(() {
                  isRestaurantOpen = value;
                });
              },
            ),
          ),

          // NOTIFICATION
          Padding(
            padding: EdgeInsets.only(
              right: 18 * s,
            ),

            child: Stack(
              clipBehavior: Clip.none,
              children: [

                Icon(
                  Icons.notifications,
                  size: 23 * s,
                  color: kDark,
                ),

                Positioned(
                  top: 2,
                  right: 2,

                  child: Container(
                    width: 7 * s,
                    height: 7 * s,

                    decoration: const BoxDecoration(
                      color: kOrange,
                      shape: BoxShape.circle,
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

  // ======================================================
  // RESTAURANT CARD
  // ======================================================

  Widget _buildRestaurantCard(double s) {

    return Container(
      width: double.infinity,

      padding: EdgeInsets.all(10 * s),

      decoration: _cardDecoration(radius: 12),

      child: Row(
        children: [

          // RESTAURANT IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(8 * s),

            child: Align(
              alignment: Alignment.topCenter,
              child: _image(
                'pizzashop',
                82 * s,
                75 * s,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),

          SizedBox(width: 12 * s),

          // RESTAURANT DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // NAME
                Text(
                  'Shahi Dastarkhwan Point',

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize: 16 * s,
                    fontWeight: FontWeight.w700,
                    color: kDark,
                  ),
                ),

                SizedBox(height: 5 * s),

                // RATING
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6 * s,
                    vertical: 2 * s,
                  ),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(5 * s),
                  ),

                  child: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [

                      Icon(
                        Icons.star,
                        size: 13 * s,
                        color: kGreen,
                      ),

                      SizedBox(width: 3 * s),

                      Text(
                        '4.5',

                        style: TextStyle(
                          fontSize: 12 * s,
                          color: kGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 4 * s),

                // LOCATION
                Text(
                  'Gomti Nagar-4, Lucknow 110026',

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize: 11 * s,
                    color: kGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // ======================================================
  // STATS CARD
  // ======================================================
  Widget _buildStatsCard(double s) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8 * s),
      decoration: _cardDecoration(radius: 12),
      child: Row(
        children: [
          // TOTAL PRODUCTS
          Expanded(
            child: _statsItem(
              s,
              'icons (1)',
              '86',
              'Total\nProducts',
              const Color(0xFFE9F5F8), // original color
            ),
          ),

          SizedBox(width: 6 * s),

          // ACTIVE PRODUCTS
          Expanded(
            child: _statsItem(
              s,
              'icons (2)',
              '86',
              'Active\nProducts',
              const Color(0xFFE5F5E5), // original color
            ),
          ),

          SizedBox(width: 6 * s),

          // OUT OF STOCK
          Expanded(
            child: _statsItem(
              s,
              'icons (3)',
              '86',
              'Out of\nStock',
              const Color(0xFFFFE8E8), // original color
            ),
          ),
        ],
      ),
    );
  }
  Widget _statsItem(
      double s,
      String image,
      String value,
      String title,
      Color color,
      ) {
    return Container(
      height: 91 * s,
      // tile ki padding hata di, ab har part ki apni padding hai
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9 * s),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ROW 1: IMAGE (left) + VALUE (right)
          Padding(
            padding: EdgeInsets.only(
              left: 2 * s,   // image ke left se space
              right: 10 * s,  // value ke right se space
              top: 2 * s,    // upar se space
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _image(image, 53 * s, 53 * s),

                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24 * s,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // ROW 2: TITLE (left se space ke saath)
          Padding(
            padding: EdgeInsets.only(
              left: 11 * s,    // title ke left se space
              right: 8 * s,
              bottom:11 * s,  // neeche se space
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 12 * s,
                      height: 1,
                      color: const Color(0xFF686868),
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
  // ======================================================
  // BANNER
  // ======================================================

  Widget _buildBanner(double s) {

    return Container(
      width: double.infinity,
      height: 170 * s,

      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13 * s),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: _image(
        'banner',
        double.infinity,
        145 * s,
        fit: BoxFit.cover,
          alignment: Alignment.topCenter
      ),
    );
  }

  // ======================================================
  // QUICK MENU GRID
  // ======================================================

  Widget _buildQuickGrid(
      BuildContext context,
      double s,
      ) {

    final List<Map<String, String>> items = [

      {
        'title': 'Add\nProducts',
        'image': 'quick (1)',
      },

      {
        'title': 'Manage\nMenu',
        'image': 'quick (2)',
      },

      {
        'title': 'Categories',
        'image': 'quick (3)',
      },

      {
        'title': 'Variants',
        'image': 'quick (4)',
      },

      {
        'title': 'Add-Ons',
        'image': 'quick (5)',
      },

      {
        'title': 'Combos',
        'image': 'quick (6)',
      },

      {
        'title': 'Complementary',
        'image': 'quick (7)',
      },

      {
        'title': 'Bulk\nUploads',
        'image': 'quick (8)',
      },
    ];

    return Column(
      children: [

        // FIRST ROW
        Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i != 0)
                SizedBox(width: 7 * s),

              Expanded(
                child: _quickTile(
                  context,
                  s,
                  items[i],
                ),
              ),
            ],
          ],
        ),

        SizedBox(height: 11 * s),

        // SECOND ROW
        Row(
          children: [
            for (int i = 4; i < 8; i++) ...[
              if (i != 4)
                SizedBox(width: 7 * s),

              Expanded(
                child: _quickTile(
                  context,
                  s,
                  items[i],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ======================================================
  // QUICK MENU CARD
  // ======================================================

  Widget _quickTile(
      BuildContext context,
      double s,
      Map<String, String> item,
      ) {

    return Material(
      color: Colors.white,

      borderRadius: BorderRadius.circular(12 * s),

      child: InkWell(
        borderRadius: BorderRadius.circular(12 * s),

        onTap: () {
          _onQuickTap(
            context,
            item['title']!,
          );
        },

        child: Container(
          height: 90 * s,

          padding: EdgeInsets.symmetric(
            horizontal: 3 * s,
            vertical: 6 * s,
          ),

          decoration: _cardDecoration(radius: 10),

          child: Column(
            children: [

              // ICON
              Expanded(
                flex: 6,

                child: _image(
                  item['image']!,
                  39 * s,
                  39 * s,
                ),
              ),

              SizedBox(height: 3 * s),

              // TITLE
              Expanded(
                flex: 4,

                child: Center(
                  child: Text(
                    item['title']!,

                    textAlign: TextAlign.center,

                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      fontSize: 10 * s,
                      height: 1.0,
                      fontWeight: FontWeight.w600,
                      color: kDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================================
  // QUICK MENU NAVIGATION
  // ======================================================

  void _onQuickTap(
      BuildContext context,
      String title,
      ) {

    if (title == 'Add\nProducts') {

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AddProductPage(),
        ),
      );
    }
  }

  // ======================================================
  // BOTTOM NAVIGATION
  // ======================================================

  Widget _buildBottomNavigation(
      BuildContext context,
      double s,
      ) {

    final double bottomPadding =
        MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: 85 * s + bottomPadding,

      child: Stack(
        clipBehavior: Clip.none,

        children: [

          // WHITE CURVED BACKGROUND
          Positioned.fill(
            child: CustomPaint(
              painter: _BottomNavPainter(s),
            ),
          ),

          // NAVIGATION ITEMS
          Positioned(
            top: 20 * s,
            left: 0,
            right: 0,

            child: Row(
              children: [

                _bottomItem(
                  Icons.home_outlined,
                  'Home',
                  s,
                ),

                _bottomItem(
                  Icons.shopping_bag_outlined,
                  'Orders',
                  s,
                ),

                // CENTER MENU
                Expanded(
                  child: SizedBox(
                    height: 55 * s,
                    child: Column(
                      children: [

                        SizedBox(height: 35 * s),

                        Text(
                          'Menu',
                          style: TextStyle(
                            fontSize: 12 * s,
                            fontWeight: FontWeight.w800,
                            color: kOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                _bottomItem(
                  Icons.bar_chart,
                  'Earning',
                  s,
                ),

                _bottomItem(
                  Icons.person_outline,
                  'Profile',
                  s,
                ),
              ],
            ),
          ),

          // RAISED ORANGE MENU BUTTON
          Positioned(
            top: -5,
            left: 0,
            right: 0,

            child: Center(
              child: Container(
                width: 52 * s,
                height: 52 * s,

                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFF7900),
                ),

                child: Icon(
                  Icons.restaurant,
                  color: Colors.white,
                  size: 25 * s,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // BOTTOM NAV ITEM
  // ======================================================

  Widget _bottomItem(
      IconData icon,
      String title,
      double s,
      ) {

    return Expanded(
      child: GestureDetector(
        onTap: () {},

        child: Column(
          children: [

            Icon(
              icon,
              size: 26 * s,
              color: kDark,
            ),

            SizedBox(height: 2 * s),

            Text(
              title,

              maxLines: 1,

              style: TextStyle(
                fontSize: 11 * s,
                color: kDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// BOTTOM NAVIGATION CURVE PAINTER
// ======================================================


class _BottomNavPainter extends CustomPainter {

  final double s;

  _BottomNavPainter(this.s);

  @override
  void paint(Canvas canvas, Size size) {

    final double center = size.width / 2;
    final double top = 15 * s;

    final Path path = Path()

      ..moveTo(0, top)

      ..lineTo(center - 55 * s, top)

    // LEFT SIDE CURVE
      ..cubicTo(
        center - 28 * s,
        top,
        center - 28 * s,
        -12 * s,
        center,
        -12 * s,
      )

    // RIGHT SIDE CURVE
      ..cubicTo(
        center + 28 * s,
        -12 * s,
        center + 28 * s,
        top,
        center + 55 * s,
        top,
      )

      ..lineTo(size.width, top)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // SHADOW
    canvas.drawPath(
      path.shift(Offset(0, -2 * s)),
      Paint()
        ..color = Colors.black.withOpacity(0.10)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          7 * s,
        ),
    );

    // WHITE BACKGROUND
    canvas.drawPath(
      path,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(
      covariant _BottomNavPainter oldDelegate,
      ) {
    return oldDelegate.s != s;
  }
}

