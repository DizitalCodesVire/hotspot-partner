import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dashboard.dart';
import 'package:provider/provider.dart';
import '../user_provider.dart';
// ============================================================
// 1. COLORS (ek jagah, taaki baar-baar change na karna pade)
// ============================================================
const Color kOrange = Color(0xFFED8023);
const Color kTitleColor = Color(0xFF333333);
const Color kWhiteBg = Color(0xFFFFFDFB); // halka off-white (neeche ka card)

// ============================================================
// 2. LOGIN SCREEN
// ============================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
// Password chhupa hua hai ya nahi (true = chhupa hua)
  bool _hidePassword = true;
  @override
  void dispose() {
    _idController.dispose();
    _passController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // 2.1 BUILD (poori screen)
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Design 219px width pe bana hai, uske hisaab se scale
    final double s = size.width / 219;

    // White card kahan se shuru hoga (screen ki height ka 25%)
    final double cardTop = size.height * 0.25;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // white icons
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: kOrange, // upar ka orange background
        body: Stack(
          children: [
            _buildBackgroundIcons(s),   // halke icons (orange part me)
            _buildHeader(s),            // back arrow + Welcome text
            _buildWhiteCard(size, s, cardTop), // wave wala white card
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 3. ORANGE PART KE HALKE ICONS (background pattern)
  // ============================================================
  Widget _buildBackgroundIcons(double s) {
    return Stack(
      children: [
        _bgIcon(Icons.local_pizza_outlined, 120, 30, 30, s),
        _bgIcon(Icons.fastfood_outlined, 175, 45, 26, s),
        _bgIcon(Icons.ramen_dining_outlined, 95, 85, 26, s),
        _bgIcon(Icons.icecream_outlined, 190, 90, 24, s),
        _bgIcon(Icons.lunch_dining_outlined, 150, 75, 24, s),
        _bgIcon(Icons.local_cafe_outlined, 30, 100, 22, s),
      ],
    );
  }

  // Ek halka icon (opacity kam hai)
  Widget _bgIcon(IconData icon, double left, double top, double size, double s) {
    return Positioned(
      left: left * s,
      top: top * s,
      child: Icon(
        icon,
        size: size * s,
        color: Colors.white.withValues(alpha: 0.15),
      ),
    );
  }

  // ============================================================
  // 4. HEADER (back arrow + "Welcome to Hotspot World")
  // ============================================================
  Widget _buildHeader(double s) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 17 * s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 14 * s),

            // ---------- BACK ARROW ----------
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 14 * s,
              ),
            ),

            SizedBox(height: 20 * s),

            // ---------- WELCOME TITLE ----------
            Text(
              'Welcome to\nHotspot World',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14 * s,
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 5. WHITE CARD (upar se wave shape + sara form)
  // ============================================================
  Widget _buildWhiteCard(Size size, double s, double cardTop) {
    return Positioned(
      top: cardTop,
      left: 0,
      right: 0,
      bottom: 0,
      child: ClipPath(
        clipper: WaveClipper(s), // upar ka wave cut
        child: Container(
          color: kWhiteBg,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 17 * s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 78 * s),

                // ---------- HEADING ----------
                Text(
                  'Login your Account',
                  style: TextStyle(
                    color: kTitleColor,
                    fontSize: 12 * s,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 10 * s),

                // ---------- SUBTITLE ----------
                Text(
                  'Please enter your id or mobile number\nand strong password and safely login to your\nHotspot account',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 7 * s,
                    fontWeight: FontWeight.w400,
                    height: 1.6,
                  ),
                ),

                SizedBox(height: 22 * s),

                // ---------- ID / MOBILE FIELD ----------
                _buildTextField(
                  controller: _idController,
                  hint: 'Restaurant id or Mobile Number',
                  icon: Icons.phone_android,
                  isPassword: false,
                  s: s,
                ),

                SizedBox(height: 10 * s),

                // ---------- PASSWORD FIELD ----------
                _buildTextField(
                  controller: _passController,
                  hint: 'Password',
                  icon: Icons.lock_open_outlined,
                  isPassword: true,
                  s: s,
                ),

                SizedBox(height: 12 * s),

                // ---------- FORGOT PASSWORD ----------
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {},
                    child: Text(
                      'Forgot Password',
                      style: TextStyle(
                        color: kOrange,
                        fontSize: 7.5 * s,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 18 * s),

                // ---------- LOREM TEXT (italic) ----------
                Text(
                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 6.5 * s,
                    fontStyle: FontStyle.italic,
                    height: 1.7,
                  ),
                ),

                SizedBox(height: 22 * s),

                // ---------- LOGIN BUTTON ----------
                _buildLoginButton(s),

                SizedBox(height: 20 * s),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 6. TEXT FIELD (border + icon + hint) - dono fields yahi use karte hain
  // ============================================================
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isPassword,
    required double s,
  }) {
    return Container(
      height: 26 * s,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3 * s),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: TextField(
        controller: controller,

        // Password field ho to _hidePassword ke hisaab se chhupao
        obscureText: isPassword ? _hidePassword : false,

        keyboardType:
        isPassword ? TextInputType.text : TextInputType.emailAddress,
        style: TextStyle(fontSize: 7.5 * s, color: kTitleColor),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 7.5 * s,
            color: Colors.grey.shade600,
          ),
          prefixIcon: Icon(icon, size: 10 * s, color: Colors.grey.shade600),

          // Eye icon: sirf password field me dikhega
          suffixIcon: isPassword
              ? GestureDetector(
            onTap: () {
              setState(() {
                _hidePassword = !_hidePassword; // true <-> false
              });
            },
            child: Icon(
              _hidePassword
                  ? Icons.visibility_off_outlined // chhupa hua
                  : Icons.visibility_outlined,    // dikh raha hai
              size: 10 * s,
              color: Colors.grey.shade600,
            ),
          )
              : null, // ID field me kuch nahi

          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 8 * s),
        ),
      ),
    );
  }

  // ============================================================
  // 7. LOGIN BUTTON (orange + shadow)
  // ============================================================
  Widget _buildLoginButton(double s) {
    return SizedBox(
      width: double.infinity,
      height: 26 * s,
      child: ElevatedButton(
        onPressed: () async {
          final userProvider = Provider.of<UserProvider>(
            context,
            listen: false,
          );

          final contact = _idController.text.trim();
          final password = _passController.text;

          // First login attempt
          bool success = await userProvider.loginUser(
            contact: contact,
            password: password,
          );

          if (!mounted) return;

          // Agar account kisi doosre device par login hai
          if (!success && userProvider.alreadyLoggedIn) {
            final shouldContinue = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (dialogContext) {
                return AlertDialog(
                  title: const Text('Already Logged In'),
                  content: Text(
                    userProvider.errorMessage ??
                        'Your account is already logged in on another device. Do you want to logout from the other device and continue?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, false);
                      },
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kOrange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Yes'),
                    ),
                  ],
                );
              },
            );

            if (!mounted) return;

            // User ne Yes kiya
            if (shouldContinue == true) {
              success = await userProvider.loginUser(
                contact: contact,
                password: password,
                forceLogoutExisting: true,
              );
            } else {
              return;
            }
          }

          if (!mounted) return;

          if (success) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const EatDashboardScreen(),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  userProvider.errorMessage ?? 'Login failed',
                ),
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: kOrange,
          foregroundColor: Colors.white,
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
    );
  }
}

// ============================================================
// 8. WAVE CLIPPER (white card ka upar wala wave shape)
// ============================================================
class WaveClipper extends CustomClipper<Path> {
  final double s;
  WaveClipper(this.s);

  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    // Left se start (thoda neeche)
    path.moveTo(0, 28 * s);

    // Pehla wave: neeche ki taraf dip
    path.cubicTo(w * 0.30, 8 * s, w * 0.40, 55 * s, w * 0.65, 45 * s);

    // Doosra wave: right side upar uthta hua
    path.cubicTo(w * 0.85, 38 * s, w * 0.90, 5 * s, w, 0);

    // Neeche ke corners band karo
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}