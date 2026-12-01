import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fashion_partner/user_provider.dart';
import 'package:flutter/services.dart';

const Color orange = Color(0xFFF58220);
const Color pageBackground = Color(0xFFF2F2F2);
const Color borderColor = Color(0xFFE6E0DA);

class StoreDocumentsScreen extends StatefulWidget {
  const StoreDocumentsScreen({super.key});

  @override
  State<StoreDocumentsScreen> createState() => _StoreDocumentsScreenState();
}

class _StoreDocumentsScreenState extends State<StoreDocumentsScreen> {
  final ImagePicker picker = ImagePicker();

  File? gstImage;
  File? panImage;
  File? storeImage;

  final TextEditingController gstController = TextEditingController();
  final TextEditingController panController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController accountController = TextEditingController();
  final TextEditingController confirmAccountController = TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController bankController = TextEditingController();
  final TextEditingController bankBranchController = TextEditingController();

  bool isSaving = false;

  // RESPONSIVE HELPERS
  double s(BuildContext context, double value) {
    final width = MediaQuery.of(context).size.width;
    return value * (width / 411).clamp(0.85, 1.25);
  }

  double v(BuildContext context, double value) {
    final height = MediaQuery.of(context).size.height;
    return value * (height / 890).clamp(0.80, 1.20);
  }

  // PAN FORMAT: ABCDE1234F
  bool isValidPAN(String value) {
    return RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$')
        .hasMatch(value.trim().toUpperCase());
  }

  // ACCOUNT NUMBER: 9 TO 18 DIGITS
  bool isValidAccountNumber(String value) {
    return RegExp(r'^[0-9]{9,18}$')
        .hasMatch(value.trim());
  }

  // IFSC FORMAT: SBIN0001234
  bool isValidIFSC(String value) {
    return RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$')
        .hasMatch(value.trim().toUpperCase());
  }

