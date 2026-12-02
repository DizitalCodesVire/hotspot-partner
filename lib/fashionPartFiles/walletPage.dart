
import 'package:flutter/material.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final Color orange = const Color(0xFFF58220);
  final Color pageBg = const Color(0xFFF2F2F7);

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  // RESPONSIVE WIDTH AND FONT
  double s(double value) {
    return value * (screenWidth / 411).clamp(0.78, 1.25);
  }

  // RESPONSIVE HEIGHT
  double v(double value) {
    return value * (screenHeight / 890).clamp(0.80, 1.15);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back_outlined,
            color: Colors.white,
            size: s(24),
          ),
        ),

        title: Text(
          "Wallets",
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        actions: [
          Transform.translate(
            offset: Offset(-s(4), -v(2)),
            child: TextButton(
              onPressed: () {},
              child: Text(
                "Check Wallet",
                style: TextStyle(
                  fontSize: s(12),
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFED8023),
              Color(0xFFF59B50),
              Color(0xFFFFE0C2),
            ],
          ),
        ),

        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              left: s(16),
              right: s(16),
              top: MediaQuery.of(context).padding.top +
                  kToolbarHeight +
                  v(16),
              bottom: v(20),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWalletCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // WALLET CARD
  Widget _buildWalletCard() {
    return Container(
      width: double.infinity,
      height: v(118),
      padding: EdgeInsets.all(s(15)),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFE3DED0),
            Color(0xFFFDFDFD),
          ],
          stops: [0.0, 1.0],
        ),

        borderRadius: BorderRadius.circular(s(10)),

        border: Border.all(
          color: Colors.white,
          width: s(2),
        ),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(0.10),
            blurRadius: s(10),
            offset: Offset(0, v(5)),
          ),
        ],
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          // LEFT CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Income',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                Text(
                  '₹ 37,812',
                  style: TextStyle(
                    fontSize: s(25),
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                Row(
                  children: [
                    Icon(
                      Icons.arrow_upward,
                      color: const Color(0xFF079A20),
                      size: s(20),
                    ),

                    SizedBox(width: s(2)),

                    Text(
                      '12%',
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF079A20),
                      ),
                    ),

                    SizedBox(width: s(10)),

                    Text(
                      'Last Month',
                      style: TextStyle(
                        fontSize: s(13),
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: s(10)),

          // RUPEE BAG BOX
          Container(
            width: s(69),
            height: s(69),
            padding: EdgeInsets.all(s(2)),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s(15)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFED8023),
                  Color(0x00ED8023),
                  Color(0x66ED8023),
                ],
                stops: [0.0649, 0.4939, 0.9277],
              ),
            ),

            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x33ED8023),
                borderRadius: BorderRadius.circular(s(13)),
              ),

              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag,
                      size: s(35),
                      color: const Color(0xFFED8023),
                    ),

                    Padding(
                      padding: EdgeInsets.only(top: v(4)),
                      child: Icon(
                        Icons.currency_rupee,
                        size: s(17),
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
