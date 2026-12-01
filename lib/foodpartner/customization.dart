import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../user_provider2.dart';
import 'addnew.dart';
import 'quantitypricing.dart';
// ============================================================
// COLORS
// ============================================================

const Color kOrange = Color(0xFFFF7900);
const Color kText = Color(0xFF242424);
const Color kSubText = Color(0xFF858585);
const Color kBorder = Color(0xFFE5E5E5);
const Color kGreen = Color(0xFF398B43);

// ============================================================
// CUSTOMIZATION PAGE
// ============================================================

class CustomizationPage extends StatefulWidget {
  const CustomizationPage({super.key});

  @override
  State<CustomizationPage> createState() =>
      _CustomizationPageState();
}

class _CustomizationPageState extends State<CustomizationPage> {
  // Selected customization category
  String selectedCategory = 'Add-Ons';
// Selected item from Copy From Other Items
  Map<String, dynamic>? selectedCopiedAddon;
  // Five-step flow: customization is step 3
  final int currentStep = 3;

  // Added customization names
  final Map<String, List<String>> addedItems = {
    'Add-Ons': [],
    'Toppings': [],
    'Extra': [],
    'Make your own': [],
    'Make your own combo': [],
    'Make your own meal': [],
    'Free item': [],
  };

  final List<String> categories = [
    'No Customization',
    'Add-Ons',
    'Combo',
    'Meal',
    'Variants',
    'Complimentary',
  ];

