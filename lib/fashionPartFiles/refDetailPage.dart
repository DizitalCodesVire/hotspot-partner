import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RefundDetailsPage extends StatelessWidget {
  const RefundDetailsPage({super.key});

  final Color orangeColor = const Color(0xFFED8023);

  // Refund ka data
  final Map<String, String> refund = const {
    'orderId': '#H028e6',
    'product': 'Floral Maxi Dress',
    'amount': '₹1,999',
    'method': 'UPI (Google pay)',
    'date': '28 Oct 2025, 04:32 AM',
  };

  // Payment ka data
  final Map<String, String> payment = const {
    'upiId': 'user123@okicici',
    'transactionId': '58767656543243',
  };

  // Timeline ka data (done = true -> orange dot, false -> grey dot)
  final List<Map<String, dynamic>> timeline = const [
    {
      'title': 'Return approved',
      'subtitle': '26 Oct 2025, 11:30 AM',
      'done': true,
    },
    {
      'title': 'Refund Initiated',
      'subtitle': '26 Oct 2025, 11:30 AM',
      'done': true,
    },
    {
      'title': 'Refund Completed',
      'subtitle': 'Pending',
      'done': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F8),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,

        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.25),

        // Status bar white
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),

        leading: const BackButton(
          color: Colors.black,
        ),

        title: const Text(
          'Refund Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Refund Card (green box + details)

              _buildRefundCard(),

              const SizedBox(height: 16),

              // Payment Details Card

              _buildPaymentCard(),

              const SizedBox(height: 16),

              // Refund Timeline Card

              _buildTimelineCard(),
            ],
          ),
        ),
      ),
    );
  }

  // Card ka common design (sab cards me same)

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: const Color(0xFFECECF0),
        width: 0.8,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.10),
          blurRadius: 9,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // Heading + niche orange line

  Widget _buildHeading(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 2),

        Container(
          height: 3,
          width: 55,
          decoration: BoxDecoration(
            color: orangeColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  // Ek row: left me label, right me value

  Widget _buildInfoRow(String label, String value, {bool isBold = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // Refund Card

  Widget _buildRefundCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(),

      child: Column(
        children: [

          // Green Box (Refund initiated)

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFE0E0E0),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [

                const Icon(
                  Icons.verified_user_outlined,
                  color: Color(0xFF1B9E2E),
                  size: 30,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [

                      Text(
                        'Refund initiated',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B9E2E),
                        ),
                      ),

                      SizedBox(height: 2),

                      Text(
                        'Amount will be credited to customer\noriginal payment method',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF1B9E2E),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Details rows

          _buildInfoRow('Order Id:', refund['orderId']!),
          _buildInfoRow('Product', refund['product']!),
          _buildInfoRow('Refund Amount', refund['amount']!),
          _buildInfoRow('Refund Method', refund['method']!),
          _buildInfoRow('Refund Date', refund['date']!),
        ],
      ),
    );
  }

  // Payment Details Card

  Widget _buildPaymentCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _buildHeading('Payment Details'),

          const SizedBox(height: 18),

          _buildInfoRow('UPI Id', payment['upiId']!),
          _buildInfoRow('Transaction Id', payment['transactionId']!),

          const SizedBox(height: 4),

          // Contact Customer Button

          GestureDetector(
            onTap: () {
              // Yaha call ka function laga sakte ho
            },
            child: Container(
              height: 45,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: const Color(0xFFE8E8E8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.09),
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [

                  Icon(
                    Icons.phone_in_talk_outlined,
                    color: Color(0xFF1B9E2E),
                    size: 22,
                  ),

                  SizedBox(width: 10),

                  Text(
                    'Contact Customer',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B9E2E),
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

  // Refund Timeline Card

  Widget _buildTimelineCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _buildHeading('Refund Timeline'),

          const SizedBox(height: 18),

          ...List.generate(timeline.length, (index) {
            return _buildTimelineItem(index);
          }),
        ],
      ),
    );
  }

  // Timeline ka ek item (dot + line + title + subtitle)

  Widget _buildTimelineItem(int index) {
    bool isDone = timeline[index]['done'];
    bool isLast = index == timeline.length - 1;

    // Dot ka color
    Color dotColor = isDone ? orangeColor : const Color(0xFFBDBDBD);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          // Dot + Line
          Column(
            children: [

              Container(
                height: 12,
                width: 12,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),

              // Last item me line nahi dikhani
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: orangeColor,
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          // Title + Subtitle
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    timeline[index]['title'],
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    timeline[index]['subtitle'],
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Colors.black54,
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
}