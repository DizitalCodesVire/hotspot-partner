import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../user_provider.dart';
import 'dart:io';
// ---------------------------------------------------------
// Colors (_ lagane se ye sirf is file me chalte hain)
// ---------------------------------------------------------
const Color _orange = Color(0xFFF08A24);
const Color _dark = Color(0xFF222222);
const Color _grey = Color(0xFF777777);
const Color _border = Color(0xFFE0E0E0);
const Color _pageBg = Color(0xFFF3F3F3); // poore page ka light grey background
const Color _tabFill = Color(0xFFEEEBEA); // unselected tab ka fill
const Color _tabBorder = Color(0xFFDDD7D3); // unselected tab ka border

// Saare boxes ka shadow (ubhra hua look) - yahan se badlo, sab me badlega
const List<BoxShadow> _shadow = [
  BoxShadow(
    color: Color(0x22000000),
    blurRadius: 6,
    offset: Offset(0, 3),
  ),
];

class RestaurantInfo extends StatefulWidget {
  const RestaurantInfo({super.key});

  @override
  State<RestaurantInfo> createState() => _RestaurantInfoState();
}

class _RestaurantInfoState extends State<RestaurantInfo> {
  // ---------------------------------------------------------
  // Data
  // ---------------------------------------------------------
  // TextField Controllers
  final TextEditingController ownerController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();

  final TextEditingController restaurantNameController =
  TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  final TextEditingController openingTimeController =
  TextEditingController();
  final TextEditingController closingTimeController =
  TextEditingController();

// Image Picker
  final ImagePicker _imagePicker = ImagePicker();

  XFile? restaurantImage;
  XFile? restaurantLogo;
  int selectedTab = 0; // 0 = Restaurant, 1 = Home Made, 2 = Tiffin Service
  final List<String> tabs = ['Restaurant', 'Home Made', 'Tiffin Service'];

  final List<String> allDays = [
    'Sunday', 'Monday', 'Tuesday', 'Wednesday',
    'Thursday', 'Friday', 'Saturday',
  ];
  final Set<String> selectedDays = {};

  final List<String> states = ['Uttar Pradesh', 'Delhi', 'Maharashtra'];
  final List<String> cities = ['Lucknow', 'Delhi', 'Mumbai'];
  String? selectedState;
  String? selectedCity;

  bool openingIsAm = true;
  bool closingIsAm = false;
// Password show / hide
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  // Screen ki size
  double get width => MediaQuery.of(context).size.width;
  double get height => MediaQuery.of(context).size.height;

