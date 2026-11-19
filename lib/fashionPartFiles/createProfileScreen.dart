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
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 60),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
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
                    child: const Icon(
                      Icons.close,
                      size: 25,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 18),

                  const Expanded(
                    child: Text(
                      textAlign: TextAlign.center,
                      "Profile Picture",
                      style: TextStyle(
                        fontSize: 18,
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
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: const Text(
                              "Remove profile picture?",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                },
                                child: const Text(
                                  "Cancel",
                                  style: TextStyle(
                                      color: Colors.grey,
                                    fontSize: 15,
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
                                child: const Text(
                                  "Remove",
                                  style: TextStyle(
                                      color: Color(0xFFF58220),
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: const Icon(
                      Icons.delete_outline,
                      size: 25,
                      color: Color(0xFFF58220),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),

              // Camera option
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: orange,
                  size: 26,
                ),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickImage(ImageSource.camera);
                },
              ),

              // Gallery option
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: orange,
                  size: 26,
                ),
                title: const Text("Gallery"),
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

    // Name validation
    if (name.isEmpty) {
      showMessage('Please enter your name');
      return;
    }

    // Mobile number validation
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      showMessage('Please enter a valid 10-digit mobile number');
      return;
    }

    // Email validation
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showMessage('Please enter a valid email address');
      return;
    }

    // Password validation
    if (password.isEmpty || confirmPassword.isEmpty) {
      showMessage('Please enter both passwords');
      return;
    }

    if (password != confirmPassword) {
      showMessage('Passwords do not match');
      return;
    }

    // Profile ID validation
    if (widget.profileId <= 0) {
      showMessage('Invalid profile ID. Please sign up again.');
      return;
    }

    // Token validation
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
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
                    decoration: const BoxDecoration(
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
                padding: const EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  24,
                ),

                child: Column(
                  children: [
                    // TOP CONTENT
                    const SizedBox(height: 20),

                    const Text(
                      "Create your Profile",
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25),
                      child: Text(
                        "Complete your profile and explore a world of connections",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF757575),
                          height: 1.4,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // PROFILE IMAGE
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: orange,
                              width: 1.5,
                            ),
                          ),

                          child: ClipOval(
                            child: profileImage != null
                                ? Image.file(
                              profileImage!,
                              fit: BoxFit.cover,
                            )
                                : Container(
                              color: Colors.white,
                              child: Image.asset(
                                "assets/images/person.png",
                              ),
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
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: orange,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // ACCOUNT SECTION
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          const SizedBox(height: 5),

                          const Text(
                            "Account",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3D3D3D),
                            ),
                          ),
                          const SizedBox(height: 10,),

                          const Text(
                            "Add your details to create your profile and\nstart connecting on ConnectMe." ,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.3,
                              color: Color(0xFF666666),
                            ),
                          ),

                          const SizedBox(height: 25,),

                          // NAME
                          TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              hintText: "Enter Your Name",
                              prefixIcon: const Icon(Icons.person),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding:
                              const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(10),
                                borderSide:
                                const BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(10),
                                borderSide:
                                const BorderSide(
                                  color: orange,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12,),

                          // MOBILE NUMBER
                          TextField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            decoration: InputDecoration(
                              hintText: "Enter Mobile Number",
                              prefixIcon: const Icon(Icons.smartphone_rounded),
                              filled: true,
                              fillColor: Colors.white,
                              counterText: "",
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: orange,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12,),

                          // EMAIL
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: "Enter Email I'd",
                              prefixIcon: const Icon(Icons.email_outlined),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding:
                              const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(10),
                                borderSide:
                                const BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(10),
                                borderSide:
                                const BorderSide(
                                  color: orange,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12,),

                          Text(
                            "Security",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12,),

                          // PASSWORD
                          TextField(
                            controller: passwordController,
                            obscureText: !isPasswordVisible,
                            decoration: InputDecoration(
                              hintText: "Enter Your Password",
                              prefixIcon: const Icon(Icons.lock_open_rounded),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 12,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: orange,
                                ),
                              ),
                              suffixIcon: IconButton(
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
                            ),
                          ),

                          const SizedBox(height: 12,),

                          // CONFIRM PASSWORD
                          TextField(
                            controller: confirmPasswordController,
                            obscureText: !isConfirmPasswordVisible,
                            decoration: InputDecoration(
                              hintText: "Confirm Your Password",
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 12,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: borderColor,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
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

                          const SizedBox(height: 35,),

                          SizedBox(
                            width: double.infinity,
                            height: 45,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : createProfile,

                              style: ElevatedButton.styleFrom(
                                backgroundColor: orange,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: orange,
                                disabledForegroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),

                              child: isLoading
                                  ? const SizedBox(
                                height: 21,
                                width: 21,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Text(
                                "NEXT",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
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
