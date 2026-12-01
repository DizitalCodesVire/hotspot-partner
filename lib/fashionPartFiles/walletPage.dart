import 'package:flutter/material.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {

  final Color orange = const Color(0xFFF58220);
  final Color pageBg = const Color(0xFFF2F2F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        
        leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
              },
            icon: Icon(Icons.arrow_back_outlined)
        ),
        title: Text(
          "Wallets",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        ),
        actions: [
          TextButton(
              onPressed: (){}, 
              child: Text("Check Wallet",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: orange,
                ),
              ),
          ),
        ],
      ),
      // body

    );
  }
}
