import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'dashboardScreen.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:provider/provider.dart';
import '../user_provider.dart';

class CreateProfileScreen extends StatefulWidget {
  final String mobileNumber;
  final int profileId;
  final String bearerToken;

  const CreateProfileScreen({
    super.key,
    required this.mobileNumber,
    required this.profileId,
    required this.bearerToken,
  });

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {

  // Responsive helpers: keep the existing layout proportions on every screen.
  double s(double value) {
    final width = MediaQuery.of(context).size.width;
    return value * (width / 411).clamp(0.85, 1.25);
  }

  double v(double value) {
    final height = MediaQuery.of(context).size.height;
    return value * (height / 890).clamp(0.80, 1.20);
  }

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  static const Color bgColor = Color(0xFFFFF7F0);
  static const Color orange =  Color(0xFFF58220);
  static const borderColor =  Color(0xFFE6E0DA);

  bool isLoading = false;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  File? profileImage;

  void showProfilePictureOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(s(20), v(20), s(20), v(60)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(s(22)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(sheetContext),
                    child: Icon(
                      Icons.close,
                      size: s(25),
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(width: s(18)),

                  Expanded(
                    child: Text(
                      textAlign: TextAlign.center,
                      "Profile Picture",
                      style: TextStyle(
                        fontSize: s(18),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(s(16)),
                            ),
                            title: Text(
                              "Remove profile picture?",
                              style: TextStyle(
                                fontSize: s(18),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                },
                                child: Text(
                                  "Cancel",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: s(15),
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    profileImage = null;
                                  });
                                  Navigator.pop(dialogContext);
                                  Navigator.pop(sheetContext);
                                },
                                child: Text(
                                  "Remove",
                                  style: TextStyle(
                                    color: Color(0xFFF58220),
                                    fontSize: s(15),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: Icon(
                      Icons.delete_outline,
                      size: s(25),
                      color: Color(0xFFF58220),
                    ),
                  ),
                ],
              ),

              SizedBox(height: v(20)),
              const Divider(),
              SizedBox(height: v(12)),

              // Camera option
              ListTile(
                leading: Icon(
                  Icons.camera_alt_outlined,
                  color: orange,
                  size: s(26),
                ),
                title: Text("Camera"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickImage(ImageSource.camera);
                },
              ),

              // Gallery option
              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: orange,
                  size: s(26),
                ),
                title: Text("Gallery"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: source,
    );
    if (image != null) {
      setState(() {
        profileImage = File(image.path);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    phoneController.text = widget.mobileNumber;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<String?> convertToBase64(String? path) async {
    try {
      if (path == null || path.isEmpty) {
        return null;
      }

      final compressedBytes = await FlutterImageCompress.compressWithFile(
        path,
        minWidth: 800,
        minHeight: 800,
        quality: 40,
        format: CompressFormat.jpeg,
      );

      if (compressedBytes == null || compressedBytes.isEmpty) {
        debugPrint('Image compression failed');
        return null;
      }

      final base64String = base64Encode(compressedBytes);

      debugPrint('========== COMPRESSED IMAGE ==========');
      debugPrint('Original path: $path');
      debugPrint('Compressed size: ${compressedBytes.length} bytes');
      debugPrint('Base64 length: ${base64String.length}');
      debugPrint('======================================');

      return base64String;
    } catch (e) {
      debugPrint('BASE64 CONVERSION ERROR: $e');
      return null;
    }
  }

  Future<void> createProfile() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // NAME VALIDATION
    if (name.isEmpty) {
      showMessage('Please enter your name');
      return;
    }

    if (name.length < 2 || name.length > 50) {
      showMessage('Name must be between 2 and 50 characters');
      return;
    }

    if (RegExp(r'\d').hasMatch(name)) {
      showMessage('Name should not contain numbers');
      return;
    }

// MOBILE VALIDATION
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      showMessage('Please enter a valid 10-digit mobile number');
      return;
    }

// EMAIL VALIDATION
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showMessage('Please enter a valid email address');
      return;
    }

// PASSWORD VALIDATION
    if (password.isEmpty) {
      showMessage('Please enter your password');
      return;
    }

    if (password.length < 8) {
      showMessage('Password must contain at least 8 characters');
      return;
    }

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      showMessage('Password must contain an uppercase letter');
      return;
    }

    if (!RegExp(r'[a-z]').hasMatch(password)) {
      showMessage('Password must contain a lowercase letter');
      return;
    }

    if (!RegExp(r'[0-9]').hasMatch(password)) {
      showMessage('Password must contain a number');
      return;
    }

    if (!RegExp(r'[@#$!%^&*]').hasMatch(password)) {
      showMessage('Password must contain a special character');
      return;
    }

// CONFIRM PASSWORD
    if (confirmPassword.isEmpty) {
      showMessage('Please confirm your password');
      return;
    }

    if (password != confirmPassword) {
      showMessage('Passwords do not match');
      return;
    }

// PROFILE ID VALIDATION
    if (widget.profileId <= 0) {
      showMessage('Invalid profile ID. Please sign up again.');
      return;
    }

// TOKEN VALIDATION
    if (widget.bearerToken.trim().isEmpty) {
      showMessage(
        'Authentication token is missing. Please sign in again.',
      );
      return;
    }

    // Prevent duplicate requests
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      final Map<String, dynamic> requestBody = {
        'id': widget.profileId,
        'role_id': 11,
        'name': name,
        'contact': phone,
        'emailid': email,
        'password': password,
        'password_confirmation': confirmPassword,
      };

      // Optional profile image
      if (profileImage != null) {
        final base64Image =
        await convertToBase64(profileImage!.path);
        if (base64Image == null) {
          showMessage(
            'Unable to process image. Please select another photo.',
          );
          return;
        }
        // Keep the same image format expected by your existing API.
        requestBody['image'] = 'data:image/jpeg;base64,$base64Image';
      } else {
        debugPrint('IMAGE DEBUG: No profile image selected');
      }

      const apiUrl = 'https://dizitalcodes.com/api/v1/fashion/profile';

      debugPrint('Profile API URL: $apiUrl');
      debugPrint('Profile ID: ${widget.profileId}');
      debugPrint('PROFILE REQUEST: ${requestBody.keys.toList()}');
      debugPrint('IMAGE BASE64 LENGTH: ${(requestBody['image'] as String?)?.length ?? 0}',
      );

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${widget.bearerToken}',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('Profile API status: ${response.statusCode}');
      debugPrint('Profile API response: ${response.body}');

      if (!mounted) return;

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        showMessage('Invalid response received from server.');
        return;
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded is Map &&
          decoded['success'] == true) {
        showMessage(
          decoded['message']?.toString() ??
              'Profile created successfully',
        );

        final profileId = decoded['data']?['id'];

        debugPrint('FASHION PROFILE ID: $profileId');
        debugPrint('SIGNUP API ID: ${widget.profileId}');

// SAVE USER DATA IN PROVIDER
        context.read<UserProvider>().setUserData(
          signupId: widget.profileId.toString(),
          profileId: profileId?.toString() ?? '',
          bearerToken: widget.bearerToken,
          ownerName: name,
          mobileNumber: phone,
          email: email,
        );

// NAVIGATE TO DASHBOARD
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardScreen(
              bearerToken: widget.bearerToken,
              profileId: profileId?.toString(),
            ),
          ),
        );

      } else {
        if (decoded is Map && decoded['errors'] != null) {
          debugPrint(
            'Profile validation errors: ${decoded['errors']}',
          );
        }

        final message = decoded is Map
            ? decoded['message']?.toString() ??
            'Profile creation failed'
            : 'Profile creation failed';

        showMessage(message);
      }
    } catch (e) {
      debugPrint('Profile API error: $e');

      if (mounted) {
        showMessage('Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void showFieldInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s(16)),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: s(18),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF333333),
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: s(14),
              height: 1.6,
              color: const Color(0xFF666666),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                "Got it",
                style: TextStyle(
                  color: orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      body: Stack(
        children: [
          Positioned(
            top: v(0),
            left: s(0),
            right: s(0),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.35,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: 0.25,
                    child: Image.asset(
                      "assets/images/map.png",
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),

                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00FFF7F0),
                          Color(0x66FFF7F0),
                          Color(0xFFFFF7F0),
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.fromLTRB(s(20), v(16), s(20), v(24)),

                child: Column(
                  children: [
                    // TOP CONTENT
                    SizedBox(height: v(20)),

                    Text(
                      "Create your Profile",
                      style: TextStyle(
                        fontSize: s(25),
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),

                    SizedBox(height: v(10)),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(25)),
                      child: Text(
                        "Complete your profile and explore a world of connections",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: s(14),
                          color: Color(0xFF757575),
                          height: 1.4,
                        ),
                      ),
                    ),

                    SizedBox(height: v(30)),

                    // PROFILE IMAGE
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: s(100),
                          height: v(100),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFED8023),
                              width: s(2),
                            ),
                          ),
                          child: ClipOval(
                            child: profileImage != null
                                ? Image.file(
                              profileImage!,
                              width: s(100),
                              height: v(100),
                              fit: BoxFit.cover,
                            )
                                : Image.asset(
                              "assets/images/person.png",
                              width: s(100),
                              height: v(100),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        // EDIT BUTTON
                        Positioned(
                          right: -1,
                          bottom: -1,
                          child: GestureDetector(
                            onTap: showProfilePictureOptions,
                            child: Container(
                              width: s(30),
                              height: v(30),
                              decoration: BoxDecoration(
                                color: orange,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.edit,
                                size: s(20),
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: v(10)),

                    // ACCOUNT SECTION
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(13), ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          SizedBox(height: v(5)),

                          Text(
                            "Account",
                            style: TextStyle(
                              fontSize: s(20),
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3D3D3D),
                            ),
                          ),
                          SizedBox(height: v(10),),

                          Text(
                            "Add your details to create your profile and\nstart connecting on ConnectMe." ,
                            style: TextStyle(
                              fontSize: s(14),
                              height: 1.3,
                              color: Color(0xFF666666),
                            ),
                          ),

                          SizedBox(height: v(25),),

                          // NAME
                          TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              hintText: "Enter Your Name",
                              prefixIcon: Icon(Icons.person),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.info_outline, color: Colors.grey),
                                onPressed: () {
                                  showFieldInfo(
                                    "Name Information",
                                    "Enter your full name.\n\n"
                                        "• Minimum 2 characters\n"
                                        "• Maximum 50 characters\n"
                                        "• Avoid entering numbers.",
                                  );
                                },
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding:
                              EdgeInsets.symmetric(vertical: v(14), ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(s(10)),
                                borderSide:
                                BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(s(10)),
                                borderSide:
                                BorderSide(
                                  color: orange,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: v(12),),

                          // MOBILE NUMBER
                          TextField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            decoration: InputDecoration(
                              hintText: "Enter Mobile Number",
                              prefixIcon: Icon(Icons.smartphone_rounded),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.info_outline, color: Colors.grey),
                                onPressed: () {
                                  showFieldInfo(
                                    "Mobile Number",
                                    "Enter your 10-digit Indian mobile number.\n\n"
                                        "• Must contain exactly 10 digits\n"
                                        "• Number must start with 6, 7, 8 or 9.",
                                  );
                                },
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              counterText: "",
                              contentPadding: EdgeInsets.symmetric(vertical: v(14), ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(s(10)),
                                borderSide: BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(s(10)),
                                borderSide: BorderSide(
                                  color: orange,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: v(12),),

                          // EMAIL
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: "Enter Email I'd",
                              prefixIcon: Icon(Icons.email_outlined),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.info_outline, color: Colors.grey),
                                onPressed: () {
                                  showFieldInfo(
                                    "Email Information",
                                    "Enter a valid email address.\n\n"
                                        "Example: mansi@gmail.com\n\n"
                                        "Make sure your email contains @ and a valid domain.",
                                  );
                                },
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding:
                              EdgeInsets.symmetric(vertical: v(14), ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(s(10)),
                                borderSide:
                                BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(s(10)),
                                borderSide:
                                BorderSide(
                                  color: orange,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: v(12),),

                          Text(
                            "Security",
                            style: TextStyle(
                              fontSize: s(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: v(12),),

                          // PASSWORD
                          TextField(
                            controller: passwordController,
                            obscureText: !isPasswordVisible,
                            decoration: InputDecoration(
                              hintText: "Enter Your Password",
                              prefixIcon: Icon(Icons.lock_open_rounded),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: EdgeInsets.symmetric(vertical: v(14), horizontal: s(12), ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(s(10)),
                                borderSide: BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(s(10)),
                                borderSide: BorderSide(
                                  color: orange,
                                ),
                              ),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.info_outline,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      showFieldInfo(
                                        "Password Requirements",
                                        "Create a strong password using these rules:\n\n"
                                            "• Minimum 8 characters\n"
                                            "• At least 1 uppercase letter (A-Z)\n"
                                            "• At least 1 lowercase letter (a-z)\n"
                                            "• At least 1 number (0-9)\n"
                                            "• At least 1 special character (@, #, \$, !)\n\n"
                                            "Example: Mansi@123",
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      isPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        isPasswordVisible = !isPasswordVisible;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: v(12),),

                          // CONFIRM PASSWORD
                          TextField(
                            controller: confirmPasswordController,
                            obscureText: !isConfirmPasswordVisible,
                            decoration: InputDecoration(
                              hintText: "Confirm Your Password",
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: EdgeInsets.symmetric(vertical: v(14), horizontal: s(12), ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(s(10)),
                                borderSide: BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(s(10)),
                                borderSide: BorderSide(
                                  color: orange,
                                ),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  isConfirmPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    isConfirmPasswordVisible = !isConfirmPasswordVisible;
                                  });
                                },
                              ),
                            ),
                          ),

                          SizedBox(height: v(35),),

                          SizedBox(
                            width: double.infinity,
                            height: v(45),
                            child: ElevatedButton(
                              onPressed: isLoading ? null : createProfile,

                              style: ElevatedButton.styleFrom(
                                backgroundColor: orange,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: orange,
                                disabledForegroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(s(10)),
                                ),
                              ),

                              child: isLoading
                                  ? SizedBox(
                                height: v(21),
                                width: s(21),
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: s(2),
                                ),
                              )
                                  : Text(
                                "NEXT",
                                style: TextStyle(
                                  fontSize: s(16),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: s(0.6),
                                ),
                              ),
                            ),
                          ),
                        ],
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
}

