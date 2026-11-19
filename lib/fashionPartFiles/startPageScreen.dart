import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'signupScreen.dart';
import 'loginScreen.dart';
import 'dart:async';

class StartPageScreenData {
  final String image;
  final String title;
  final String subtitle;

  const StartPageScreenData({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}

class StartPageScreen extends StatefulWidget {
  const StartPageScreen({super.key});

  @override
  State<StartPageScreen> createState() => _StartPageScreenState();
}

class _StartPageScreenState extends State<StartPageScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(
      const Duration(seconds: 3),
          (timer) {
        if (!_pageController.hasClients || !mounted) return;
        final nextIndex = (currentPage + 1) % pages.length;
        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  final List<StartPageScreenData> pages = const [
    StartPageScreenData(
      image: "assets/images/login_page.png",
      title: "Connect with People",
      subtitle: "Stay connected with your friends\nand family anytime, anywhere.",
    ),
    StartPageScreenData(
      image: "assets/images/Mobile login-rafiki.png",
      title: "Chat Made Simple",
      subtitle: "Send messages, share moments,\nand enjoy effortless conversations.",
    ),
    StartPageScreenData(
      image: "assets/images/Authentication-rafiki.png",
      title: "Stay Close, Wherever You Are",
      subtitle: "Share stories, build communities,\nand never miss a moment.",
    ),
    StartPageScreenData(
      image: "assets/images/Sign up-amico.png",
      title: "Your World, Connected",
      subtitle: "Connect, communicate, and share\nwhat matters with the people you love.",
    ),
    StartPageScreenData(
      image: "assets/images/Fingerprint-pana.png",
      title: "Share Every Moment",
      subtitle: "Share photos, stories, and memories\nwith the people who matter most.",
    ),
    StartPageScreenData(
      image: "assets/images/Enter OTP-amico.png",
      title: "One App, Everyone Connected",
      subtitle: "Chat with friends, join communities,\nand stay connected with ease.",
    ),
  ];

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void nextPage() {
    if (currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF58220),
        body: Column(
          children: [
            SizedBox(
              height: size.height * 0.68,
              width: double.infinity,

              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        spreadRadius: 1,
                        offset: Offset(0,4)
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: pages.length,
                        onPageChanged: (index) {
                          setState(() {
                            currentPage = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return _buildPage(
                            pages[index],
                            size,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: 170,
              padding: const EdgeInsets.only(
                left: 22,
                right: 22,
                top: 35,
                bottom: 20,
              ),
              child: Row(
                children: [
                  // SIGNUP
                  Expanded(
                    child: SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignupScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFF58220),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text(
                          "SIGNUP",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 30),

                  // LOGIN
                  Expanded(
                    child: SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text(
                          "LOGIN",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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

  Widget _buildPage(
      StartPageScreenData data,
      Size size,
      ) {
    return Column(
      children: [

        // IMAGE
        SizedBox(
          height: size.height * 0.43,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned.fill(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      "assets/images/pattern.png",
                      fit: BoxFit.cover,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x00FFFFFF),
                            Color(0x66FFFFFF),
                            Color(0xFFFFFFFF),
                          ],
                          stops: [0.0, 0.65, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // CENTER IMAGE
              SizedBox(
                height: 250,
                width: 250,
                child: Image.asset(
                  data.image,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),

        // SLIDE INDICATOR
        const SizedBox(height: 18),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            pages.length,
                (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(
                  horizontal: 6,
                ),
                height: 4,
                width: currentPage == index ? 18 : 8,
                decoration: BoxDecoration(
                  color: currentPage == index
                      ? const Color(0xFFF58220)
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            },
          ),
        ),

        // TEXT
        const SizedBox(height: 28),

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
          ),
          child: Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 25,
              fontWeight: FontWeight.bold,
              height: 1.45,
            ),
          ),
        ),

        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
          ),
          child: Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 17,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
