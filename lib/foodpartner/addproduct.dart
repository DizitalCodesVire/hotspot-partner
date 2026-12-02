
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'fooddetails.dart';
import '../user_provider.dart';

const Color kOrange = Color(0xFFFF7900);
const Color kText = Color(0xFF242424);
const Color kSubText = Color(0xFF858585);
const Color kBorder = Color(0xFFE0E0E0);

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final ImagePicker _picker = ImagePicker();

  int currentStep = 1;
  bool _isUploading = false;

  // PRIMARY IMAGE
  XFile? primaryImage;

  // THUMBNAIL IMAGES
  final List<XFile> uploadedImages = [];

  // VIDEO
  XFile? selectedVideo;

  double getScale(BuildContext context) {
    return (MediaQuery.of(context).size.width / 390)
        .clamp(0.82, 1.15)
        .toDouble();
  }
  Future<ImageSource?> chooseImageSource() async {
    return await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: kOrange),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: kOrange),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }
  // =====================================================
  // PRIMARY IMAGE PICKER (ONLY ONE IMAGE)
  // =====================================================

  Future<void> pickPrimaryImage() async {
    if (primaryImage != null) return;

    try {
      final ImageSource? source = await chooseImageSource();

      if (source == null) return;

      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          primaryImage = image;
        });
      }
    } catch (e) {
      debugPrint('Primary Image Picker Error: $e');
      showMessage('Unable to select primary image');
    }
  }

  // =====================================================
  // THUMBNAIL IMAGE PICKER (MAXIMUM 9)
  // =====================================================

  Future<void> pickImages() async {
    final int remaining = 9 - uploadedImages.length;

    if (remaining <= 0) {
      showMessage('Maximum 10 images allowed including primary image');
      return;
    }

    try {
      final ImageSource? source = await chooseImageSource();

      if (source == null) return;

      if (source == ImageSource.camera) {
        // CAMERA SE EK IMAGE
        final XFile? image = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );

        if (image != null) {
          setState(() {
            uploadedImages.add(image);
          });
        }
      } else {
        // GALLERY SE MULTIPLE IMAGES
        final List<XFile> images = await _picker.pickMultiImage(
          imageQuality: 85,
        );

        if (images.isNotEmpty) {
          setState(() {
            uploadedImages.addAll(images.take(remaining));
          });

          if (images.length > remaining) {
            showMessage(
              'Maximum 10 images allowed including primary image',
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Image Picker Error: $e');
      showMessage('Unable to select images');
    }
  }

  // =====================================================
  // DELETE THUMBNAIL IMAGE
  // =====================================================

  void handleThumbnailDelete(int index) {
    setState(() {
      uploadedImages.removeAt(index);
    });
  }

  // =====================================================
  // VIDEO PICKER
  // =====================================================

  Future<void> pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 2),
      );

      if (video != null) {
        setState(() {
          selectedVideo = video;
        });
      }
    } catch (e) {
      showMessage('Unable to select video');
    }
  }

  void removeVideo() {
    setState(() {
      selectedVideo = null;
    });
  }

  // =====================================================
  // SNACKBAR
  // =====================================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: kText,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =====================================================
  // STEP NAVIGATION
  // =====================================================

  Future<void> nextStep() async {
    debugPrint('NEXT clicked');
    debugPrint('Primary image: ${primaryImage?.path}');
    debugPrint('Thumbnail images: ${uploadedImages.length}');

    if (_isUploading) return;

    // PRIMARY IMAGE REQUIRED
    if (primaryImage == null) {
      showMessage('Please add primary image');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    final userProvider = Provider.of<UserProvider>(
      context,
      listen: false,
    );

    // PRIMARY IMAGE FIRST, THEN THUMBNAIL IMAGES
    final List<XFile> allImages = [
      primaryImage!,
      ...uploadedImages,
    ];

    debugPrint('Total images sent to Provider: ${allImages.length}');

    final success = await userProvider.uploadMenuImages(
      images: allImages,
      video: selectedVideo,
    );

    if (!mounted) return;

    setState(() {
      _isUploading = false;
    });

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const FoodDetailsPage(),
        ),
      );
    } else {
      showMessage(
        userProvider.errorMessage ?? 'Image upload failed',
      );
    }
  }

  void previousStep() {
    if (currentStep > 1) {
      setState(() => currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  // =====================================================
  // MAIN SCREEN
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final s = getScale(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(54 * s),
        child: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: kText,
              size: 25 * s,
            ),
            onPressed: previousStep,
          ),
          title: Text(
            'Add New Items',
            style: TextStyle(
              color: kText,
              fontSize: 18 * s,
              fontWeight: FontWeight.w700,
            ),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: Color(0xFFF0F0F0)),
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
                  16 * s,
                  14 * s,
                  16 * s,
                  20 * s,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildStepIndicator(s),

                    SizedBox(height: 20 * s),

                    Text(
                      'Item Image & Media',
                      style: TextStyle(
                        fontSize: 17 * s,
                        fontWeight: FontWeight.w800,
                        color: kText,
                      ),
                    ),

                    SizedBox(height: 2 * s),

                    Text(
                      'Upload high quality images to get better sales',
                      style: TextStyle(
                        fontSize: 13 * s,
                        color: kSubText,
                      ),
                    ),

                    SizedBox(height: 3 * s),
                    orangeUnderline(s),
                    SizedBox(height: 17 * s),

                    // PRIMARY IMAGE
                    buildImageSection(s),

                    SizedBox(height: 15 * s),

                    // THUMBNAIL IMAGES
                    buildImageThumbnails(s),

                    SizedBox(height: 22 * s),

                    Text(
                      'Add Video',
                      style: TextStyle(
                        fontSize: 18 * s,
                        fontWeight: FontWeight.w800,
                        color: kText,
                      ),
                    ),

                    Text(
                      'Add best quality Video to get better sales',
                      style: TextStyle(
                        fontSize: 13 * s,
                        color: kSubText,
                      ),
                    ),

                    SizedBox(height: 3 * s),
                    orangeUnderline(s),
                    SizedBox(height: 17 * s),

                    buildVideoSection(s),

                    if (selectedVideo != null)
                      Padding(
                        padding: EdgeInsets.only(top: 10 * s),
                        child: buildSelectedVideo(s),
                      ),

                    SizedBox(height: 15 * s),
                  ],
                ),
              ),
            ),

            buildBottomButtons(s),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // STEP INDICATOR
  // =====================================================

  Widget buildStepIndicator(double s) {
    return Row(
      children: List.generate(5, (index) {
        final step = index + 1;
        final active = step == currentStep;
        final completed = step < currentStep;

        return Expanded(
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 30 * s,
                height: 30 * s,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active || completed ? kOrange : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active || completed
                        ? kOrange
                        : const Color(0xFFDADADA),
                    width: active ? 2.2 * s : 1.5 * s,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: active
                          ? kOrange.withValues(alpha: 0.32)
                          : Colors.black.withValues(alpha: 0.09),
                      blurRadius: active ? 10 * s : 5 * s,
                      spreadRadius: active ? 1.5 * s : 0,
                      offset: Offset(0, active ? 4 * s : 2 * s),
                    ),
                  ],
                ),
                child: Text(
                  '$step',
                  style: TextStyle(
                    fontSize: 16 * s,
                    fontWeight: FontWeight.w700,
                    color: active || completed ? Colors.white : kText,
                  ),
                ),
              ),
              if (index != 4)
                Expanded(
                  child: Container(
                    height: 2 * s,
                    decoration: BoxDecoration(
                      color: step < 2
                          ? kOrange
                          : const Color(0xFFE2E2E2),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // =====================================================
  // ORANGE UNDERLINE
  // =====================================================

  Widget orangeUnderline(double s) {
    return Container(
      width: 45 * s,
      height: 2 * s,
      decoration: BoxDecoration(
        color: kOrange,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  // =====================================================
  // PRIMARY IMAGE SECTION
  // =====================================================

  Widget buildImageSection(double s) {
    return SizedBox(
      height: 215 * s,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: null,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12 * s),
                  border: Border.all(
                    color: kOrange,
                    width: 1.5 * s,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: kOrange.withValues(alpha: 0.18),
                      blurRadius: 14 * s,
                      spreadRadius: 1 * s,
                      offset: Offset(0, 7 * s),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 10 * s,
                      offset: Offset(0, 4 * s),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(3.5 * s),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9 * s),
                  child: primaryImage != null
                      ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(primaryImage!.path),
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: 6 * s,
                        left: 6 * s,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6 * s,
                            vertical: 3 * s,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.82),
                            borderRadius: BorderRadius.circular(6 * s),
                          ),
                          child: Text(
                            'Primary Image',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10 * s,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ),

          SizedBox(width: 10 * s),

          Expanded(
            child: GestureDetector(
              onTap: pickPrimaryImage,
              child: DashedBox(
                radius: 10 * s,
                color: const Color(0xFFD8D8D8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 31 * s,
                      color: kOrange,
                    ),
                    SizedBox(height: 9 * s),
                    Text(
                      'Add image',
                      style: TextStyle(
                        fontSize: 14 * s,
                        fontWeight: FontWeight.w700,
                        color: kText,
                      ),
                    ),
                    SizedBox(height: 1 * s),
                    Text(
                      primaryImage == null ? 'Up to 1' : 'Image Added',
                      style: TextStyle(
                        fontSize: 11.5 * s,
                        color: kSubText,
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

  // =====================================================
  // THUMBNAIL SECTION
  // =====================================================

  Widget buildImageThumbnails(double s) {
    return SizedBox(
      height: 100 * s,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(
            top: 5 * s,
            right: 6 * s,
            left: 4 * s,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...List.generate(uploadedImages.length, (index) {
                return Padding(
                  padding: EdgeInsets.only(right: 9 * s),
                  child: buildThumbnailBox(
                    index: index,
                    s: s,
                    filePath: uploadedImages[index].path,
                  ),
                );
              }),

              if (uploadedImages.length < 9)
                GestureDetector(
                  onTap: pickImages,
                  child: SizedBox(
                    width: 65 * s,
                    height: 72 * s,
                    child: DashedBox(
                      radius: 8 * s,
                      color: const Color(0xFFD8D8D8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 22 * s,
                            color: kOrange,
                          ),
                          SizedBox(height: 3 * s),
                          Text(
                            'Add Image',
                            style: TextStyle(
                              fontSize: 10 * s,
                              fontWeight: FontWeight.w600,
                              color: kText,
                            ),
                          ),
                          Text(
                            'Up to 10',
                            style: TextStyle(
                              fontSize: 9 * s,
                              color: kSubText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // INDIVIDUAL THUMBNAIL BOX
  // =====================================================

  Widget buildThumbnailBox({
    required int index,
    required double s,
    required String filePath,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 65 * s,
          height: 72 * s,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10 * s),
            border: Border.all(
              color: Colors.white,
              width: 1.4 * s,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 10 * s,
                spreadRadius: 0.5 * s,
                offset: Offset(0, 5 * s),
              ),
              BoxShadow(
                color: kOrange.withValues(alpha: 0.20),
                blurRadius: 6 * s,
                offset: Offset(0, 2 * s),
              ),
            ],
          ),
          padding: EdgeInsets.all(2.5 * s),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7.5 * s),
            child: Image.file(
              File(filePath),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFFFF3E8),
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: kOrange,
                    size: 24 * s,
                  ),
                );
              },
            ),
          ),
        ),

        Positioned(
          top: -4 * s,
          right: -4 * s,
          child: GestureDetector(
            onTap: () => handleThumbnailDelete(index),
            child: Container(
              width: 21 * s,
              height: 21 * s,
              decoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 1.4 * s,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.85),
                    blurRadius: 5 * s,
                    spreadRadius: 1 * s,
                    offset: Offset(0, 1 * s),
                  ),
                ],
              ),
              child: Icon(
                Icons.delete_outline,
                color: Colors.white,
                size: 15 * s,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // VIDEO UPLOAD SECTION
  // =====================================================

  Widget buildVideoSection(double s) {
    return GestureDetector(
      onTap: selectedVideo == null ? pickVideo : null,
      child: SizedBox(
        height: 120 * s,
        width: double.infinity,
        child: DashedBox(
          radius: 11 * s,
          color: const Color(0xFFD8D8D8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selectedVideo == null
                    ? Icons.videocam_outlined
                    : Icons.check_circle_outline,
                size: 31 * s,
                color: kOrange,
              ),
              SizedBox(height: 6 * s),
              Text(
                selectedVideo == null ? 'Add Video' : 'Video Added',
                style: TextStyle(
                  fontSize: 14 * s,
                  fontWeight: FontWeight.w700,
                  color: kText,
                ),
              ),
              SizedBox(height: 1 * s),
              Text(
                selectedVideo == null ? 'Up to 1' : 'Video selected',
                style: TextStyle(
                  fontSize: 12 * s,
                  color: kSubText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // SELECTED VIDEO DETAILS
  // =====================================================

  Widget buildSelectedVideo(double s) {
    return Container(
      padding: EdgeInsets.all(10 * s),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5EC),
        borderRadius: BorderRadius.circular(9 * s),
        border: Border.all(
          color: const Color(0xFFFFD4B0),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.video_file_outlined,
            color: kOrange,
            size: 25 * s,
          ),
          SizedBox(width: 9 * s),
          Expanded(
            child: Text(
              selectedVideo!.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12 * s,
                color: kText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: removeVideo,
            child: Icon(
              Icons.delete_outline,
              color: Colors.red,
              size: 22 * s,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // BOTTOM BUTTONS
  // =====================================================

  Widget buildBottomButtons(double s) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16 * s,
        12 * s,
        16 * s,
        14 * s,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: OutlinedButton(
                onPressed: previousStep,
                style: OutlinedButton.styleFrom(
                  foregroundColor: kSubText,
                  side: const BorderSide(
                    color: Color(0xFFE2E2E2),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: Text(
                  'BACK',
                  style: TextStyle(
                    fontSize: 13 * s,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 10 * s),

          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: ElevatedButton(
                onPressed: _isUploading ? null : nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: kOrange.withValues(alpha: 0.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: _isUploading
                    ? SizedBox(
                  height: 20 * s,
                  width: 20 * s,
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : Text(
                  'NEXT',
                  style: TextStyle(
                    fontSize: 13 * s,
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

// =====================================================
// DASHED BORDER WIDGET
// =====================================================

class DashedBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color color;

  const DashedBox({
    super.key,
    required this.child,
    this.radius = 10,
    this.color = const Color(0xFFD8D8D8),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        radius: radius,
        color: color,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final double radius;
  final Color color;

  _DashedBorderPainter({
    required this.radius,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            0.5,
            0.5,
            size.width - 1,
            size.height - 1,
          ),
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end = (distance + 5).clamp(0.0, metric.length);

        canvas.drawPath(
          metric.extractPath(distance, end),
          paint,
        );

        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius;
  }
}
