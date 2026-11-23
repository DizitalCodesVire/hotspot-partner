import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'newProduct2.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';
import 'package:video_compress/video_compress.dart';

class NewProductOneScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  const NewProductOneScreen({
    super.key,
    this.onBack,
    this.onNext,
  });

  @override
  State<NewProductOneScreen> createState() => _NewProductOneScreenState();
}

class _NewProductOneScreenState extends State<NewProductOneScreen> {
  final ImagePicker picker = ImagePicker();
  VideoPlayerController? videoController;

  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F7);

  List<File> productImages = [];
  File? productVideo;
  bool isUploading = false;
  bool isCompressingVideo = false;

  static const int maxVideoSize = 20 * 1024 * 1024; // 20 MB
  static const int targetVideoSize = 18 * 1024 * 1024; // 18 MB
  String? uploadedProductId;
  int selectedPrimaryImageIndex = 0;

  // RESPONSIVE MEDIA QUERY
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) {
    return value * (screenWidth / 411).clamp(0.85, 1.25);
  }

  double v(double value) {
    return value * (screenHeight / 890).clamp(0.80, 1.20);
  }

  // OPTION ITEM
  Widget optionItem(IconData icon, String title) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: v(22),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F0),
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(
          color: const Color(0xFFF3D5C0),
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

  // IMAGE SOURCE SELECTION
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

  // VIDEO SOURCE SELECTION
  void showVideoOptions() {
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
                "Select Video",
                style: TextStyle(
                  fontSize: s(16),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: v(20)),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        pickVideo(ImageSource.camera);
                      },
                      child: optionItem(
                        Icons.videocam_outlined,
                        "Camera",
                      ),
                    ),
                  ),
                  SizedBox(width: s(15)),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        pickVideo(ImageSource.gallery);
                      },
                      child: optionItem(
                        Icons.video_library_outlined,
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

  // PICK VIDEO
  Future<void> pickVideo(ImageSource source) async {
    if (isCompressingVideo) return;

    final XFile? video = await picker.pickVideo(
      source: source,
    );

    if (video == null || !mounted) return;

    File selectedFile = File(video.path);

    try {
      final int originalSize = await selectedFile.length();

      debugPrint(
        "ORIGINAL VIDEO SIZE: ${(originalSize / (1024 * 1024)).toStringAsFixed(2)} MB",
      );

      // Agar video 18 MB se badi hai toh compression try karo.
      if (originalSize > targetVideoSize) {
        setState(() {
          isCompressingVideo = true;
        });

        showMessage("Video compression in progress. Please wait...");

        File? compressedFile;

        // FIRST ATTEMPT: 720p quality
        try {
          final compressedInfo = await VideoCompress.compressVideo(
            video.path,
            quality: VideoQuality.MediumQuality,
            deleteOrigin: false,
            includeAudio: true,
          );

          compressedFile = compressedInfo?.file;
        } catch (e) {
          debugPrint("720P COMPRESSION ERROR: $e");
        }

        int compressedSize = 0;

        if (compressedFile != null && await compressedFile.exists()) {
          compressedSize = await compressedFile.length();

          debugPrint(
            "720P COMPRESSED SIZE: ${(compressedSize / (1024 * 1024)).toStringAsFixed(2)} MB",
          );
        }

        // SECOND ATTEMPT: Lower quality, only if still above 20 MB.
        if (compressedFile == null || compressedSize > maxVideoSize) {
          try {
            final lowQualityInfo = await VideoCompress.compressVideo(
              video.path,
              quality: VideoQuality.LowQuality,
              deleteOrigin: false,
              includeAudio: true,
            );

            final lowQualityFile = lowQualityInfo?.file;

            if (lowQualityFile != null &&
                await lowQualityFile.exists()) {
              final lowQualitySize = await lowQualityFile.length();

              debugPrint(
                "LOW QUALITY SIZE: ${(lowQualitySize / (1024 * 1024)).toStringAsFixed(2)} MB",
              );

              if (lowQualitySize <= maxVideoSize) {
                compressedFile = lowQualityFile;
                compressedSize = lowQualitySize;
              }
            }
          } catch (e) {
            debugPrint("LOW QUALITY COMPRESSION ERROR: $e");
          }
        }

        // Select compressed file if it is valid and smaller.
        if (compressedFile != null &&
            compressedSize <= maxVideoSize &&
            compressedSize < originalSize) {
          selectedFile = compressedFile;
        } else if (originalSize <= maxVideoSize) {
          // Original video is already within API limit.
          selectedFile = File(video.path);
        } else {
          if (mounted) {
            showMessage(
              "Video size must be 20 MB or less.",
            );
          }
          return;
        }
      }

      // FINAL SIZE CHECK
      final finalSize = await selectedFile.length();

      debugPrint(
        "FINAL VIDEO SIZE: ${(finalSize / (1024 * 1024)).toStringAsFixed(2)} MB",
      );

      if (finalSize > maxVideoSize) {
        if (mounted) {
          showMessage("Video size must be 20 MB or less.");
        }
        return;
      }

      // Initialize video preview.
      final controller = VideoPlayerController.file(selectedFile);

      try {
        await controller.initialize();

        if (!mounted) {
          await controller.dispose();
          return;
        }

        await videoController?.dispose();

        setState(() {
          productVideo = selectedFile;
          videoController = controller;
        });

        showMessage("Video selected successfully");
      } catch (e) {
        await controller.dispose();
        debugPrint("VIDEO PREVIEW ERROR: $e");

        if (mounted) {
          showMessage("Unable to load video");
        }
      }
    } catch (e) {
      debugPrint("VIDEO SELECTION ERROR: $e");

      if (mounted) {
        showMessage("Video processing failed. Please try again.");
      }
    } finally {
      if (mounted) {
        setState(() {
          isCompressingVideo = false;
        });
      }
    }
  }

  // DELETE IMAGE
  void removeImage(int index) {
    setState(() {
      productImages.removeAt(index);

      if (productImages.isEmpty) {
        selectedPrimaryImageIndex = 0;
      } else if (selectedPrimaryImageIndex == index) {
        selectedPrimaryImageIndex = 0;
      } else if (selectedPrimaryImageIndex > index) {
        selectedPrimaryImageIndex--;
      }
    });
  }

  // SNACKBAR MESSAGE
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(fontSize: s(14)),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> uploadProductImagesAndContinue() async {
    if (isUploading) return;

    if (productImages.isEmpty) {
      showMessage("Please select primary image");
      return;
    }
    // VIDEO SIZE VALIDATION BEFORE API UPLOAD
    if (productVideo != null) {
      final videoSize = await productVideo!.length();

      if (videoSize > maxVideoSize) {
        showMessage("Video size must be 20 MB or less");
        return;
      }
    }

    final userProvider = context.read<UserProvider>();

    final String? partnerId = userProvider.profileId;
    final String? token = userProvider.bearerToken;

    if (partnerId == null || partnerId.isEmpty) {
      showMessage("Partner ID not found. Please login again.");
      return;
    }

    if (token == null || token.isEmpty) {
      showMessage("Authentication token not found. Please login again.");
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      final uri = Uri.parse(
        'https://dizitalcodes.com/api/v1/fashion/product-images',
      );

      final request = http.MultipartRequest('POST', uri);

      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['partner_id'] = partnerId;

      request.files.add(
        await http.MultipartFile.fromPath(
          'primary_image',
          productImages.first.path,
        ),
      );

      for (final image in productImages.skip(1)) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'multiple_images[]',
            image.path,
          ),
        );
      }

      if (productVideo != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'video',
            productVideo!.path,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("PRODUCT IMAGE STATUS: ${response.statusCode}");
      debugPrint("PRODUCT IMAGE RESPONSE: ${response.body}");

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {

        uploadedProductId = responseData['product_id']?.toString();
        if (uploadedProductId != null) {
          context.read<UserProvider>().setProductId(uploadedProductId!);
        }

        if (!mounted) return;

        showMessage("Product images uploaded successfully");

        if (widget.onNext != null) {
          widget.onNext!();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewProductTwoScreen(
                productId: uploadedProductId!,
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;

        showMessage(
          responseData['message']?.toString() ?? "Image upload failed",
        );
      }
    } catch (e) {
      debugPrint("PRODUCT IMAGE API ERROR: $e");

      if (mounted) {
        showMessage("Something went wrong. Please try again.");
      }
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  // DASHED BORDER
  Widget dashedBox({
    required Widget child,
    double radius = 10,
  }) {
    return CustomPaint(
      painter: DashedBorderPainter(
        color: const Color(0xFFBDBDC5),
        radius: s(radius),
      ),
      child: child,
    );
  }

  // STEP INDICATOR
  Widget stepIndicator(int index) {
    bool active = index == 1;

    return Container(
      width: s(30),
      height: v(30),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? orange : Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: s(3),
            offset: Offset(0, v(2)),
          ),
        ],
      ),
      child: Text(
        '$index',
        style: TextStyle(
          color: active ? Colors.white : Colors.black87,
          fontSize: s(13),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ORANGE DIVIDER
  Widget orangeDivider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: v(5)),
        SizedBox(
          width: s(50),
          child: Divider(
            height: v(3),
            thickness: v(3),
            color: orange,
          ),
        ),
      ],
    );
  }

  // ADD IMAGE BOX
  Widget addImageBox() {
    return GestureDetector(
      onTap: showImageOptions,
      child: dashedBox(
        radius: 10,
        child: Container(
          height: v(200),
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
                "Add image",
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Up to 10",
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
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
      height: v(200),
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
            if (productImages.isNotEmpty)
              Image.file(
                productImages[selectedPrimaryImageIndex],
                fit: BoxFit.cover,
              )
            else
              Container(
                color: const Color(0xFFE8C5AE),
                child: Icon(
                  Icons.image_outlined,
                  size: s(50),
                  color: Colors.white,
                ),
              ),
            Positioned(
              top: v(8),
              left: s(8),
              child: Container(
                width: s(86),
                height: v(18),
                padding: EdgeInsets.fromLTRB(
                  s(5),
                  v(3),
                  s(5),
                  v(3),
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(s(5)),
                ),
                child: Text(
                  "Primary Image",
                  textAlign: TextAlign.center,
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
      height: v(76),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...List.generate(
            productImages.length,
                (index) {
              return Container(
                width: s(67),
                height: v(76),
                margin: EdgeInsets.only(right: s(10)),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedPrimaryImageIndex = index;
                        });
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(s(10)),
                        child: Image.file(
                          productImages[index],
                          width: s(58),
                          height: v(76),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -s(5),
                      top: -v(5),
                      child: GestureDetector(
                        onTap: () => removeImage(index),
                        child: Container(
                          width: s(27),
                          height: v(21),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            size: s(12),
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
          if (productImages.length < 10)
            GestureDetector(
              onTap: showImageOptions,
              child: dashedBox(
                radius: 10,
                child: Container(
                  width: s(55),
                  height: v(69),
                  alignment: Alignment.center,
                  child: Text(
                    "+ Add",
                    style: TextStyle(
                      color: orange,
                      fontSize: s(14),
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

  // VIDEO UPLOAD BOX
  Widget videoUploadBox() {
    return GestureDetector(
      onTap: isCompressingVideo ? null : showVideoOptions,
      child: dashedBox(
        radius: 10,
        child: Container(
          height: v(150),
          width: double.infinity,
          alignment: Alignment.center,
          child: productVideo == null
              ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.videocam_outlined,
                color: orange,
                size: s(28),
              ),
              SizedBox(height: v(5)),
              Text(
                "Add Video",
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Up to 1",
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ],
          )
              : Stack(
            children: [
              if (videoController != null &&
                  videoController!.value.isInitialized)
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(30),
                      v(15),
                      s(30),
                      v(15),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(s(10)),
                      child: SizedBox.expand(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: videoController!.value.size.width,
                            height: videoController!.value.size.height,
                            child: VideoPlayer(videoController!),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              Center(
                child: IconButton(
                  onPressed: () {
                    setState(() {
                      if (videoController!.value.isPlaying) {
                        videoController!.pause();
                      } else {
                        videoController!.play();
                      }
                    });
                  },
                  icon: Icon(
                    videoController?.value.isPlaying == true
                        ? Icons.pause_circle
                        : Icons.play_circle,
                    color: Colors.white,
                    size: s(35),
                  ),
                ),
              ),

              Positioned(
                top: v(10),
                right: s(26),
                child: GestureDetector(
                  onTap: () async {
                    await videoController?.dispose();

                    if (!mounted) return;

                    setState(() {
                      videoController = null;
                      productVideo = null;
                    });
                  },
                  child: Container(
                    width: s(25),
                    height: s(25),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: s(16),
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

  @override
  void dispose() {
    videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        toolbarHeight: v(56),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: s(25),
            color: Colors.black,
          ),
          onPressed: widget.onBack ??
                  () => Navigator.pop(context),
        ),
        title: Text(
          "New Products",
          style: TextStyle(
            color: Colors.black,
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                s(15),
                v(17),
                s(15),
                v(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // STEPS
                  Row(
                    children: List.generate(9, (index) {
                      return Expanded(
                        child: Row(
                          children: [
                            stepIndicator(index + 1),
                            if (index != 8)
                              Expanded(
                                child: Container(
                                  height: v(2),
                                  width: s(13),
                                  color: const Color(0xFFD8D8DC),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                  ),

                  SizedBox(height: v(25)),

                  // HEADING
                  Text(
                    "Products Image & Media",
                    style: TextStyle(
                      fontSize: s(17),
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(height: v(5)),

                  Text(
                    "Add high quality images to get better sales",
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                  ),

                  orangeDivider(),

                  SizedBox(height: v(25)),

                  // PRIMARY IMAGE + ADD IMAGE
                  Row(
                    children: [
                      Expanded(
                        child: primaryImageBox(),
                      ),
                      SizedBox(width: s(10)),
                      Expanded(
                        child: addImageBox(),
                      ),
                    ],
                  ),

                  SizedBox(height: v(20)),

                  // THUMBNAILS
                  imageThumbnails(),

                  SizedBox(height: v(25)),

                  // VIDEO HEADING
                  Text(
                    "Add Video",
                    style: TextStyle(
                      fontSize: s(17),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: v(5)),

                  Text(
                    "Add best quality Video to get better sales",
                    style: TextStyle(
                      fontSize: s(14),
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                  ),

                  orangeDivider(),

                  SizedBox(height: v(25)),

                  videoUploadBox(),
                ],
              ),
            ),
          ),

          // BOTTOM BUTTONS
          Container(
            color: background,
            padding: EdgeInsets.fromLTRB(
              s(14),
              v(15),
              s(14),
              v(70),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: v(45),
                    child: OutlinedButton(
                      onPressed: widget.onBack ??
                              () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.grey.shade300,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                      ),
                      child: Text(
                        "BACK",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: s(16),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: s(10)),

                Expanded(
                  child: SizedBox(
                    height: v(45),
                    child: ElevatedButton(
                      onPressed: (isUploading || isCompressingVideo)
                          ? null
                          : uploadProductImagesAndContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(s(10)),
                        ),
                      ),
                      child: isUploading
                          ? SizedBox(
                        width: s(22),
                        height: v(22),
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : Text(
                        "NEXT",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: s(16),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
    this.radius = 10,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            0,
            0,
            size.width,
            size.height,
          ),
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final length = (distance + 5).clamp(
          0.0,
          metric.length,
        );

        canvas.drawPath(
          metric.extractPath(distance, length),
          paint,
        );

        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius;
  }
}