  @override
  Widget build(BuildContext context) {
    final s = getScale(context);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.15),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          toolbarHeight: 54 * s,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.12),
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back,
              color: kText,
              size: 24 * s,
            ),
          ),
          title: Text(
            'Add New Items',
            style: TextStyle(
              color: kText,
              fontSize: 15 * s,
              fontWeight: FontWeight.w700,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(1 * s),
            child: Container(
              height: 1 * s,
              color: const Color(0xFFF2F2F2),
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    15 * s,
                    14 * s,
                    15 * s,
                    20 * s,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildStepIndicator(s),

                      SizedBox(height: 17 * s),

                      Text(
                        'Customization',
                        style: TextStyle(
                          color: kText,
                          fontSize: 15 * s,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      Text(
                        'Customize your food',
                        style: TextStyle(
                          color: kSubText,
                          fontSize: 11 * s,
                        ),
                      ),

                      SizedBox(height: 1 * s),
                      orangeUnderline(s),

                      SizedBox(height: 15 * s),

                      buildCategoryOptions(s),

                      if (selectedCategory != 'No Customization') ...[
                        SizedBox(height: 15 * s),

                        Text(
                          selectedCategory,
                          style: TextStyle(
                            fontSize: 16 * s,
                            fontWeight: FontWeight.w800,
                            color: kText,
                          ),
                        ),

                        SizedBox(height: 3 * s),
                        orangeUnderline(s),
                        SizedBox(height: 12 * s),
                      ] else
                        SizedBox(height: 12 * s),
// ADD-ONS
                      if (selectedCategory == 'Add-Ons') ...[
                        buildCopyCard(s),

                        SizedBox(height: 12 * s),

                        buildCustomizationCard(
                          title: 'Add-Ons',
                          description: 'Add-ons like Curd, Coke, Raita etc.',
                          s: s,
                        ),

                        SizedBox(height: 9 * s),

                        buildCustomizationCard(
                          title: 'Toppings',
                          description:
                          'Sauces like Pesto, Mint Mayonnaise, Honey Mustard',
                          s: s,
                        ),

                        SizedBox(height: 9 * s),

                        buildCustomizationCard(
                          title: 'Extra',
                          description:
                          'Extra Ingredients like Tomato, Mushroom etc.',
                          s: s,
                        ),

                        SizedBox(height: 9 * s),

                        buildCustomizationCard(
                          title: 'Make your own',
                          description:
                          'Build your own add-on group if you didn’t find one above',
                          s: s,
                        ),
                      ]

// COMBO
                      else if (selectedCategory == 'Combo') ...[
                        buildCustomizationCard(
                          title: 'Make your own combo',
                          s: s,
                        ),
                      ]

// MEAL
                      else if (selectedCategory == 'Meal') ...[
                          buildCustomizationCard(
                            title: 'Make your own meal',
                            s: s,
                          ),
                        ]

// COMPLIMENTARY
                        else if (selectedCategory == 'Complimentary') ...[
                            buildCustomizationCard(
                              title: 'Free item',
                              s: s,
                            ),
                          ],

                      SizedBox(height: 18 * s),
                    ],
                  ),
                ),
              ),

              buildBottomButtons(s),
            ],
          ),
        ),
      ),
    );
  }



  // ============================================================
  // RESPONSIVE SIZE
  // ============================================================

  double getScale(BuildContext context) {
    return (MediaQuery.of(context).size.width / 390)
        .clamp(0.82, 1.15)
        .toDouble();
  }

  // ============================================================
  // STEP INDICATOR - ONLY 1 TO 5
  // ============================================================

  Widget buildStepIndicator(double s) {
    return Row(
      children: List.generate(5, (index) {
        final step = index + 1;
        final active = step <= currentStep;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 27 * s,
                height: 27 * s,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? kOrange : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? kOrange : const Color(0xFFDADADA),
                    width: 1.2 * s,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 5 * s,
                      offset: Offset(0, 2 * s),
                    ),
                  ],
                ),
                child: Text(
                  '$step',
                  style: TextStyle(
                    fontSize: 12 * s,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : kText,
                  ),
                ),
              ),

              if (index != 4)
                Expanded(
                  child: Container(
                    height: 2 * s,
                    color: step < currentStep
                        ? kOrange
                        : const Color(0xFFE2E2E2),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ============================================================
  // ORANGE UNDERLINE
  // ============================================================

  Widget orangeUnderline(double s) {
    return Container(
      width: 55 * s,
      height: 1.5 * s,
      decoration: BoxDecoration(
        color: kOrange,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  // ============================================================
  // CATEGORY OPTIONS
  // ============================================================


  Widget buildCategoryOptions(double s) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 9 * s,
        crossAxisSpacing: 9 * s,
        mainAxisExtent: 37 * s,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        final selected = selectedCategory == category;
        final disabled = category == 'Variants';
        return GestureDetector(
          onTap: disabled
              ? null
              : () async {
            await saveSelectedCustomization(category);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            padding: EdgeInsets.symmetric(horizontal: 10 * s),
            decoration: BoxDecoration(
              color: disabled
                  ? Colors.grey.shade100
                  : selected
                  ? const Color(0xFFFFF8F1)
                  : Colors.white,
              borderRadius: BorderRadius.circular(9 * s),
              border: Border.all(
                color: disabled
                    ? Colors.grey.shade300
                    : selected
                    ? kOrange
                    : const Color(0xFFE9E5E0),
                width: selected ? 1.3 * s : 0.9 * s,
              ),
              boxShadow: [
                BoxShadow(
                  color: selected
                      ? kOrange.withValues(alpha: 0.16)
                      : Colors.black.withValues(alpha: 0.09),
                  blurRadius: selected ? 9 * s : 6 * s,
                  spreadRadius: selected ? 0.5 * s : 0,
                  offset: Offset(0, selected ? 3 * s : 2.5 * s),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.9),
                  blurRadius: 2 * s,
                  offset: Offset(0, -1 * s),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5 * s,
                      color: disabled
                          ? Colors.grey
                          : selected
                          ? kOrange
                          : kText,
                      fontWeight: selected
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  width: 14 * s,
                  height: 14 * s,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: selected ? kOrange : kBorder,
                      width: 1.2 * s,
                    ),
                  ),
                  child: selected
                      ? Center(
                    child: Container(
                      width: 7 * s,
                      height: 7 * s,
                      decoration: const BoxDecoration(
                        color: kOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  // ============================================================
  // SAVE SELECTED CUSTOMIZATION
  // ============================================================

  Future<void> saveSelectedCustomization(String category) async {
    final provider = context.read<UserProvider>();

    final Map<String, int> customizationValues = {
      'No Customization': 1,
      'Add-Ons': 2,
      'Combo': 3,
      'Meal': 4,
      'Variants': 5,
      'Complimentary': 6,
    };

    final int? customizationValue = customizationValues[category];

    if (customizationValue == null) {
      return;
    }

    final previousCategory = selectedCategory;

    setState(() {
      selectedCategory = category;
    });

    final success = await provider.saveMenuCustomization(
      customization: customizationValue,
    );

    if (!mounted) return;

    if (success) {
      debugPrint('Customization saved: $category');

      // No Customization save hone ke baad next page open hoga.
      if (category == 'No Customization') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const QuantityPricingPage(),
          ),
        );
      }
    } else {
      // API fail hone par purani selection wapas.
      setState(() {
        selectedCategory = previousCategory;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.customizationErrorMessage ??
                'Customization save failed',
          ),
        ),
      );
    }
  }

  // ============================================================
  // COPY FROM OTHER ITEMS CARD
  // ============================================================




  Widget buildCopyCard(double s) {
    return GestureDetector(

      onTap: () async {
        final provider = context.read<UserProvider>();

        // STEP 1: Only Add-ons Details API call
        final listSuccess = await provider.fetchAddonsDetails();

        if (!mounted) return;

        if (!listSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                provider.addonsDetailsErrorMessage ??
                    'Items loading failed',
              ),
            ),
          );
          return;
        }

        // STEP 2: Get only backend response products
        final items = provider.addonsDetails;

        // STEP 3: Show products in bottom sheet
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(18 * s),
            ),
          ),
          builder: (sheetContext) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16 * s),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40 * s,
                        height: 4 * s,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    SizedBox(height: 15 * s),

                    Text(
                      'Copy From the other items',
                      style: TextStyle(
                        fontSize: 15 * s,
                        color: kText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 12 * s),

                    if (items.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 25 * s,
                        ),
                        child: Center(
                          child: Text(
                            'No items available',
                            style: TextStyle(
                              fontSize: 12 * s,
                              color: kSubText,
                            ),
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight:
                          MediaQuery.of(sheetContext).size.height * 0.55,
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              Divider(color: kBorder),
                          itemBuilder: (context, index) {
                            final item = items[index];

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                item['product_name']?.toString() ?? '',
                                style: TextStyle(
                                  fontSize: 12 * s,
                                  color: kText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: Icon(
                                Icons.arrow_forward_ios,
                                size: 14 * s,
                                color: kOrange,
                              ),

                              onTap: () async {
                                final provider = context.read<UserProvider>();

                                // STEP 1: Selected item ka menu_id
                                final int? menuId = int.tryParse(
                                  (item['menu_id'] ?? item['id'])?.toString() ?? '',
                                );

                                if (menuId == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Menu ID not found'),
                                    ),
                                  );
                                  return;
                                }

                                // STEP 2: Selected Add-ons Item API
                                final success = await provider.fetchSelectedAddonsItem(
                                  menuId: menuId,
                                );

                                if (!mounted) return;

                                // STEP 3: API success
                                if (success) {
                                  Navigator.pop(sheetContext);

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const QuantityPricingPage(),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        provider.selectedAddonsItemErrorMessage ??
                                            'Selected item save failed',
                                      ),
                                    ),
                                  );
                                }
                              },

                            );
                          },
                        ),
                      ),

                    SizedBox(height: 10 * s),
                  ],
                ),
              ),
            );
          },
        );
      },


      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(10 * s),
        decoration: cardDecoration(s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Copy From the other items',
              style: TextStyle(
                fontSize: 11.5 * s,
                color: kText,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2 * s),
            Text(
              'Copy Existing customization from another group.',
              style: TextStyle(
                fontSize: 9.5 * s,
                color: kSubText,
              ),
            ),
          ],
        ),
      ),
    );
  }




  // ============================================================
  // CUSTOMIZATION CARD
  // ============================================================
  Widget buildCustomizationCard({
    required String title,
    String? description,
    required double s,
  }) {
    final items = addedItems[title] ?? [];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10 * s),
      decoration: cardDecoration(s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5 * s,
              color: kText,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (description != null && description.isNotEmpty) ...[
            SizedBox(height: 2 * s),

            Text(
              description,
              style: TextStyle(
                fontSize: 9.5 * s,
                color: kSubText,
              ),
            ),
          ],

          // ADDED ITEMS
          if (items.isNotEmpty) ...[
            SizedBox(height: 9 * s),

            ...items.map(
                  (item) => Padding(
                padding: EdgeInsets.only(bottom: 4 * s),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: kGreen,
                      size: 12 * s,
                    ),
                    SizedBox(width: 5 * s),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 10 * s,
                          color: kText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          SizedBox(height: 7 * s),

          GestureDetector(
            onTap: () => openAddNewPage(title),
            child: Text(
              '+Add New',
              style: TextStyle(
                color: kOrange,
                fontSize: 10.5 * s,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // COMMON CARD DECORATION
  // ============================================================


  BoxDecoration cardDecoration(double s) {
    return BoxDecoration(
      color: Colors.grey.shade200,
      borderRadius: BorderRadius.circular(11 * s),
      border: Border.all(
        color: const Color(0xFFECE7E1),
        width: 0.9 * s,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.085),
          blurRadius: 9 * s,
          spreadRadius: 0.3 * s,
          offset: Offset(0, 4 * s),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.9),
          blurRadius: 2 * s,
          offset: Offset(0, -1 * s),
        ),
      ],
    );
  }


  // ============================================================
  // OPEN ADD NEW PAGE
  // ============================================================


  Future<void> openAddNewPage(String sectionTitle) async {
    final String? result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return AddNewPage(
            sectionTitle: sectionTitle,
          );
        },
      ),
    );

    if (result == null || result.trim().isEmpty) return;
    if (!mounted) return;

    setState(() {
      addedItems[sectionTitle]?.add(result);
    });
  }


  // ============================================================
  // BOTTOM BUTTONS
  // ============================================================

  Widget buildBottomButtons(double s) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        15 * s,
        11 * s,
        15 * s,
        13 * s,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 10 * s,
            offset: Offset(0, -3 * s),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 43 * s,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kSubText,
                  side: const BorderSide(color: kBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8 * s),
                  ),
                ),
                child: Text(
                  'BACK',
                  style: TextStyle(
                    fontSize: 12 * s,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 9 * s),

          Expanded(
            child: SizedBox(
              height: 43 * s,
              child: ElevatedButton(
                onPressed: () {
                  // Next step can be connected later.
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Customization saved successfully'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: kOrange.withValues(alpha: 0.30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8 * s),
                  ),
                ),
                child: Text(
                  'NEXT',
                  style: TextStyle(
                    fontSize: 12 * s,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}