  // ---------------------------------------------------------
  // POORA PAGE
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar bhi light grey
      value: const SystemUiOverlayStyle(
        statusBarColor: _pageBg,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: buildAppBar(),
        body: Column(
          children: [
            buildTabs(),

            // Beech ka form (scroll hoga)
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // ---------- Owner Details ----------
                    buildHeading('Owner Details'),

                    buildTextField(
                      'Owner Name',
                      'Enter Owner Name...',
                      Icons.person_outline,
                      controller: ownerController,
                    ),

                    buildTextField(
                      'Mobile Number',
                      '+91 98765 43210',
                      Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      controller: mobileController,
                    ),

                    buildTextField(
                      'Email Id',
                      'Enter email id...',
                      Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      controller: emailController,
                    ),

                    // ---------- Password ----------
                    buildPasswordField(
                      'Password',
                      'Enter password...',
                      _obscurePassword,
                          (value) {
                        setState(() => _obscurePassword = value);
                      },
                      controller: passwordController,
                    ),

                    // ---------- Confirm Password ----------
                    buildPasswordField(
                      'Confirm Password',
                      'Enter confirm password...',
                      _obscureConfirmPassword,
                          (value) {
                        setState(() => _obscureConfirmPassword = value);
                      },
                      controller: confirmPasswordController,
                    ),

                    // ---------- Address Details ----------
                    buildHeading('Address Details'),

                    buildTextField(
                      'Restaurant Name',
                      'Write Restaurant Name...',
                      Icons.storefront_outlined,
                      controller: restaurantNameController,
                    ),

                    buildTextField(
                      'Restaurant Location',
                      'Enter Restaurant Location...',
                      Icons.location_on_outlined,
                      controller: locationController,
                    ),

                    buildTextField(
                      'Address',
                      'Enter Address...',
                      Icons.home_outlined,
                      controller: addressController,
                    ),

                    buildDropdown(
                      'State',
                      'Select your State',
                      selectedState,
                      states,
                          (value) {
                        setState(() => selectedState = value);
                      },
                    ),

                    buildDropdown(
                      'City',
                      'Select your City',
                      selectedCity,
                      cities,
                          (value) {
                        setState(() => selectedCity = value);
                      },
                    ),

                    // ---------- Working Days ----------
                    buildHeading(
                      'Working Days',
                      trailing: GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selectedDays.length == allDays.length) {
                              selectedDays.clear();
                            } else {
                              selectedDays.addAll(allDays);
                            }
                          });
                        },
                        child: Text(
                          'Select All',
                          style: TextStyle(
                            fontSize: width * 0.032,
                            fontWeight: FontWeight.w600,
                            color: _orange,
                          ),
                        ),
                      ),
                    ),

                    buildWorkingDays(),

                    // ---------- Upload boxes ----------
                    // Home Made (tab 1) me ye dono nahi dikhenge
                    if (selectedTab != 1) ...[
                      SizedBox(height: height * 0.025),
                      buildUploadBox('Upload your store Photo'),
                      buildUploadBox('Upload your Brand Logo'),
                    ],

                    // ---------- Timing ----------
                    buildHeading('Opening and Closing Timing'),

                    buildTimeRow(
                      'Opening Time',
                      'Enter Opening Time',
                      openingIsAm,
                          (isAm) {
                        setState(() => openingIsAm = isAm);
                      },
                      controller: openingTimeController,
                    ),

                    buildTimeRow(
                      'Closing Time',
                      'Enter Closing Time',
                      closingIsAm,
                          (isAm) {
                        setState(() => closingIsAm = isAm);
                      },
                      controller: closingTimeController,
                    ),

                    SizedBox(height: height * 0.01),
                  ],

                ),
              ),
            ),

            buildSaveButton(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // AppBar (light grey, shadow nahi)
  // ---------------------------------------------------------
  PreferredSizeWidget buildAppBar() {
    return AppBar(
      backgroundColor: _pageBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Row(
        children: [
          SizedBox(width: width * 0.05),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.arrow_back, color: _dark, size: width * 0.065),
          ),
          SizedBox(width: width * 0.06),
          Text(
            'Restaurant Info',
            style: TextStyle(
              fontSize: width * 0.044,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 3 TABS (folder jaisa shape + orange line)
  // Shape _TabsPainter banata hai (neeche file me hai),
  // yahan sirf text aur tap lagaya hai
  // ---------------------------------------------------------
  Widget buildTabs() {
    final double tabH = height * 0.055; // tabs ki unchai
    final double left = width * 0.06; // pehle tab se pehle ki khaali jagah
    final double tabW = width * 0.28; // ek tab ki chaudai
    final double slope = width * 0.04; // tab ki side ka tirchhapan

    return Padding(
      padding: EdgeInsets.only(top: height * 0.015),
      child: SizedBox(
        width: double.infinity,
        height: tabH,
        child: Stack(
          children: [
            // 1. Shape + orange line
            Positioned.fill(
              child: CustomPaint(
                painter: _TabsPainter(
                  selected: selectedTab,
                  count: tabs.length,
                  left: left,
                  tabW: tabW,
                  slope: slope,
                ),
              ),
            ),

            // 2. Text + click
            for (int i = 0; i < tabs.length; i++)
              Positioned(
                left: left + i * tabW,
                width: tabW,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => selectedTab = i),
                  child: Center(
                    child: Text(
                      tabs[i],
                      style: TextStyle(
                        fontSize: width * 0.03,
                        fontWeight: FontWeight.w600,
                        color: selectedTab == i ? _orange : Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // Heading: black text + neeche chhoti orange line
  // (trailing me "Select All" jaisa kuch laga sakte ho)
  // ---------------------------------------------------------
  Widget buildHeading(String text, {Widget? trailing}) {
    return Padding(
      padding: EdgeInsets.only(top: height * 0.02, bottom: height * 0.02),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: height * 0.005),
              // Orange line
              Container(
                width: width * 0.09,
                height: 2.5,
                decoration: BoxDecoration(
                  color: _orange,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // White box ka design (shadow + radius + border)
  // Text field, dropdown, working days, upload - sab yahi use karte hain
  // ---------------------------------------------------------
  BoxDecoration buildBoxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(width * 0.02),
      border: Border.all(color: _border),
      boxShadow: _shadow,
    );
  }

  // ---------------------------------------------------------
  // White box + border par baitha hua white label
  // ---------------------------------------------------------
  Widget buildBox(String label, Widget child) {
    return Stack(
      clipBehavior: Clip.none, // taaki label box se thoda bahar dikh sake
      children: [
        // 1. White box
        Container(
          width: double.infinity,
          decoration: buildBoxDecoration(),
          child: child,
        ),

        // 2. Label (white background + radius)
        Positioned(
          left: width * 0.035,
          top: -width * 0.02, // label upar/neeche karna ho to ye badlo
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: width * 0.015),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(width * 0.01),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: width * 0.03,
                fontWeight: FontWeight.w600,
                color: _dark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Text field ka design (border box me hai, isliye yahan nahi)
  InputDecoration inputDecoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: width * 0.032, color: _grey),
      prefixIcon:
      icon == null ? null : Icon(icon, color: _orange, size: width * 0.05),
      isDense: true,
      border: InputBorder.none,
      contentPadding: EdgeInsets.symmetric(
        vertical: height * 0.017,
        horizontal: width * 0.03,
      ),
    );
  }

  // ---------------------------------------------------------
  // Text field
  // ---------------------------------------------------------
  Widget buildTextField(
      String label,
      String hint,
      IconData icon, {
        TextInputType? keyboardType,
        TextEditingController? controller,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.025),
      child: buildBox(
        label,
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(
            fontSize: width * 0.033,
            color: _dark,
          ),
          decoration: inputDecoration(hint, icon: icon),
        ),
      ),
    );
  }
// ---------------------------------------------------------
// Password Text Field
// ---------------------------------------------------------
  Widget buildPasswordField(
      String label,
      String hint,
      bool obscureText,
      ValueChanged<bool> onVisibilityChanged, {
        TextEditingController? controller,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.025),
      child: buildBox(
        label,
        TextField(
          controller: controller,
          obscureText: obscureText,
          style: TextStyle(
            fontSize: width * 0.033,
            color: _dark,
          ),
          decoration: inputDecoration(hint).copyWith(
            prefixIcon: Icon(
              Icons.lock_outline,
              color: _orange,
              size: width * 0.05,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                onVisibilityChanged(!obscureText);
              },
              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _grey,
                size: width * 0.05,
              ),
            ),
          ),
        ),
      ),
    );
  }
  // ---------------------------------------------------------
  // Dropdown (State / City)
  // ---------------------------------------------------------

  Widget buildDropdown(
      String label,
      String hint,
      String? value,
      List<String> items,
      ValueChanged<String?> onChanged,
      ) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.025),
      child: buildBox(
        label,
        InkWell(
          onTap: () {
            showSelectionBottomSheet(
              label,
              value,
              items,
              onChanged,
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.03,
              vertical: height * 0.017,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? hint,
                    style: TextStyle(
                      fontSize: width * 0.032,
                      color: value == null ? _grey : _dark,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: _grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> showSelectionBottomSheet(
      String label,
      String? selectedValue,
      List<String> items,
      ValueChanged<String?> onChanged,
      ) async {

    String? tempSelectedValue = selectedValue;

    final TextEditingController searchController =
    TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {

        return StatefulBuilder(
          builder: (context, setModalState) {

            final filteredItems = items.where((item) {
              return item.toLowerCase().contains(
                searchController.text.toLowerCase(),
              );
            }).toList();

            return Container(
              height: height * 0.82,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [

                    SizedBox(height: height * 0.015),

                    Container(
                      width: width * 0.12,
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    SizedBox(height: height * 0.025),

                    // TITLE
                    Text(
                      'Select your $label',
                      style: TextStyle(
                        fontSize: width * 0.038,
                        fontWeight: FontWeight.w600,
                        color: _dark,
                      ),
                    ),

                    SizedBox(height: height * 0.025),

                    // SEARCH BOX
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.05,
                      ),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setModalState(() {});
                        },
                        style: TextStyle(
                          fontSize: width * 0.032,
                          color: _dark,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search $label...',
                          hintStyle: TextStyle(
                            fontSize: width * 0.03,
                            color: Colors.grey,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            size: width * 0.045,
                            color: _grey,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: height * 0.012,
                          ),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(
                              color: _border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(
                              color: _border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(
                              color: _orange,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.012),

                    // STATE / CITY LIST
                    Expanded(
                      child: filteredItems.isEmpty
                          ? Center(
                        child: Text(
                          'No $label found',
                          style: TextStyle(
                            fontSize: width * 0.032,
                            color: _grey,
                          ),
                        ),
                      )
                          : ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.035,
                        ),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {

                          final item = filteredItems[index];

                          final isSelected =
                              tempSelectedValue == item;

                          return InkWell(

                            onTap: () {
                              // Selected State / City ko parent screen par update karein
                              onChanged(item);

                              // Bottom Sheet automatically close karein
                              Navigator.pop(sheetContext);
                            },

                            child: SizedBox(
                              height: height * 0.055,
                              child: Row(
                                children: [

                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        fontSize: width * 0.032,
                                        color: _dark,
                                      ),
                                    ),
                                  ),

                                  // CHECKBOX
                                  Container(
                                    width: width * 0.045,
                                    height: width * 0.045,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? _orange
                                          : Colors.white,
                                      borderRadius:
                                      BorderRadius.circular(3),
                                      border: Border.all(
                                        color: isSelected
                                            ? _orange
                                            : _border,
                                      ),
                                    ),
                                    child: isSelected
                                        ? Icon(
                                      Icons.check,
                                      size: width * 0.035,
                                      color: Colors.white,
                                    )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    searchController.dispose();
  }



  // ---------------------------------------------------------
  // Working Days (white box ke andar, 2 column)
  // ---------------------------------------------------------
  Widget buildWorkingDays() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.03),
      decoration: buildBoxDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pehle 4 din left me
          Expanded(
            child: Column(
              children: allDays.sublist(0, 4).map(buildDay).toList(),
            ),
          ),
          // Baaki 3 din right me
          Expanded(
            child: Column(
              children: allDays.sublist(4).map(buildDay).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Ek din = checkbox + naam
  Widget buildDay(String day) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.008),
      child: Row(
        children: [
          Checkbox(
            value: selectedDays.contains(day),
            activeColor: _orange,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: (checked) {
              setState(() {
                if (checked == true) {
                  selectedDays.add(day);
                } else {
                  selectedDays.remove(day);
                }
              });
            },
          ),
          SizedBox(width: width * 0.01),
          Text(
            day,
            style: TextStyle(fontSize: width * 0.033, color: _dark),
          ),
        ],
      ),
    );
  }
// Image select karna
  Future<void> pickRestaurantImage(bool isLogo) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();

      // Maximum 200 KB
      if (bytes.length > 200 * 1024) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image size 200 KB se kam honi chahiye'),
          ),
        );
        return;
      }

      setState(() {
        if (isLogo) {
          restaurantLogo = pickedFile;
        } else {
          restaurantImage = pickedFile;
        }
      });
    } catch (e) {
      debugPrint('Image Picker Error: $e');
    }
  }

// Image ko Base64 me convert karna
  Future<String> imageToBase64(XFile image) async {
    final bytes = await image.readAsBytes();

    final extension = image.name.split('.').last.toLowerCase();

    String mimeType = 'image/jpeg';

    if (extension == 'png') {
      mimeType = 'image/png';
    } else if (extension == 'webp') {
      mimeType = 'image/webp';
    }

    return 'data:$mimeType;base64,${base64Encode(bytes)}';
  }
  // ---------------------------------------------------------
  // Upload box (white + shadow)
  // ---------------------------------------------------------
  Widget buildUploadBox(String title) {
    final bool isLogo = title == 'Upload your Brand Logo';

    final XFile? selectedImage =
    isLogo ? restaurantLogo : restaurantImage;

    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.025),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: width * 0.034,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: height * 0.003),
          Text(
            '(Max File size 200kb)',
            style: TextStyle(
              fontSize: width * 0.026,
              color: _grey,
            ),
          ),
          SizedBox(height: height * 0.012),

          GestureDetector(
            onTap: () => pickRestaurantImage(isLogo),
            child: Container(
              width: width * 0.2,
              height: width * 0.2,
              decoration: buildBoxDecoration(),
              child: selectedImage == null
                  ? Icon(
                Icons.file_upload_outlined,
                color: _orange,
                size: width * 0.07,
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(width * 0.02),
                child: Image.file(
                  File(selectedImage.path),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // Time box + AM / PM radio
  // ---------------------------------------------------------
  Widget buildTimeRow(
      String label,
      String hint,
      bool isAm,
      ValueChanged<bool> onChanged, {
        TextEditingController? controller,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.025),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: buildBox(
              label,
              TextField(
                controller: controller,
                keyboardType: TextInputType.datetime,
                style: TextStyle(
                  fontSize: width * 0.033,
                  color: _dark,
                ),
                decoration: inputDecoration(hint),
              ),
            ),
          ),
          SizedBox(width: width * 0.04),
          buildRadio('AM', isAm, () => onChanged(true)),
          SizedBox(width: width * 0.03),
          buildRadio('PM', !isAm, () => onChanged(false)),
        ],
      ),
    );
  }

  // Gol radio button + text
  Widget buildRadio(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? _orange : _grey,
            size: width * 0.05,
          ),
          SizedBox(width: width * 0.01),
          Text(
            label,
            style: TextStyle(fontSize: width * 0.033, color: _dark),
          ),
        ],
      ),
    );
  }
// Time ko 24-hour format me convert karna
  String convertTimeTo24Hour(String time, bool isAm) {
    final parts = time.trim().split(':');

    if (parts.length != 2) {
      return '';
    }

    int? hour = int.tryParse(parts[0]);
    int? minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 1 ||
        hour > 12 ||
        minute < 0 ||
        minute > 59) {
      return '';
    }

    if (isAm) {
      if (hour == 12) hour = 0;
    } else {
      if (hour != 12) hour += 12;
    }

    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

// SAVE RESTAURANT INFORMATION API
  Future<void> saveRestaurantInfo() async {
    // Required fields validation
    if (ownerController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty ||
        restaurantNameController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
        ),
      );
      return;
    }

    // Password validation
    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password aur Confirm Password match nahi karte'),
        ),
      );
      return;
    }

    // Working days validation
    if (selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select working days'),
        ),
      );
      return;
    }

    // Both images mandatory
    if (restaurantImage == null || restaurantLogo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restaurant Photo aur Brand Logo select karein'),
        ),
      );
      return;
    }

    // Time validation
    final openingTime = convertTimeTo24Hour(
      openingTimeController.text,
      openingIsAm,
    );

    final closingTime = convertTimeTo24Hour(
      closingTimeController.text,
      closingIsAm,
    );

    if (openingTime.isEmpty || closingTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid time, jaise 10:30'),
        ),
      );
      return;
    }

    try {
      // Images ko Base64 me convert karna
      final restaurantImageBase64 =
      await imageToBase64(restaurantImage!);

      final restaurantLogoBase64 =
      await imageToBase64(restaurantLogo!);

      // Days ko API ke required string format me bhejna
      final days = "['${allDays.where(selectedDays.contains).join("','")}']";

      final provider = context.read<UserProvider>();

      final success = await provider.saveRestaurantInformation(
        restaurantName: restaurantNameController.text.trim(),
        contact: mobileController.text.trim(),
        password: passwordController.text,
        passwordConfirmation: confirmPasswordController.text,
        owner: ownerController.text.trim(),
        email: emailController.text.trim(),
        days: days,
        openingTime: openingTime,
        closingTime: closingTime,

        // Static State aur City IDs
        state: 1,
        city: 3,

        // Lucknow coordinates
        latitude: '26.8467',
        longitude: '80.9462',

        // Location aur Address ko ek saath bhejna
        restaurantAddress:
        '${locationController.text.trim()}, ${addressController.text.trim()}',

        restaurantImage: restaurantImageBase64,
        restaurantLogo: restaurantLogoBase64,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Restaurant Information successfully saved'
                : provider.restaurantInfoErrorMessage ??
                'Restaurant information save failed',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }
  // ---------------------------------------------------------
  // Neeche ka Save button (fixed)
  // ---------------------------------------------------------
  Widget buildSaveButton() {
    final provider = context.watch<UserProvider>();

    return Container(
      color: _pageBg,
      padding: EdgeInsets.fromLTRB(
        width * 0.05,
        height * 0.01,
        width * 0.05,
        height * 0.02,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: height * 0.06,
          child: ElevatedButton(
            onPressed: provider.isRestaurantInfoLoading
                ? null
                : saveRestaurantInfo,
            style: ElevatedButton.styleFrom(
              backgroundColor: _orange,
              elevation: 6,
              shadowColor: Colors.black54,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(width * 0.025),
              ),
            ),
            child: provider.isRestaurantInfoLoading
                ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : Text(
              'Save',
              style: TextStyle(
                fontSize: width * 0.04,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
  // Controllers dispose karna
  @override
  void dispose() {
    ownerController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    restaurantNameController.dispose();
    locationController.dispose();
    addressController.dispose();

    openingTimeController.dispose();
    closingTimeController.dispose();

    super.dispose();
  }
}

// ---------------------------------------------------------
// TABS KA SHAPE (folder jaisa) - ise samajhne ki zarurat nahi
//
// 1. Jo tab selected nahi hain unko halka fill + halka border se banata hai
// 2. Orange line: left se tab tak, phir selected tab ki curve,
//    phir right tak. Isse selected tab ka neeche ka hissa khula dikhta hai
// ---------------------------------------------------------
class _TabsPainter extends CustomPainter {
  final int selected; // kaun sa tab selected hai
  final int count; // kitne tabs hain
  final double left; // pehle tab se pehle ki jagah
  final double tabW; // ek tab ki chaudai
  final double slope; // side ka tirchhapan

  _TabsPainter({
    required this.selected,
    required this.count,
    required this.left,
    required this.tabW,
    required this.slope,
  });

  // Ek tab ka outline: neeche-left se upar, seedha, phir neeche-right tak
  Path tabShape(int i, double bottom) {
    final double x = left + i * tabW;
    const double top = 1;

    final path = Path();
    path.moveTo(x, bottom);
    path.cubicTo(x + slope * 0.6, bottom, x + slope * 0.4, top, x + slope, top);
    path.lineTo(x + tabW - slope, top);
    path.cubicTo(x + tabW - slope * 0.4, top, x + tabW - slope * 0.6, bottom,
        x + tabW, bottom);
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double bottom = size.height - 1;

    // 1. Unselected tabs
    final fillPaint = Paint()..color = _tabFill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _tabBorder;

    for (int i = 0; i < count; i++) {
      if (i == selected) continue;
      final path = tabShape(i, bottom)..close();
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, borderPaint);
    }

    // 2. Orange line (selected tab ke upar se guzarti hui)
    final orangePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round
      ..color = _orange;

    final orangePath = Path();
    orangePath.moveTo(0, bottom);
    orangePath.lineTo(left + selected * tabW, bottom);
    orangePath.extendWithPath(tabShape(selected, bottom), Offset.zero);
    orangePath.lineTo(size.width, bottom);

    canvas.drawPath(orangePath, orangePaint);
  }

  @override
  bool shouldRepaint(covariant _TabsPainter oldDelegate) {
    return oldDelegate.selected != selected;
  }
}