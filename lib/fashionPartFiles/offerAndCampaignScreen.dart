import 'package:fashion_partner/fashionPartFiles/createChampaign1Screen.dart';
import 'package:flutter/material.dart';
import ' champaign.dart';

class OffersCampaignScreen extends StatefulWidget {
  final VoidCallback? onCreateNew;

  const OffersCampaignScreen({
    super.key,
    this.onCreateNew,
  });

  @override
  State<OffersCampaignScreen> createState() => _OffersCampaignScreenState();
}

class _OffersCampaignScreenState extends State<OffersCampaignScreen> {

  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F7);

  int selectedFilter = 0;

  final TextEditingController searchController = TextEditingController();

  final List<String> filters = [
    'All',
    'Active',
    'Schedule',
    'Expired',
  ];

  final List<Map<String, dynamic>> offers = [
    {
      'title': 'Flat 50% OFF',
      'subtitle': 'On women Wears',
      'date': '20 Oct - 30 Oct 2026',
      'views': '12480',
      'orders': '1250',
      'status': 'Active',
      'image': 'assets/images/Offer1.png',
    },
    {
      'title': 'Flat 50% OFF',
      'subtitle': 'On women Wears',
      'date': '20 Oct - 30 Oct 2026',
      'views': '12480',
      'orders': '1250',
      'status': 'Active',
      'image': 'assets/images/Offer2.png',
    },
    {
      'title': 'Flat 50% OFF',
      'subtitle': 'On women Wears',
      'date': '20 Oct - 30 Oct 2026',
      'views': '12480',
      'orders': '1250',
      'status': 'Scheduled',
      'image': 'assets/images/Offer3.png',
    },
    {
      'title': 'Flat 50% OFF',
      'subtitle': 'On women Wears',
      'date': '20 Oct - 30 Oct 2026',
      'views': '12480',
      'orders': '1250',
      'status': 'Expired',
      'image': 'assets/images/Offer1.png',
    },
  ];

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;

  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  List<Map<String, dynamic>> get filteredOffers {
    return offers.where((offer) {
      final status = offer['status'].toString();

      final matchesFilter = selectedFilter == 0 ||
          (selectedFilter == 1 && status == 'Active') ||
          (selectedFilter == 2 && status == 'Scheduled') ||
          (selectedFilter == 3 && status == 'Expired');

      final query = searchController.text.toLowerCase();

      final matchesSearch =
          offer['title'].toString().toLowerCase().contains(query) ||
              offer['subtitle'].toString().toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Active':
        return Colors.green;
      case 'Scheduled':
        return orange;
      case 'Expired':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color getStatusBackground(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFFE6F5E8);
      case 'Scheduled':
        return const Color(0xFFFFF2E3);
      case 'Expired':
        return const Color(0xFFFFE8E8);
      default:
        return Colors.grey.shade100;
    }
  }

  // OFFER CARD
  Widget offerCard(Map<String, dynamic> offer) {
    final String status = offer['status'];
    return InkWell(
        borderRadius: BorderRadius.circular(s(10)),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CampaignScreen(),
            ),
          );
        },
        child: Container(
      margin: EdgeInsets.only(bottom: v(15)),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: s(7),
            offset: Offset(0, v(3)),
          ),
        ],
      ),
      child: Row(
        children: [
          // OFFER IMAGE
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(s(10)),
                child: Image.asset(
                  offer['image'],
                  width: s(90),
                  height: v(90),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: s(90),
                      height: v(90),
                      color: const Color(0xFFE8D4C2),
                      child: Icon(
                        Icons.image_outlined,
                        size: s(30),
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 8,
                left: 0,
                child: Container(
                  width: s(63),
                  height: v(20),
                  padding: EdgeInsets.fromLTRB(
                    s(4),
                    v(2),
                    s(6),
                    v(2),
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(s(40)),
                      bottomRight: Radius.circular(s(40)),
                    ),
                  ),
                  child: Text(
                    '50% Off',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: s(13),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(width: s(10)),

          // OFFER DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        offer['title'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: s(16),
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    SizedBox(width: s(5)),
                    // offer and campaign button
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        s(6),
                        v(3),
                        s(6),
                        v(3),
                      ),
                      decoration: BoxDecoration(
                        color: getStatusBackground(status),
                        borderRadius: BorderRadius.circular(s(5)),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: getStatusColor(status),
                          fontSize: s(12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: v(8)),

                Text(
                  offer['subtitle'],
                  style: TextStyle(
                    fontSize: s(15),
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: v(5)),

                Text(
                  offer['date'],
                  style: TextStyle(
                    fontSize: s(12),
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),

                SizedBox(height: v(8)),

                Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: s(18),
                      color: Colors.grey,
                    ),
                    SizedBox(width: s(5)),
                    Text(
                      '${offer['views']} Views',
                      style: TextStyle(
                        fontSize: s(10),
                        color: Colors.grey.shade700,
                      ),
                    ),

                    const Spacer(),

                    Icon(
                      Icons.shopping_bag_outlined,
                      size: s(18),
                      color: Colors.grey,
                    ),
                    SizedBox(width: s(5)),
                    Text(
                      '${offer['orders']} Orders',
                      style: TextStyle(
                        fontSize: s(10),
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
        ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(25),
          ),
        ),

        titleSpacing: 0,

        title: Text(
          'Offers & Campaign',
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),

        actions: [
          GestureDetector(
            onTap: (){
              Navigator.push(context,
              MaterialPageRoute(builder: (context) => const CreateChampaign1Screen(),
              ),
              );
    },
            child: Padding(
              padding: EdgeInsets.only(right: s(15)),
              child: Center(
                child: Text(
                  '+ Create New',
                  style: TextStyle(
                    color: orange,
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // FILTER TABS
          Padding(
            padding: EdgeInsets.fromLTRB(
              s(15),
              v(16),
              s(15),
              v(14),
            ),
            child: Row(
              children: List.generate(filters.length, (index) {
                final bool isSelected = selectedFilter == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedFilter = index;
                      });
                    },
                    child: Container(
                      margin: EdgeInsets.only(
                        right: index == filters.length - 1
                            ? 0
                            : s(9),
                      ),
                      height: v(38),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.black
                            : Colors.white,
                        borderRadius: BorderRadius.circular(s(10)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            blurRadius: s(5),
                            offset: Offset(0, v(2)),
                          ),
                        ],
                      ),
                      child: Text(
                        filters[index],
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.black54,
                          fontSize: s(15),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // SEARCH BAR
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: s(15),
            ),
            child: Container(
              height: v(45),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(10)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: s(6),
                    offset: Offset(0, v(2)),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(width: s(13)),

                  Icon(
                    Icons.search,
                    color: orange,
                    size: s(25),
                  ),

                  SizedBox(width: s(10)),

                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {});
                      },
                      style: TextStyle(fontSize: s(14)),
                      decoration: InputDecoration(
                        hintText: 'Search Offers & Campaign',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: s(14),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),

                  Container(
                    height: v(25),
                    width: 1,
                    color: Colors.grey.shade300,
                  ),

                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Voice search is not available yet.'),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.mic_none,
                      color: orange,
                      size: s(25),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: v(20)),

          // OFFERS LIST
          Expanded(
            child: filteredOffers.isEmpty
                ? Center(
              child: Text(
                'No offers found',
                style: TextStyle(
                  fontSize: s(16),
                  color: Colors.grey,
                ),
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.symmetric(
                horizontal: s(17),
              ),
              itemCount: filteredOffers.length,
              itemBuilder: (context, index) {
                return offerCard(filteredOffers[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