  Future<void> pickGstPhoto(ImageSource source) async {
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null && mounted) {
      setState(() => gstImage = File(image.path));
    }
  }

  Future<void> pickPanPhoto(ImageSource source) async {
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null && mounted) {
      setState(() => panImage = File(image.path));
    }
  }

  Future<void> pickStorePhoto(ImageSource source) async {
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null && mounted) {
      setState(() => storeImage = File(image.path));
    }
  }

  void showUploadOptions({
    required String title,
    required File? image,
    required Future<void> Function(ImageSource) onPick,
    required VoidCallback onRemove,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            s(sheetContext, 20),
            v(sheetContext, 20),
            s(sheetContext, 20),
            v(sheetContext, 55),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(s(sheetContext, 22)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(sheetContext),
                    child: Icon(
                      Icons.close,
                      size: s(sheetContext, 25),
                      color: Colors.black,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: s(sheetContext, 18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (image != null)
                    GestureDetector(
                      onTap: () {
                        onRemove();
                        Navigator.pop(sheetContext);
                      },
                    )
                  else
                    SizedBox(width: s(sheetContext, 25)),
                ],
              ),
              SizedBox(height: v(sheetContext, 15)),
              const Divider(),
              SizedBox(height: v(sheetContext, 8)),
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: s(sheetContext, 16),
                ),
                leading: Icon(
                  Icons.camera_alt_outlined,
                  color: orange,
                  size: s(sheetContext, 26),
                ),
                title: Text(
                  "Camera",
                  style: TextStyle(fontSize: s(sheetContext, 16)),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onPick(ImageSource.camera);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: s(sheetContext, 16),
                ),
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: orange,
                  size: s(sheetContext, 26),
                ),
                title: Text(
                  "Gallery",
                  style: TextStyle(fontSize: s(sheetContext, 16)),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onPick(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    gstController.dispose();
    panController.dispose();
    nameController.dispose();
    accountController.dispose();
    confirmAccountController.dispose();
    ifscController.dispose();
    bankController.dispose();
    bankBranchController.dispose();
    super.dispose();
  }

  Widget documentTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: s(context, 16),
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: v(context, 5)),
        Text(
          "(Max file size 200kb)",
          style: TextStyle(
            fontSize: s(context, 16),
            color: Colors.black54,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: v(context, 5)),
        SizedBox(
          width: s(context, 50),
          child: Divider(
            height: v(context, 3),
            thickness: v(context, 3),
            color: orange,
          ),
        ),
      ],
    );
  }

  Widget inputField({
    required String hint,
    required TextEditingController controller,
    bool password = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return SizedBox(
      height: v(context, 45),
      child: TextField(
        controller: controller,
        obscureText: password,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textCapitalization: textCapitalization,
        style: TextStyle(fontSize: s(context, 14)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: s(context, 14),
            color: Colors.black45,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: s(context, 12),
            vertical: v(context, 5),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(context, 10)),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(context, 10)),
            borderSide: const BorderSide(
              color: Color(0xFFEAEAEA),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(context, 10)),
            borderSide: const BorderSide(
              color: orange,
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  // IMAGE CONTROLLER
  Widget uploadBox({
    required File? image,
    required String title,
    required Future<void> Function(ImageSource) onPick,
    required VoidCallback onRemove,
  }) {
    return GestureDetector(
      onTap: () {
        showUploadOptions(
          title: title,
          image: image,
          onPick: onPick,
          onRemove: onRemove,
        );
      },
      child: Container(
        width: s(context, 60),
        height: v(context, 60),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(context, 10)),
          border: Border.all(
            color: const Color(0xFFDADADA),
            style: BorderStyle.solid,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(s(context, 10)),
                child: Image.file(
                  image,
                  width: s(context, 60),
                  height: v(context, 60),
                  fit: BoxFit.cover,
                ),
              ),
            if (image == null)
              Center(
                child: Icon(
                  Icons.add_circle_outline,
                  color: orange,
                  size: s(context, 25),
                ),
              ),
            if (image != null)
              Positioned(
                top: -v(context, 7),
                right: -s(context, 7),
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: s(context, 21),
                    height: v(context, 21),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: orange),
                    ),
                    child: Icon(
                      Icons.close,
                      size: s(context, 15),
                      color: orange,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget bankField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool password = false,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return SizedBox(
      height: v(context, 55),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: v(context, 7),
            left: 0,
            right: 0,
            bottom: 0,
            child: inputField(
              hint: hint,
              controller: controller,
              keyboardType: keyboardType,
              password: password,
              inputFormatters: inputFormatters,
              textCapitalization: textCapitalization,
            ),
          ),
          Positioned(
            left: s(context, 15),
            top: 0,
            child: Container(
              height: v(context, 15),
              padding: EdgeInsets.symmetric(
                horizontal: s(context, 5),
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(s(context, 5)),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: s(context, 14),
                  color: Colors.black,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionGap() => SizedBox(height: v(context, 20));

  // IMAGE COMPRESSION + BASE64 CONVERSION
  Future<String> convertImageToBase64(File? image) async {
    if (image == null) {
      throw Exception('Please select an image.');
    }

    const int maxBytes = 200 * 1024;

    final dimensions = [1200, 1000, 800, 600];
    final qualities = [75, 65, 55, 45, 35, 25];

    for (final dimension in dimensions) {
      for (final quality in qualities) {
        final compressedImage =
        await FlutterImageCompress.compressWithFile(
          image.path,
          minWidth: dimension,
          minHeight: dimension,
          quality: quality,
          format: CompressFormat.jpeg,
        );

        if (compressedImage != null &&
            compressedImage.length <= maxBytes) {
          debugPrint(
            'IMAGE SIZE: ${(compressedImage.length / 1024).toStringAsFixed(2)} KB',
          );

          final base64String = base64Encode(compressedImage);

          // API requires Base64 Data URL
          return 'data:image/jpeg;base64,$base64String';
        }
      }
    }

    throw Exception(
      'Unable to compress image below 200 KB. Please select another image.',
    );
  }

  Future<void> saveDocuments() async {
    if (isSaving) return;

    // REQUIRED FIELD VALIDATION
    if (gstController.text.trim().isEmpty ||
        panController.text.trim().isEmpty ||
        nameController.text.trim().isEmpty ||
        accountController.text.trim().isEmpty ||
        confirmAccountController.text.trim().isEmpty ||
        ifscController.text.trim().isEmpty ||
        bankController.text.trim().isEmpty ||
        bankBranchController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all required details."),
        ),
      );
      return;
    }

    // ALL THREE IMAGES REQUIRED
    if (gstImage == null ||
        panImage == null ||
        storeImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please upload GST, PAN Card and Passbook images.',
          ),
        ),
      );
      return;
    }

    // PAN VALIDATION
    if (!isValidPAN(panController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid PAN number (ABCDE1234F)'),
        ),
      );
      return;
    }

    // ACCOUNT NUMBER VALIDATION
    if (!isValidAccountNumber(accountController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account number must contain 9 to 18 digits'),
        ),
      );
      return;
    }

    // IFSC VALIDATION
    if (!isValidIFSC(ifscController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid IFSC code (SBIN0001234)'),
        ),
      );
      return;
    }

    if (accountController.text.trim() !=
        confirmAccountController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Account numbers do not match."),
        ),
      );
      return;
    }

    // PROVIDER DATA
    final user = context.read<UserProvider>();

    // partner_id = SIGNUP API ID
    final int? partnerId = int.tryParse(user.signupId ?? '');
    final String token = user.bearerToken ?? '';

    if (partnerId == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User ID or authentication token is missing."),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // CONVERT IMAGES TO BASE64
      final String gstBase64 =
      await convertImageToBase64(gstImage);

      final String panBase64 =
      await convertImageToBase64(panImage);

      final String passbookBase64 =
      await convertImageToBase64(storeImage);

      // REQUEST BODY
      final Map<String, dynamic> requestBody = {
        'partner_id': partnerId,
        'gst_number': gstController.text.trim(),
        'gst_image': gstBase64,
        'pancard_number': panController.text.trim().toUpperCase(),
        'pancard_image': panBase64,
        'account_number': accountController.text.trim(),
        'account_holdername': nameController.text.trim(),
        'bank_name': bankController.text.trim(),
        'bank_branch': bankBranchController.text.trim(),
        'IFSC_code': ifscController.text.trim().toUpperCase(),
        'Passbook_img': passbookBase64,
      };

      const String url =
          'https://dizitalcodes.com/api/v1/fashion/fashion-document';

      debugPrint(
        'FASHION DOCUMENT REQUEST: ${jsonEncode({
          ...requestBody,
          'gst_image': gstBase64.isNotEmpty ? 'Image attached' : '',
          'pancard_image': panBase64.isNotEmpty ? 'Image attached' : '',
          'Passbook_img': passbookBase64.isNotEmpty ? 'Image attached' : '',
        })}',
      );

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('DOCUMENT API STATUS: ${response.statusCode}');
      debugPrint('DOCUMENT API RESPONSE: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        if (decoded['success'] == true) {
          final String stepStatus =
              decoded['data']?['step_status']?.toString() ?? '';

          debugPrint('DOCUMENT STEP STATUS: $stepStatus');

          if (stepStatus == '2') {
            if (mounted) {
              Navigator.pop(context, true);
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Documents saved, but Step 2 is not completed.',
                ),
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                decoded['message']?.toString() ??
                    'Unable to save documents',
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decoded['message']?.toString() ??
                  'API Error: ${response.statusCode}',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('FASHION DOCUMENT API ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        toolbarHeight: v(context, 56),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(context, 25),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Text(
          "Store Documents",
          style: TextStyle(
            fontSize: s(context, 16),
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  s(context, 15),
                  v(context, 9),
                  s(context, 15),
                  v(context, 10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: v(context, 10)),

                    // DOCUMENTATION BANNER
                    Container(
                      height: v(context, 126),
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        s(context, 15),
                        v(context, 20),
                        0,
                        0,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7DDC9),
                        borderRadius: BorderRadius.circular(s(context, 10)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Restaurant Documentation",
                                  style: TextStyle(
                                    fontSize: s(context, 15),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                    height: 1.5,
                                    letterSpacing: s(context, 1),
                                  ),
                                ),
                                SizedBox(height: v(context, 5)),
                                Text(
                                  "you can fill and upload\n"
                                      "your documents for\n"
                                      "better result",
                                  style: TextStyle(
                                    fontSize: s(context, 15),
                                    fontWeight: FontWeight.w500,
                                    height: 1.25,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Stack(
                              children: [
                                Positioned(
                                  top: v(context, 5),
                                  left: -s(context, 10),
                                  child: Image.asset(
                                    "assets/images/document.png",
                                    width: s(context, 181),
                                    height: v(context, 120),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    sectionGap(),

                    // GST NUMBER
                    documentTitle("GST Number"),
                    SizedBox(height: v(context, 15)),
                    inputField(
                      hint: "Enter your GST number",
                      controller: gstController,
                    ),
                    SizedBox(height: v(context, 30)),
                    uploadBox(
                      title: "GST Photo",
                      image: gstImage,
                      onPick: pickGstPhoto,
                      onRemove: () {
                        setState(() => gstImage = null);
                      },
                    ),

                    sectionGap(),

                    // PAN CARD NUMBER
                    documentTitle("PAN Card Number"),
                    SizedBox(height: v(context, 15)),
                    inputField(
                      hint: "Enter your PAN number",
                      controller: panController,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z0-9]'),
                        ),
                        LengthLimitingTextInputFormatter(10),
                      ],
                      textCapitalization: TextCapitalization.characters,
                    ),
                    SizedBox(height: v(context, 30)),
                    uploadBox(
                      title: "PAN Photo",
                      image: panImage,
                      onPick: pickPanPhoto,
                      onRemove: () {
                        setState(() => panImage = null);
                      },
                    ),

                    sectionGap(),

                    // BANK ACCOUNT DETAILS
                    documentTitle("Bank Account Details"),
                    SizedBox(height: v(context, 20)),
                    bankField(
                      label: "Name",
                      hint: "Enter your name ..",
                      controller: nameController,
                    ),
                    SizedBox(height: v(context, 22)),
                    bankField(
                      label: "Account Number",
                      hint: "Enter your account number ..",
                      controller: accountController,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: v(context, 22)),
                    bankField(
                      label: "Confirm Acc. Number",
                      hint: "Re-enter your account number ..",
                      controller: confirmAccountController,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: v(context, 22)),
                    bankField(
                      label: "IFSC Code",
                      hint: "Enter IFSC code ..",
                      controller: ifscController,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z0-9]'),
                        ),
                        LengthLimitingTextInputFormatter(11),
                      ],
                      textCapitalization: TextCapitalization.characters,
                    ),
                    SizedBox(height: v(context, 22)),
                    bankField(
                      label: "Bank Name",
                      hint: "Enter bank name ..",
                      controller: bankController,
                    ),
                    SizedBox(height: v(context, 22)),
                    bankField(
                      label: "Bank Branch",
                      hint: "Enter bank branch ..",
                      controller: bankBranchController,
                    ),
                    SizedBox(height: v(context, 30)),
                    uploadBox(
                      title: "Passbook Photo",
                      image: storeImage,
                      onPick: pickStorePhoto,
                      onRemove: () {
                        setState(() => storeImage = null);
                      },
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: v(context, 20)),

            // BOTTOM NEXT BUTTON
            Padding(
              padding: EdgeInsets.fromLTRB(
                s(context, 15),
                v(context, 12),
                s(context, 15),
                v(context, 12),
              ),
              child: SizedBox(
                width: double.infinity,
                height: v(context, 45),
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveDocuments,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(s(context, 10)),
                    ),
                  ),
                  child: isSaving
                      ? SizedBox(
                    height: v(context, 22),
                    width: s(context, 22),
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    "NEXT",
                    style: TextStyle(
                      fontSize: s(context, 16),
                      fontWeight: FontWeight.w700,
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
}
