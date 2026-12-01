import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'quantitypricing.dart';
import 'package:provider/provider.dart';
import '../user_provider2.dart';
// ============================================================
// COLORS (yahin se saare colors change kar sakte ho)
// ============================================================

const Color kOrange = Color(0xFFFF7900);
const Color kText = Color(0xFF242424);
const Color kHint = Color(0xFF858585);
const Color kBorder = Color(0xFFEAEAEA);

// Page ka light grey background
const Color kPageBg = Color(0xFFE9E9E9);

// ============================================================
// ADD NEW PAGE
// ============================================================

class AddNewPage extends StatefulWidget {
  // Jis card pe "+Add New" click hoga uska title yahan aayega (Toppings, Extra...)
  final String sectionTitle;

  const AddNewPage({super.key, required this.sectionTitle});

  @override
  State<AddNewPage> createState() => _AddNewPageState();
}

class _AddNewPageState extends State<AddNewPage> {
  // Text fields ka data
  final titleController = TextEditingController();
  final priceController = TextEditingController();
  final gstCategoryController = TextEditingController();

  // Selected values
  String selectedFoodType = 'Veg';
  String? selectedGstLiability;
  String? selectedGst;
  bool includeGst = true;
  bool isSubmitting = false;
  @override
  void dispose() {
    titleController.dispose();
    priceController.dispose();
    gstCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Status bar transparent, taaki grey background upar tak dikhe
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        // Status bar se bottom tak grey background
        backgroundColor: kPageBg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- Upar ka chhota grey line ----------
                Center(
                  child: Container(
                    width: 55,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD6D6D6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // ---------- Page Title (Toppings / Extra / ...) ----------
                Center(
                  child: Text(
                    widget.sectionTitle,
                    style: const TextStyle(
                      color: kText,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ---------- Title of Customization ----------
                buildBox(
                  label: 'Title of Customization',
                  isRequired: true,
                  child: buildTextField(
                    controller: titleController,
                    hint: 'Enter Item Name...',
                  ),
                ),

                const SizedBox(height: 17),

                // ---------- Veg / Non Veg ----------
                Row(
                  children: [
                    buildFoodButton('Veg'),
                    const SizedBox(width: 10),
                    buildFoodButton('Non-Veg'),
                  ],
                ),

                const SizedBox(height: 17),

                // ---------- Additional Price ----------
                buildBox(
                  label: 'Additional Price',
                  child: buildTextField(
                    controller: priceController,
                    hint: 'Enter additional price...',
                    keyboardType: TextInputType.number,
                  ),
                ),

                const SizedBox(height: 15),

                // ---------- GST Category ----------
                buildBox(
                  label: 'GST Category',
                  isRequired: true,
                  child: buildTextField(
                    controller: gstCategoryController,
                    hint: 'Enter Name(Restaurant)...',
                  ),
                ),

                const SizedBox(height: 15),

                // ---------- GST Liability ----------
                buildBox(
                  label: 'GST Liability',
                  isRequired: true,
                  child: buildDropdown(
                    value: selectedGstLiability,
                    items: ['Hotspot', 'Restaurant'],
                    onChanged: (value) {
                      setState(() {
                        selectedGstLiability = value;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 15),

                // ---------- GST ----------
                buildBox(
                  label: 'GST',
                  isRequired: true,
                  child: buildDropdown(
                    value: selectedGst,
                    items: ['0%', '5%', '12%', '18%', '28%'],
                    onChanged: (value) {
                      setState(() {
                        selectedGst = value;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // ---------- Checkbox ----------
                buildCheckbox(),

                const SizedBox(height: 40),

                // ---------- Cancel / Submit ----------
                buildBottomButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BOX (shadow wala white box + upar border pe label)
  // ============================================================

  Widget buildBox({
    required String label,
    required Widget child,
    bool isRequired = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Box (label ke liye upar 9 ka gap)
        Container(
          margin: const EdgeInsets.only(top: 7),
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorder, width: 0.7),
            // Ye shadow box ko highlight karti hai
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: child,
        ),

        // Label (box ke border ke upar)
        // Label ka background white hai
        Positioned(
          left: 12,
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            // Label ka white background, border aur rounded shape
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),

            ),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: kText,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  // Red star
                  if (isRequired)
                    const TextSpan(
                      text: '*',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: kText, fontSize: 11),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: kHint, fontSize: 11.5),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    );
  }

  // ============================================================
  // DROPDOWN
  // ============================================================

  Widget buildDropdown({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          hint: const Text(
            'Select',
            style: TextStyle(color: kHint, fontSize: 11.5),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: kHint,
            size: 25,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: const TextStyle(color: kText, fontSize: 12.5),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ============================================================
  // VEG / NON VEG BUTTON
  // ============================================================

  Widget buildFoodButton(String title) {
    // Ye button select hua hai ya nahi
    final bool selected = selectedFoodType == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFoodType = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          // Select hua to black, nahi to white
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: selected ? Colors.black : kBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : kText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CHECKBOX
  // ============================================================

  Widget buildCheckbox() {
    return GestureDetector(
      onTap: () {
        setState(() {
          includeGst = !includeGst;
        });
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Orange checkbox
          Container(
            width: 17,
            height: 17,
            decoration: BoxDecoration(
              color: includeGst ? kOrange : Colors.white,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: kOrange),
            ),
            child: includeGst
                ? const Icon(Icons.check, color: Colors.white, size: 15)
                : null,
          ),

          const SizedBox(width: 8),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This Item price included of GST',
                  style: TextStyle(
                    color: kText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Mark when adding the packed items',
                  style: TextStyle(color: kHint, fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CANCEL & SUBMIT BUTTONS
  // ============================================================

  Widget buildBottomButtons() {
    return Row(
      children: [
        // CANCEL
        Expanded(
          child: SizedBox(
            height: 42,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: kHint,
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFE5E5E5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text(
                'CANCEL',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),

        const SizedBox(width: 13),

        // SUBMIT
        Expanded(
          child: SizedBox(
            height: 42,
            child: ElevatedButton(
              onPressed: submitDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text(
                'SUBMIT',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SUBMIT - check karke title wapas CustomizationPage ko bhejta hai
  // ============================================================


  // SUBMIT - MENU ADDONS API
  Future<void> submitDetails() async {
    if (isSubmitting) return;

    // TITLE VALIDATION
    if (titleController.text.trim().isEmpty) {
      showMessage('Please enter item name');
      return;
    }

    // GST CATEGORY VALIDATION
    if (gstCategoryController.text.trim().isEmpty) {
      showMessage('Please enter GST Category');
      return;
    }

    // GST LIABILITY VALIDATION
    if (selectedGstLiability == null) {
      showMessage('Please select GST Liability');
      return;
    }

    // GST VALIDATION
    if (selectedGst == null) {
      showMessage('Please select GST');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final provider = context.read<UserProvider>();

    final success = await provider.saveMenuAddons(
      otherItem: titleController.text.trim(),

      otherPrice: priceController.text.trim(),

      otherFoodType: selectedFoodType,

      otherGstCategory: gstCategoryController.text.trim(),

      otherGstLiability: selectedGstLiability!,

      otherGst: selectedGst!.replaceAll('%', ''),

      includeItemPrice: includeGst ? 1 : 0,
    );

    if (!mounted) return;

    setState(() {
      isSubmitting = false;
    });

    if (success) {
      debugPrint('Menu Addons Saved Successfully');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const QuantityPricingPage(),
        ),
      );
    } else {
      showMessage(
        provider.addonsErrorMessage ?? 'Add-ons save failed',
      );
    }
  }


  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}