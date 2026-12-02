
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

// ============================================================
// COLORS
// ============================================================

const Color orangeColor = Color(0xFFF08A24);
const Color pageBgColor = Color(0xFFF3F3F3);
const Color darkText = Color(0xFF222222);
const Color greyText = Color(0xFF777777);
const Color borderColor = Color(0xFFE5E5E5);
const Color lightOrange = Color(0xFFFFF0E5);

const List<BoxShadow> cardShadow = [
  BoxShadow(
    color: Color(0x18000000),
    blurRadius: 7,
    offset: Offset(0, 3),
  ),
];

// ============================================================
// DOCUMENTS PAGE
// ============================================================

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {

  // ----------------------------------------------------------
  // FORM KEY
  // ----------------------------------------------------------

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // ----------------------------------------------------------
  // TEXT CONTROLLERS
  // ----------------------------------------------------------

  final TextEditingController fssaiController =
  TextEditingController();

  final TextEditingController gstController =
  TextEditingController();

  final TextEditingController aadharController =
  TextEditingController();

  final TextEditingController panController =
  TextEditingController();

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController accountController =
  TextEditingController();

  final TextEditingController confirmAccountController =
  TextEditingController();

  final TextEditingController ifscController =
  TextEditingController();

  final TextEditingController bankController =
  TextEditingController();

  // ----------------------------------------------------------
  // IMAGE AND DOCUMENT FILES
  // ----------------------------------------------------------

  final ImagePicker imagePicker = ImagePicker();

  final Map<String, XFile?> selectedImages = {};

  final Map<String, PlatformFile?> selectedDocuments = {};

  // Maximum file size: 200 KB
  static const int maxFileSize = 200 * 1024;

  // ----------------------------------------------------------
  // MEDIA QUERY
  // ----------------------------------------------------------

  double get width => MediaQuery.of(context).size.width;

  double get height => MediaQuery.of(context).size.height;

  // ----------------------------------------------------------
  // DISPOSE CONTROLLERS
  // ----------------------------------------------------------

  @override
  void dispose() {
    fssaiController.dispose();
    gstController.dispose();
    aadharController.dispose();
    panController.dispose();
    nameController.dispose();
    accountController.dispose();
    confirmAccountController.dispose();
    ifscController.dispose();
    bankController.dispose();

    super.dispose();
  }

  // ==========================================================
  // MAIN BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),

      child: Scaffold(
        backgroundColor: pageBgColor,

        appBar: buildAppBar(),

        body: Form(
          key: formKey,

          child: Column(
            children: [

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.045,
                    vertical: height * 0.018,
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // DOCUMENTATION BANNER
                      buildDocumentationBanner(),

                      SizedBox(height: height * 0.025),

                      // FSSAI LICENCE
                      buildSectionCard(
                        title: 'FSSAI Licence',
                        children: [

                          buildTextField(
                            label: 'License Number',
                            hint: 'Enter your Licence Number...',
                            controller: fssaiController,
                          ),

                          SizedBox(height: height * 0.022),

                          buildUploadHeading(),

                          buildUploadRow([
                            UploadItem(
                              title: 'Front',
                              id: 'fssai_front',
                            ),
                          ]),
                        ],
                      ),

                      // GST CERTIFICATE
                      buildSectionCard(
                        title: 'GST Certificate',
                        children: [

                          buildTextField(
                            label: 'GST Number',
                            hint: 'Enter your GST Number...',
                            controller: gstController,
                          ),

                          SizedBox(height: height * 0.022),

                          buildUploadHeading(),

                          buildUploadRow([
                            UploadItem(
                              title: 'Front',
                              id: 'gst_front',
                            ),
                          ]),
                        ],
                      ),

                      // AADHAR CARD
                      buildSectionCard(
                        title: 'Aadhar Card',
                        children: [

                          buildTextField(
                            label: 'UID',
                            hint: 'Enter your Aadhar Number...',
                            controller: aadharController,
                            keyboardType: TextInputType.number,
                          ),

                          SizedBox(height: height * 0.022),

                          buildUploadHeading(),

                          buildUploadRow([
                            UploadItem(
                              title: 'Front',
                              id: 'aadhar_front',
                            ),
                            UploadItem(
                              title: 'Back',
                              id: 'aadhar_back',
                            ),
                          ]),
                        ],
                      ),

                      // PAN CARD
                      buildSectionCard(
                        title: 'PAN Number',
                        children: [

                          buildTextField(
                            label: 'UID',
                            hint: 'Enter your PAN Number...',
                            controller: panController,
                          ),

                          SizedBox(height: height * 0.022),

                          buildUploadHeading(),

                          buildUploadRow([
                            UploadItem(
                              title: 'Front',
                              id: 'pan_front',
                            ),
                          ]),
                        ],
                      ),

                      // ACCOUNT DETAILS
                      buildSectionCard(
                        title: 'Account Details',
                        children: [

                          buildTextField(
                            label: 'Name',
                            hint: 'Enter your name...',
                            controller: nameController,
                          ),

                          buildTextField(
                            label: 'Account Number',
                            hint: 'Enter your account number...',
                            controller: accountController,
                            keyboardType: TextInputType.number,
                          ),

                          buildTextField(
                            label: 'Confirm Acc. Number',
                            hint: 'Re-enter your account number...',
                            controller: confirmAccountController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value != accountController.text) {
                                return 'Account numbers do not match';
                              }
                              return null;
                            },
                          ),

                          buildTextField(
                            label: 'IFSC Code',
                            hint: 'Enter IFSC code...',
                            controller: ifscController,
                          ),

                          buildTextField(
                            label: 'Bank Name',
                            hint: 'Enter bank name...',
                            controller: bankController,
                          ),

                          SizedBox(height: height * 0.012),

                          buildUploadHeading(
                            title: 'Attached Cancelled Cheque/Passbook',
                          ),

                          buildUploadRow([
                            UploadItem(
                              title: 'Front',
                              id: 'bank_front',
                            ),
                          ]),
                        ],
                      ),

                      SizedBox(height: height * 0.01),
                    ],
                  ),
                ),
              ),

              // FIXED SAVE BUTTON
              buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // APP BAR
  // ==========================================================

  PreferredSizeWidget buildAppBar() {

    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: Colors.black26,
      automaticallyImplyLeading: false,
      titleSpacing: 0,

      title: Row(
        children: [

          SizedBox(width: width * 0.045),

          GestureDetector(
            onTap: () => Navigator.pop(context),

            child: Icon(
              Icons.arrow_back,
              color: darkText,
              size: width * 0.065,
            ),
          ),

          SizedBox(width: width * 0.07),

          Text(
            'Documents',
            style: TextStyle(
              fontSize: width * 0.043,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // DOCUMENTATION BANNER
  // ==========================================================

  Widget buildDocumentationBanner() {

    return Container(
      width: double.infinity,

      padding: EdgeInsets.symmetric(
        horizontal: width * 0.035,
        vertical: height * 0.018,
      ),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E5),
        borderRadius: BorderRadius.circular(width * 0.025),
        border: Border.all(
          color: const Color(0xFFFFE1CB),
        ),
        boxShadow: cardShadow,
      ),

      child: Row(
        children: [

          Image.asset(
            'assets/images2/lock.png',
            width: width * 0.15,
            height: height * 0.065,
            fit: BoxFit.contain,

            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.lock_outline,
                color: orangeColor,
                size: width * 0.12,
              );
            },
          ),

          SizedBox(width: width * 0.035),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  'Documentations',
                  style: TextStyle(
                    fontSize: width * 0.034,
                    fontWeight: FontWeight.w700,
                    color: darkText,
                  ),
                ),

                SizedBox(height: height * 0.006),

                Text(
                  'You can manage your bank account '
                      'and UPI. It’s easy',
                  style: TextStyle(
                    fontSize: width * 0.029,
                    height: 1.3,
                    color: greyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // COMMON SECTION CARD
  // ==========================================================

  Widget buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {

    return Container(
      width: double.infinity,

      margin: EdgeInsets.only(
        bottom: height * 0.022,
      ),

      padding: EdgeInsets.symmetric(
        horizontal: width * 0.035,
        vertical: height * 0.018,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(width * 0.025),
        border: Border.all(
          color: const Color(0xFFEAEAEA),
        ),
        boxShadow: cardShadow,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // SECTION TITLE
          Text(
            title,
            style: TextStyle(
              fontSize: width * 0.039,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),

          SizedBox(height: height * 0.005),

          // ORANGE LINE
          Container(
            width: width * 0.075,
            height: 2.5,
            decoration: BoxDecoration(
              color: orangeColor,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          SizedBox(height: height * 0.018),

          ...children,
        ],
      ),
    );
  }

  // ==========================================================
  // COMMON TEXT FIELD
  // ==========================================================

  Widget buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {

    return Padding(
      padding: EdgeInsets.only(
        bottom: height * 0.014,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Padding(
            padding: EdgeInsets.only(
              left: width * 0.035,
              bottom: height * 0.005,
            ),

            child: Text(
              label,
              style: TextStyle(
                fontSize: width * 0.031,
                fontWeight: FontWeight.w600,
                color: darkText,
              ),
            ),
          ),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(width * 0.025),
              border: Border.all(
                color: borderColor,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),

            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              validator: validator,

              style: TextStyle(
                fontSize: width * 0.032,
                color: darkText,
              ),

              decoration: InputDecoration(
                hintText: hint,

                hintStyle: TextStyle(
                  fontSize: width * 0.029,
                  color: const Color(0xFFAAAAAA),
                ),

                contentPadding: EdgeInsets.symmetric(
                  horizontal: width * 0.035,
                  vertical: height * 0.014,
                ),

                isDense: true,
                border: InputBorder.none,

                errorStyle: TextStyle(
                  fontSize: width * 0.026,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // UPLOAD HEADING
  // ==========================================================

  Widget buildUploadHeading({
    String title = 'Upload Photo',
  }) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: TextStyle(
            fontSize: width * 0.032,
            fontWeight: FontWeight.w600,
            color: darkText,
          ),
        ),

        SizedBox(height: height * 0.004),

        Text(
          '(Max file size 200KB)',
          style: TextStyle(
            fontSize: width * 0.027,
            color: greyText,
          ),
        ),

        SizedBox(height: height * 0.012),
      ],
    );
  }

  // ==========================================================
  // UPLOAD ROW
  // ==========================================================

  Widget buildUploadRow(List<UploadItem> items) {

    return Wrap(
      spacing: width * 0.07,
      runSpacing: height * 0.015,

      children: items.map((item) {

        return buildUploadBox(
          title: item.title,
          id: item.id,
        );

      }).toList(),
    );
  }

  // ==========================================================
  // SINGLE UPLOAD BOX
  // ==========================================================

  Widget buildUploadBox({
    required String title,
    required String id,
  }) {

    final XFile? image = selectedImages[id];

    final PlatformFile? document = selectedDocuments[id];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        InkWell(
          borderRadius: BorderRadius.circular(9),

          onTap: () {
            showUploadOptions(id);
          },

          child: Container(
            width: width * 0.19,
            height: width * 0.19,

            decoration: BoxDecoration(
              color: const Color(0xFFFCFCFC),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: const Color(0xFFDADADA),
                style: BorderStyle.solid,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),

            child: Stack(
              children: [

                // SELECTED IMAGE
                if (image != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(image.path),
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  )

                // SELECTED DOCUMENT
                else if (document != null)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        Icon(
                          Icons.description_outlined,
                          color: orangeColor,
                          size: width * 0.075,
                        ),

                        Padding(
                          padding: const EdgeInsets.all(3),
                          child: Text(
                            document.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.019,
                              color: darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )

                // EMPTY UPLOAD BOX
                else
                  Center(
                    child: Icon(
                      Icons.add_circle_outline,
                      color: orangeColor,
                      size: width * 0.065,
                    ),
                  ),

                // REMOVE SELECTED FILE
                if (image != null || document != null)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedImages.remove(id);
                          selectedDocuments.remove(id);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        SizedBox(height: height * 0.005),

        Text(
          title,
          style: TextStyle(
            fontSize: width * 0.028,
            fontWeight: FontWeight.w500,
            color: darkText,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // CAMERA / GALLERY / DOCUMENT OPTIONS
  // ==========================================================

  void showUploadOptions(String id) {

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
      ),

      builder: (sheetContext) {

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(width * 0.05),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  width: width * 0.12,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                SizedBox(height: height * 0.02),

                Text(
                  'Upload Document',
                  style: TextStyle(
                    fontSize: width * 0.042,
                    fontWeight: FontWeight.w700,
                    color: darkText,
                  ),
                ),

                SizedBox(height: height * 0.02),

                buildOptionTile(
                  icon: Icons.camera_alt_outlined,
                  title: 'Camera',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    pickImage(id, ImageSource.camera);
                  },
                ),

                buildOptionTile(
                  icon: Icons.photo_library_outlined,
                  title: 'Gallery',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    pickImage(id, ImageSource.gallery);
                  },
                ),

                buildOptionTile(
                  icon: Icons.folder_outlined,
                  title: 'Document',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    pickDocument(id);
                  },
                ),

                SizedBox(height: height * 0.01),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // OPTION TILE
  // ==========================================================

  Widget buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {

    return ListTile(
      onTap: onTap,

      leading: Icon(
        icon,
        color: orangeColor,
        size: width * 0.06,
      ),

      title: Text(
        title,
        style: TextStyle(
          fontSize: width * 0.035,
          fontWeight: FontWeight.w500,
          color: darkText,
        ),
      ),

      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 15,
        color: greyText,
      ),
    );
  }

  // ==========================================================
  // PICK IMAGE FROM CAMERA / GALLERY
  // ==========================================================

  Future<void> pickImage(
      String id,
      ImageSource source,
      ) async {

    try {

      final XFile? image = await imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image == null) return;

      final int fileSize = await image.length();

      if (fileSize > maxFileSize) {
        showMessage('Image size must be less than 200KB');
        return;
      }

      setState(() {
        selectedImages[id] = image;
        selectedDocuments.remove(id);
      });

    } catch (e) {
      showMessage('Unable to select image');
    }
  }

  // ==========================================================
  // PICK DOCUMENT
  // ==========================================================


  Future<void> pickDocument(String id) async {
    try {
      // STEP 1: Open document picker
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'jpg',
          'jpeg',
          'png',
        ],
      );

      // STEP 2: Check cancellation
      if (result.isEmpty) return;

      // STEP 3: Get selected file
      final PlatformFile file = result.first;

      // STEP 4: Check file size (200 KB)
      final int? fileSize = await file.length();

      if (fileSize == null) {
        showMessage('Unable to check file size');
        return;
      }

      if (fileSize > maxFileSize) {
        showMessage('File size must be less than 200KB');
        return;
      }

      // STEP 5: Check file path
      if (file.path == null) {
        showMessage('Unable to access selected file');
        return;
      }

      // STEP 6: Save selected document
      setState(() {
        selectedDocuments[id] = file;
        selectedImages.remove(id);
      });

    } catch (e) {
      showMessage('Unable to select document');
    }
  }


  // ==========================================================
  // SHOW MESSAGE
  // ==========================================================

  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: darkText,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================================
  // SAVE BUTTON
  // ==========================================================

  Widget buildSaveButton() {

    return Container(
      color: pageBgColor,

      padding: EdgeInsets.fromLTRB(
        width * 0.045,
        height * 0.012,
        width * 0.045,
        height * 0.02,
      ),

      child: SafeArea(
        top: false,

        child: SizedBox(
          width: double.infinity,
          height: height * 0.058,

          child: ElevatedButton(

            onPressed: () {

              FocusScope.of(context).unfocus();

              if (formKey.currentState!.validate()) {

                showMessage(
                  'All entered details are valid',
                );

              }
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: orangeColor,
              foregroundColor: Colors.white,
              elevation: 5,
              shadowColor: Colors.black38,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(width * 0.025),
              ),
            ),

            child: Text(
              'SAVE',
              style: TextStyle(
                fontSize: width * 0.039,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// UPLOAD ITEM MODEL
// ============================================================

class UploadItem {

  final String title;
  final String id;

  UploadItem({
    required this.title,
    required this.id,
  });
}
