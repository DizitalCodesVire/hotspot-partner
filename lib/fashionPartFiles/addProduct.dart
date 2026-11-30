import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {

  // COLORS
  final Color orange = const Color(0xFFED8023);
  final Color background = const Color(0xFFF4F4F7);
  final Color darkText = const Color(0xFF1B1B1F);
  final Color greyText = const Color(0xFF8A8A94);

  // RESPONSIVE SIZE
  double s(double value) {
    double width = MediaQuery.of(context).size.width;
    return value * (width / 390).clamp(0.85, 1.2);
  }

  double v(double value) {
    double height = MediaQuery.of(context).size.height;
    return value * (height / 890).clamp(0.80, 1.20);
  }

  // IMAGE PICKER
  final ImagePicker picker = ImagePicker();

  List<File> productImages = [];
  int selectedPrimaryImageIndex = 0;

  // CATEGORY AND BRAND
  List<String> categories = ['Dress', 'Top', 'Saree', 'Kurti'];
  List<String> brands = ['Brand A', 'Brand B', 'Brand C'];

  String? selectedCategory;
  String? selectedBrand;

  // TEXT FIELD CONTROLLERS
  final TextEditingController nameController = TextEditingController();
  final TextEditingController sellingController = TextEditingController();
  final TextEditingController mrpController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController skuController = TextEditingController();

  // DISPOSE
  @override
  void dispose() {
    nameController.dispose();
    sellingController.dispose();
    mrpController.dispose();
    stockController.dispose();
    skuController.dispose();
    super.dispose();
  }

  // SHOW MESSAGE
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // CAMERA IMAGE
  Future<void> pickImageFromCamera() async {
    if (productImages.length >= 10) {
      showMessage("Maximum 10 images allowed");
      return;
    }

    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (!mounted) return;

    if (image != null) {
      setState(() {
        productImages.add(File(image.path));
        selectedPrimaryImageIndex = productImages.length - 1;
      });
    }
  }

  // GALLERY MULTIPLE IMAGES
  Future<void> pickImagesFromGallery() async {
    if (productImages.length >= 10) {
      showMessage("Maximum 10 images allowed");
      return;
    }

    final images = await picker.pickMultiImage(
      imageQuality: 85,
    );

    if (!mounted) return;

    if (images.isNotEmpty) {
      int remaining = 10 - productImages.length;

      setState(() {
        productImages.addAll(
          images
              .take(remaining)
              .map((image) => File(image.path)),
        );
      });

      if (images.length > remaining) {
        showMessage("Only 10 images allowed");
      }
    }
  }

  // SHOW IMAGE OPTIONS
  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(s(20)),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            s(20),
            v(25),
            s(20),
            v(45),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Text(
                "Select Image",
                style: TextStyle(
                  fontSize: s(16),
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: v(20)),

              Row(
                children: [

                  // CAMERA
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        pickImageFromCamera();
                      },
                      child: optionItem(
                        Icons.camera_alt_outlined,
                        "Camera",
                      ),
                    ),
                  ),

                  SizedBox(width: s(15)),

                  // GALLERY
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        pickImagesFromGallery();
                      },
                      child: optionItem(
                        Icons.photo_library_outlined,
                        "Gallery",
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: v(15)),
            ],
          ),
        );
      },
    );
  }

  // IMAGE OPTION ITEM
  Widget optionItem(IconData icon, String title) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: v(22),
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(
          color: const Color(0xFFE0E0E6),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: orange,
            size: s(30),
          ),
          SizedBox(height: v(10)),
          Text(
            title,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // DELETE IMAGE
  void removeImage(int index) {
    setState(() {
      productImages.removeAt(index);
      if (productImages.isEmpty) {
        selectedPrimaryImageIndex = 0;
      } else if (selectedPrimaryImageIndex >= productImages.length) {
        selectedPrimaryImageIndex = productImages.length - 1;
      } else if (index < selectedPrimaryImageIndex) {
        selectedPrimaryImageIndex--;
      }
    });
  }

  // MAIN PAGE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      // APP BAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 3,
        scrolledUnderElevation: 3,
        shadowColor: Colors.black.withOpacity(0.25),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xFFE0E0E6),
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: darkText,
            size: s(25),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          'Add Product',
          style: TextStyle(
            color: darkText,
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // PAGE BODY
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            s(15),
            v(17),
            s(15),
            v(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // IMAGE SECTION
              sectionHeader(
                'Products Image & Media',
                'Add high quality images to get better sales',
              ),
              SizedBox(height: v(15)),

              imageBoxes(),

              SizedBox(height: v(15)),

              imageThumbnails(),

              SizedBox(height: v(25)),

              // PRODUCT DETAILS
              sectionHeader(
                'Products Details',
                'Fill your brand details for better sales',
              ),

              SizedBox(height: v(20)),

              // PRODUCT NAME
              labeledBox(
                label: 'Product Name',
                isRequired: true,
                child: textField(
                  nameController,
                  'Enter Product Name...',
                  highlight: true,
                ),
              ),

              SizedBox(height: v(15)),

              // CATEGORY
              labeledBox(
                label: 'Category',
                child: dropdown(
                  categories,
                  selectedCategory,
                      (value) {
                    setState(() {
                      selectedCategory = value;
                    });
                  },
                ),
              ),

              SizedBox(height: v(15)),

              // BRAND
              labeledBox(
                label: 'Brand',
                isRequired: true,
                child: dropdown(
                  brands,
                  selectedBrand,
                      (value) {
                    setState(() {
                      selectedBrand = value;
                    });
                  },
                ),
              ),

              SizedBox(height: v(15)),

              // SELLING PRICE AND MRP
              Row(
                children: [

                  Expanded(
                    child: labeledBox(
                      label: 'Selling Price',
                      child: textField(
                        sellingController,
                        'Enter Price...',
                        isNumber: true,
                      ),
                    ),
                  ),

                  SizedBox(width: s(15)),

                  Expanded(
                    child: labeledBox(
                      label: 'MRP',
                      child: textField(
                        mrpController,
                        'Enter Price...',
                        isNumber: true,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: v(25)),

              // STOCK DETAILS
              sectionHeader('Products Details', null),

              SizedBox(height: v(20)),

              Row(
                children: [
                  Expanded(
                    child: labeledBox(
                      label: 'Stock Quantity',
                      child: textField(
                        stockController,
                        'Enter QTY...',
                        isNumber: true,
                      ),
                    ),
                  ),

                  SizedBox(width: s(15)),

                  Expanded(
                    child: labeledBox(
                      label: 'SKU',
                      child: textField(
                        skuController,
                        'Enter SKU...',
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: v(30)),

              // SUBMIT BUTTON
              submitButton(),
            ],
          ),
        ),
      ),
    );
  }

  // SECTION HEADING
  Widget sectionHeader(String title, String? subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w700,
          ),
        ),

        if (subtitle != null) ...[
          SizedBox(height: v(5)),

          Text(
            subtitle,
            style: TextStyle(
              color: greyText,
              fontSize: s(13),
            ),
          ),
        ],

        SizedBox(height: v(5)),

        Container(
          width: s(50),
          height: v(3),
          decoration: BoxDecoration(
            color: const Color(0xFFFF7417),
            borderRadius: BorderRadius.circular(s(20)),
          ),
        ),
      ],
    );
  }

  // IMAGE BOXES
  Widget imageBoxes() {
    return SizedBox(
      height: v(200),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // PRIMARY IMAGE
          Expanded(
            child: primaryImageBox(),
          ),
          SizedBox(width: s(10)),
          // ADD IMAGE
          Expanded(
            child: addImageBox(),
          ),
        ],
      ),
    );
  }

  // ADD IMAGE BOX
  Widget addImageBox() {
    return GestureDetector(
      onTap: showImageOptions,
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: const Color(0xFFB5B5BE),
          radius: s(10),
        ),
        child: Container(
          width: double.infinity,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(
                Icons.camera_alt_outlined,
                color: orange,
                size: s(40),
              ),

              SizedBox(height: v(10)),

              Text(
                'Add image',
                style: TextStyle(
                  fontSize: s(16),
                  fontWeight: FontWeight.w600,
                  color: darkText,
                ),
              ),

              Text(
                'Up to 10',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w500,
                  color: greyText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PRIMARY IMAGE
  Widget primaryImageBox() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(2)),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: orange,
          width: s(1.3),
        ),
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: s(4),
            offset: Offset(0, v(2)),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(s(10)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // SELECTED PRIMARY IMAGE
            if (productImages.isNotEmpty)
              Image.file(
                productImages[selectedPrimaryImageIndex],
                fit: BoxFit.cover,
              )
            else
              Container(
                color: Colors.white,
              ),
            // PRIMARY IMAGE LABEL
            Positioned(
              top: v(5),
              left: s(5),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(5),
                  vertical: v(3),
                ),

                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(s(5)),
                ),

                child: Text(
                  'Primary Image',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: s(9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // IMAGE THUMBNAILS
  Widget imageThumbnails() {
    if (productImages.isEmpty) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: v(86),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(top: v(6)),
        children: [
          ...List.generate(
            productImages.length,
                (index) {
              return Container(
                width: s(67),
                height: v(76),
                margin: EdgeInsets.only(
                  right: s(10),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // IMAGE THUMBNAIL
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedPrimaryImageIndex = index;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: selectedPrimaryImageIndex == index
                                ? orange
                                : Colors.transparent,
                            width: s(1.2),
                          ),
                          borderRadius: BorderRadius.circular(s(10)),
                        ),

                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(s(9)),

                          child: Image.file(
                            productImages[index],
                            width: s(58),
                            height: v(76),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),

                    // DELETE BUTTON
                    Positioned(
                      right: -s(5),
                      top: -v(5),
                      child: GestureDetector(
                        onTap: () => removeImage(index),
                        child: Container(
                          width: s(21),
                          height: s(21),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            size: s(13),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ADD MORE IMAGES
          if (productImages.length < 10)
            GestureDetector(
              onTap: showImageOptions,

              child: CustomPaint(
                painter: DashedBorderPainter(
                  color: const Color(0xFFB5B5BE),
                  radius: s(10),
                ),

                child: Container(
                  width: s(55),
                  height: v(69),
                  alignment: Alignment.center,

                  child: Text(
                    '+ Add',
                    style: TextStyle(
                      color: orange,
                      fontSize: s(13),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // LABELED TEXT FIELD BOX
  Widget labeledBox({
    required String label,
    required Widget child,
    bool isRequired = false,
  }) {
    return SizedBox(
      height: v(55),
      child: Stack(
        clipBehavior: Clip.none,
        children: [

          // INPUT BOX
          Positioned(
            top: v(10),
            left: 0,
            right: 0,
            bottom: 0,
            child: child,
          ),

          // FLOATING LABEL
          Positioned(
            top: 0,
            left: s(12),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: s(5),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(5)),
              ),
              child: Text.rich(
                TextSpan(
                  text: label,
                  style: TextStyle(
                    fontSize: s(12),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  children: [
                    if (isRequired)
                      const TextSpan(
                        text: '*',
                        style: TextStyle(
                          color: Colors.red,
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

// WHITE BOX
  Widget whiteBox({
    required Widget child,
  }) {
    return Container(
      height: v(45),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: s(7),
            offset: Offset(0, v(3)),
          ),
        ],
      ),
      child: child,
    );
  }

  // TEXT FIELD
  Widget textField(
      TextEditingController controller,
      String hint, {
        bool highlight = false,
        bool isNumber = false,
      }) {
    return whiteBox(
      child: TextField(
        controller: controller,

        keyboardType: isNumber
            ? TextInputType.number
            : TextInputType.text,

        textAlignVertical: TextAlignVertical.center,

        style: TextStyle(
          fontSize: s(13),
          fontWeight: FontWeight.w400,
        ),

        decoration: InputDecoration(
          hintText: hint,

          hintStyle: TextStyle(
            color: greyText,
            fontSize: s(12),
            fontWeight: FontWeight.w400,
          ),

          isDense: true,

          contentPadding: EdgeInsets.symmetric(
            horizontal: s(14),
            vertical: v(13),
          ),

          filled: true,
          fillColor: Colors.white,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(10)),
            borderSide: BorderSide(
              color: highlight
                  ? orange
                  : const Color(0xFFE0E0E6),
              width: 1,
            ),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(10)),
            borderSide: BorderSide(
              color: highlight
                  ? orange
                  : const Color(0xFFE0E0E6),
              width: 1,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(10)),
            borderSide: BorderSide(
              color: orange,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  // DROPDOWN
  Widget dropdown(
      List<String> items,
      String? selected,
      ValueChanged<String?> onChanged,
      ) {
    return whiteBox(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: s(14),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: selected,

            borderRadius: BorderRadius.circular(s(8)),

            hint: Text(
              'Select',
              style: TextStyle(
                color: greyText,
                fontSize: s(12),
                fontWeight: FontWeight.w400,
              ),
            ),

            icon: Icon(
              Icons.keyboard_arrow_down,
              color: const Color(0xFF999999),
              size: s(25),
            ),

            style: TextStyle(
              fontSize: s(13),
              color: darkText,
            ),

            items: items.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              );
            }).toList(),

            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  // SUBMIT BUTTON
  Widget submitButton() {
    return Container(
      width: double.infinity,
      height: v(45),
      decoration: BoxDecoration(
        color: orange,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: orange.withOpacity(0.35),
            blurRadius: s(8),
            offset: Offset(0, v(3)),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(s(10)),
          onTap: () {
            // Add your new page navigation here
          },
          child: Center(
            child: Text(
              'SUBMIT YOUR PRODUCT',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: s(16),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// DASHED BORDER PAINTER
class DashedBorderPainter extends CustomPainter {

  final Color color;
  final double radius;

  DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    const double dashLength = 6;
    const double gapLength = 4;

    for (final metric in path.computeMetrics()) {

      double distance = 0;

      while (distance < metric.length) {

        canvas.drawPath(
          metric.extractPath(
            distance,
            distance + dashLength,
          ),
          paint,
        );

        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color ||
        radius != oldDelegate.radius;
  }
}
