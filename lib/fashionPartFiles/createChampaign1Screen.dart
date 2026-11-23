import 'dart:io';
import 'package:fashion_partner/fashionPartFiles/CreateChampaign2Screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CreateChampaign1Screen extends StatefulWidget {
  const CreateChampaign1Screen({super.key});

  @override
  State<CreateChampaign1Screen> createState() => _CreateChampaign1ScreenState();
}

class _CreateChampaign1ScreenState extends State<CreateChampaign1Screen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F7);

  final ImagePicker picker = ImagePicker();

  int currentStep = 1;
  int selectedCampaignType = 0;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  List<File> campaignImages = [];

  final List<Map<String, dynamic>> campaignTypes = [
    {'name': 'Discount', 'icon': Icons.percent},
    {'name': 'BOGO', 'icon': Icons.card_giftcard_outlined},
    {'name': 'Shipping', 'icon': Icons.local_shipping_outlined},
    {'name': 'Others', 'icon': Icons.more_horiz},
  ];

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;

  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) => value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) => value * (screenHeight / 890).clamp(0.80, 1.20);

  // STEP INDICATOR
  Widget stepIndicator() {
    final List<String> labels = [
      'Basic Details',
      'Offer Details',
      'Publish',
    ];

    return Center(
      child: SizedBox(
        width: s(300),
        height: v(48),
        child: Stack(
          children: [
            // FIRST CONNECTING LINE - ORANGE
            Positioned(
              left: s(62.5),
              top: v(12),
              child: Container(
                width: s(75),
                height: v(2),
                color: const Color(0xFFED8023),
              ),
            ),

            // SECOND CONNECTING LINE - GREY
            Positioned(
              left: s(162.5),
              top: v(12),
              child: Container(
                width: s(75),
                height: v(2),
                color: const Color(0xFFD0D0D0),
              ),
            ),

            // STEPS WITH LABELS
            Row(
              children: List.generate(3, (index) {
                int step = index + 1;
                bool active = currentStep >= step;

                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: s(25),
                        height: v(25),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFED8023)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(s(10)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x1A000000),
                              offset: Offset(0, v(5)),
                              blurRadius: s(5),
                            ),
                          ],
                        ),
                        child: Text(
                          '$step',
                          style: TextStyle(
                            fontSize: s(11),
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : Colors.black,
                          ),
                        ),
                      ),

                      SizedBox(height: v(10)),

                      Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: s(12),
                          height: 1,
                          fontWeight: currentStep == step
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // SECTION HEADING
  Widget sectionHeading(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        SizedBox(height: v(5)),
        Container(
          width: s(50),
          height: v(3),
          decoration: BoxDecoration(
            color: orange,
            borderRadius: BorderRadius.circular(s(20)),
          ),
        ),
      ],
    );
  }

  // CAMPAIGN TYPE
  Widget buildCampaignTypes() {
    return Row(
      children: List.generate(campaignTypes.length, (index) {
        final bool selected = selectedCampaignType == index;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedCampaignType = index;
              });
            },
            child: Container(
              width: s(74),
              height: v(65),
              margin: EdgeInsets.only(
                right: index == 3 ? 0 : s(5),
              ),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFFFF7F0)
                    : Colors.white,
                border: Border.all(
                  color: selected
                      ? orange
                      : const Color(0xFFE5E5E5),
                  width: s(1),
                ),
                borderRadius: BorderRadius.circular(s(10)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    campaignTypes[index]['icon'],
                    color: selected ? orange : Colors.grey.shade700,
                    size: s(20),
                  ),
                  SizedBox(height: v(5)),
                  Text(
                    campaignTypes[index]['name'],
                    style: TextStyle(
                      fontSize: s(13),
                      color: selected ? orange : Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // TEXT FIELD
  Widget buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required int maxLength,
    bool isRequired = false,
    bool multiline = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            TextField(
              controller: controller,
              maxLength: maxLength,
              maxLines: multiline ? 5 : 1,
              minLines: multiline ? 5 : 1,
              style: TextStyle(fontSize: s(14)),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: s(14),
                ),
                counterText: '',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: s(17),
                  vertical: v(14),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(s(10)),
                  borderSide: BorderSide(
                    color: const Color(0xFFE0E0E0),
                    width: s(1),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(s(10)),
                  borderSide: BorderSide(
                    color: orange,
                    width: s(1),
                  ),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),

            Positioned(
              left: s(13),
              top: -v(8),
              child: Container(
                color: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: s(5)),
                child: RichText(
                  text: TextSpan(
                    text: label,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: s(12),
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      if (isRequired)
                        TextSpan(
                          text: ' *',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: s(12),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: v(5)),

        Text(
          '${controller.text.length}/$maxLength',
          style: TextStyle(
            color: Colors.red,
            fontSize: s(12),
          ),
        ),
      ],
    );
  }

// IMAGE SOURCE BOTTOM SHEET
  Future<void> showImageSourceSheet() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (context) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            s(20),
            v(15),
            s(20),
            v(55),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(s(20)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: s(40),
                height: v(4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(s(20)),
                ),
              ),

              SizedBox(height: v(18)),

              Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: s(16),
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: v(20)),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context, ImageSource.gallery);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: v(15),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7F0),
                          borderRadius: BorderRadius.circular(s(10)),
                          border: Border.all(
                            color: orange,
                            width: s(1),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.photo_library_outlined,
                              color: orange,
                              size: s(25),
                            ),
                            SizedBox(height: v(10)),
                            Text(
                              'Gallery',
                              style: TextStyle(
                                fontSize: s(14),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: s(15)),

                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context, ImageSource.camera);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: v(15),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7F0),
                          borderRadius: BorderRadius.circular(s(10)),
                          border: Border.all(
                            color: orange,
                            width: s(1),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.camera_alt_outlined,
                              color: orange,
                              size: s(25),
                            ),
                            SizedBox(height: v(10)),
                            Text(
                              'Camera',
                              style: TextStyle(
                                fontSize: s(14),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (source != null) {
      await pickCampaignImages(source);
    }
  }

// PICK CAMPAIGN IMAGES
  Future<void> pickCampaignImages(ImageSource source) async {
    if (campaignImages.length >= 10) {
      showMessage('Maximum 10 images allowed.');
      return;
    }

    try {
      List<XFile> images = [];

      if (source == ImageSource.gallery) {
        images = await picker.pickMultiImage(
          imageQuality: 85,
        );
      } else {
        final XFile? image = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );

        if (image != null) {
          images = [image];
        }
      }

      if (!mounted || images.isEmpty) return;

      final remaining = 10 - campaignImages.length;

      setState(() {
        campaignImages.addAll(
          images.take(remaining).map((e) => File(e.path)),
        );
      });

      if (images.length > remaining) {
        showMessage('Only 10 images are allowed.');
      }
    } catch (e) {
      showMessage('Unable to select images. Please check permissions.');
    }
  }

  // REMOVE IMAGE
  void removeCampaignImage(int index) {
    setState(() {
      campaignImages.removeAt(index);
    });
  }

  // IMAGE UPLOAD BOX
  Widget buildImageUploadBox() {
    return GestureDetector(
      onTap: showImageSourceSheet,
      child: Container(
        width: double.infinity,
        height: v(130),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          border: Border.all(
            color: const Color(0xFFCCCCCC),
            style: BorderStyle.solid,
            width: s(1),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              color: orange,
              size: s(30),
            ),
            SizedBox(height: v(5)),
            Text(
              'Add Image',
              style: TextStyle(
                fontSize: s(15),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Up to 10',
              style: TextStyle(
                fontSize: s(14),
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SELECTED IMAGES
  Widget buildSelectedImages() {
    if (campaignImages.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: v(75),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: campaignImages.length,
        itemBuilder: (context, index) {
          return Container(
            width: s(65),
            margin: EdgeInsets.only(right: s(9)),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(s(10)),
                  child: Image.file(
                    campaignImages[index],
                    width: s(60),
                    height: v(65),
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: -v(5),
                  right: 0,
                  child: GestureDetector(
                    onTap: () => removeCampaignImage(index),
                    child: Container(
                      padding: EdgeInsets.all(s(3)),
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: s(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(fontSize: s(13)),
        ),
      ),
    );
  }

  void nextStep() {
    if (currentStep == 1) {
      if (titleController.text.trim().isEmpty) {
        showMessage('Please enter campaign title.');
        return;
      }
    }

    if (currentStep < 3) {
      setState(() {
        currentStep++;
      });
    } else {
      showMessage('Campaign created successfully.');
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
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
          onPressed: () {
            if (currentStep > 1) {
              setState(() {
                currentStep--;
              });
            } else {
              Navigator.pop(context);
            }
          },
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(25),
          ),
        ),
        titleSpacing: 0,
        title: Text(
          'Create Campaign',
          style: TextStyle(
            fontSize: s(16),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: s(15)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: v(15)),

                  // STEP INDICATOR - NOW SCROLLABLE
                  stepIndicator(),

                  SizedBox(height: v(20)),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(s(15)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(10)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: s(8),
                          offset: Offset(0, v(3)),
                        ),
                      ],
                    ),
                    child: currentStep == 1
                        ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sectionHeading('Campaign Type'),
                        SizedBox(height: v(20)),
                        buildCampaignTypes(),
                        SizedBox(height: v(20)),

                        buildInputField(
                          label: 'Campaign Title',
                          hint: 'e.g. Flat 50% Off on Women wear...',
                          controller: titleController,
                          maxLength: 60,
                          isRequired: true,
                        ),

                        SizedBox(height: v(15)),

                        buildInputField(
                          label: 'Description',
                          hint: 'Add campaign description...',
                          controller: descriptionController,
                          maxLength: 60,
                          multiline: true,
                        ),

                        // REDUCED GAP
                        SizedBox(height: v(8)),

                        sectionHeading('Campaign Banner Images'),

                        SizedBox(height: v(12)),

                        if (campaignImages.isEmpty)
                          buildImageUploadBox()
                        else ...[
                          buildSelectedImages(),
                          SizedBox(height: v(12)),
                          if (campaignImages.length < 10)
                            buildImageUploadBox(),
                        ],
                      ],
                    )
                        : Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: v(55),
                        ),
                        child: Text(
                          currentStep == 2
                              ? 'Offer Details'
                              : 'Publish Campaign',
                          style: TextStyle(
                            fontSize: s(17),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: v(15)),
                ],
              ),
            ),
          ),

          // BOTTOM BUTTON - FIXED
          Container(
            width: double.infinity,
            color: background,
            padding: EdgeInsets.fromLTRB(
              s(15),
              v(15),
              s(15),
              v(60),
            ),
            child: SizedBox(
              height: v(45),
              child: ElevatedButton(
                onPressed: (){
                  Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const CreateChampaign2Screen(),
                  ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),
                child: Text(
                  currentStep == 3 ? 'PUBLISH' : 'NEXT',
                  style: TextStyle(
                    fontSize: s(16),
                    fontWeight: FontWeight.w700,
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
