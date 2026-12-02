import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login.dart';
import 'registration.dart';
// ============================================================
// 1. DATA MODEL
// ============================================================
class SignupData {
  final String image;
  final String title;
  final String subtitle;

  const SignupData({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}

// ============================================================
// 2. COLORS (ek jagah, taaki baar-baar change na karna pade)
// ============================================================
const Color kOrange = Color(0xFFED8023);
const Color kTitleColor = Color(0xFF333333);

// ============================================================
// 3. SIGNUP SCREEN
// ============================================================
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final PageController _pageController = PageController();
  int currentPage = 0;

  // ----------------------------------------------------------
  // 3.1 PAGES KA DATA (yahan image / title / subtitle badlo)
  // ----------------------------------------------------------
  final List<SignupData> pages = const [
    SignupData(
      image: 'assets/images2/signup (6).png',
      title: 'Search for favorite\nMedics near you',
      subtitle: 'Discover the foods from over\n3250 restaurants',
    ),
    SignupData(
      image: 'assets/images2/signup (2).png',
      title: 'Chat Made Simple',
      subtitle: 'Send messages, share moments,\nand enjoy effortless conversations.',
    ),
    SignupData(
      image: 'assets/images2/signup (3).png',
      title: 'Stay Close, Wherever You Are',
      subtitle: 'Share stories, build communities,\nand never miss a moment.',
    ),
    SignupData(
      image: 'assets/images2/signup (4).png',
      title: 'Your World, Connected',
      subtitle: 'Connect, communicate, and share\nwhat matters with the people you love.',
    ),
    SignupData(
      image: 'assets/images2/signup (5).png',
      title: 'Share Every Moment',
      subtitle: 'Share photos, stories, and memories\nwith the people who matter most.',
    ),
    SignupData(
      image: 'assets/images2/signup (1).png',
      title: 'Share Every Moment',
      subtitle: 'Share photos, stories, and memories\nwith the people who matter most.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // 3.2 BUILD (poori screen)
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Design 235px width pe bana hai, uske hisaab se scale
    final double s = size.width / 235;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: kOrange, // neeche ka orange background
        body: Column(
          children: [
            _buildTopSection(size, s),   // white card
            _buildBottomSection(s),      // orange area + buttons
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 4. WHITE TOP SECTION (rounded bottom + halka shadow)
  // ============================================================
  Widget _buildTopSection(Size size, double s) {
    return Container(
      height: size.height * 0.73,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(22 * s),
          bottomRight: Radius.circular(22 * s),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: PageView.builder(
        controller: _pageController,
        itemCount: pages.length,
        onPageChanged: (index) {
          setState(() {
            currentPage = index;
          });
        },
        itemBuilder: (context, index) {
          return _buildPage(pages[index], s);
        },
      ),
    );
  }

  // ============================================================
  // 5. EK PAGE KA CONTENT (image, dots, title, subtitle)
  // ============================================================
  Widget _buildPage(SignupData data, double s) {
    return Column(
      children: [
        SizedBox(height: 42 * s),

        // ---------- IMAGE ----------
        SizedBox(
          height: 155 * s,
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 35 * s),
            child: Image.asset(
              data.image,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Image error: $error');
                return Container(
                  color: Colors.grey.shade100,
                  child: const Center(
                    child: Icon(Icons.image_outlined,
                        size: 70, color: Colors.grey),
                  ),
                );
              },
            ),
          ),
        ),

        SizedBox(height: 19 * s),

        // ---------- PAGE INDICATOR (dashes) ----------
        _buildIndicators(s),

        SizedBox(height: 32 * s),

        // ---------- TITLE ----------
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20 * s),
          child: Text(
            data.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: kTitleColor,
              fontSize: 15 * s,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ),

        SizedBox(height: 13 * s),

        // ---------- SUBTITLE ----------
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 25 * s),
          child: Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 8 * s,
              fontWeight: FontWeight.w400,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 6. PAGE INDICATORS
  // ============================================================
  Widget _buildIndicators(double s) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pages.length, (index) {
        final bool isActive = currentPage == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: EdgeInsets.symmetric(horizontal: 2.5 * s),
          height: 1.5 * s,
          width: 10 * s,
          decoration: BoxDecoration(
            color: isActive ? kOrange : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  // ============================================================
  // 7. BOTTOM SECTION (orange area + SIGNUP / LOGIN buttons)
  // ============================================================
  Widget _buildBottomSection(double s) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 29 * s),
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: 50 * s),
            child: Row(
              children: [
                // ---------- SIGNUP BUTTON (orange + white border) ----------
                Expanded(
                  child: SizedBox(
                    height: 26 * s,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Registration()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        side: const BorderSide(color: Colors.white, width: 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3 * s),
                        ),
                      ),
                      child: Text(
                        'SIGNUP',
                        style: TextStyle(
                          fontSize: 9 * s,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 17 * s),
// ---------- LOGIN BUTTON (white + shadow) ----------
                Expanded(
                  child: SizedBox(
                    height: 26 * s,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: kOrange,
                        elevation: 4,
                        shadowColor: Colors.black38,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3 * s),
                        ),
                      ),
                      child: Text(
                        'LOGIN',
                        style: TextStyle(
                          fontSize: 7.5 * s,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}