import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../user_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

const Color orange = Color(0xFFF58220);
const Color pageBg = Color(0xFFF2F2F2);
const Color fieldBorder = Color(0xFFE6E0DA);

class StoreInfoScreen extends StatefulWidget {
  const StoreInfoScreen({super.key});

  @override
  State<StoreInfoScreen> createState() => _StoreInfoScreenState();
}

class _StoreInfoScreenState extends State<StoreInfoScreen> {
  String? focusedField;

  final ownerController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final businessController = TextEditingController();
  final storeController = TextEditingController();
  final addressController = TextEditingController();
  final openingController = TextEditingController();
  final closingController = TextEditingController();
  final locationController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  File? storeImage;

  // STATE API DATA
  List<String> states = [];
  Map<String, int> stateIds = {};
  bool isLoadingStates = false;

  // CITY API DATA
  List<String> cities = [];
  Map<String, int> cityIds = {};
  bool isLoadingCities = false;

  // SELECTED STATE AND CITY
  String selectedState = '';
  String selectedCity = '';

  int? selectedStateId;
  int? selectedCityId;

  bool isStateDropdownActive = false;
  bool isCityDropdownActive = false;

  // LOCATION
  double? latitude;
  double? longitude;

  // SAVE API
  bool isSaving = false;

  final List<String> weekdays = [
    "Sunday",
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
  ];

  final Set<String> selectedDays = {};

  TimeOfDay? openingTime;
  TimeOfDay? closingTime;

  @override
  void initState() {
    super.initState();
    updateStepStatus();

    final user = context.read<UserProvider>();

    ownerController.text = user.ownerName ?? '';
    mobileController.text = user.mobileNumber ?? '';
    emailController.text = user.email ?? '';

    // Load states when screen opens
    loadStates();
  }

  @override
  void dispose() {
    ownerController.dispose();
    mobileController.dispose();
    emailController.dispose();
    businessController.dispose();
    storeController.dispose();
    addressController.dispose();
    openingController.dispose();
    closingController.dispose();
    locationController.dispose();

    super.dispose();
  }

  Future<void> updateStepStatus() async {
    final user = context.read<UserProvider>();

    final int? partnerId = int.tryParse(user.signupId ?? '');
    final String token = user.bearerToken ?? '';

    if (partnerId == null || token.isEmpty) return;

    try {
      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/fashion-information',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'partner_id': partnerId,
          'step_status': '1',
        }),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (decoded['success'] == true) {
          final String stepStatus =
              decoded['data']['step_status']?.toString() ?? '';

          debugPrint('STEP STATUS: $stepStatus');
        }
      }

      debugPrint('STEP STATUS RESPONSE: ${response.body}');
    } catch (e) {
      debugPrint('STEP STATUS ERROR: $e');
    }
  }

  // COMMON MESSAGE
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // API TIME FORMAT: HH:mm
  String formatApiTime(TimeOfDay? time) {
    if (time == null) return '';

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  // STATE API - GET
  Future<void> loadStates() async {
    if (isLoadingStates) return;

    setState(() {
      isLoadingStates = true;
    });

    try {
      const url =
          'https://dizitalcodes.com/api/v1/fashion/state-name';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
        },
      );

      debugPrint('STATE API STATUS: ${response.statusCode}');
      debugPrint('STATE API RESPONSE: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded['success'] == true) {
          final List<dynamic> data = decoded['data'];

          final Map<String, int> tempIds = {};

          final List<String> tempStates = data.map<String>((item) {
            final name = item['name'].toString();
            tempIds[name] = int.parse(item['id'].toString());
            return name;
          }).toList();

          if (!mounted) return;

          setState(() {
            states = tempStates;
            stateIds = tempIds;
          });
        } else {
          showMessage(
            decoded['message']?.toString() ?? 'Unable to load states',
          );
        }
      } else {
        showMessage('Unable to load states');
      }
    } catch (e) {
      debugPrint('STATE API ERROR: $e');
      showMessage('Something went wrong while loading states');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingStates = false;
        });
      }
    }
  }

  // CITY API - POST
  Future<void> loadCities(int stateId) async {
    if (isLoadingCities) return;

    setState(() {
      isLoadingCities = true;
      cities.clear();
      cityIds.clear();
      selectedCity = '';
      selectedCityId = null;
    });

    try {
      const url =
          'https://dizitalcodes.com/api/v1/fashion/city-name';

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'state_id': stateId,
        }),
      );

      debugPrint('CITY API STATUS: ${response.statusCode}');
      debugPrint('CITY API RESPONSE: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded['success'] == true) {
          final List<dynamic> data = decoded['data'];

          final Map<String, int> tempIds = {};

          final List<String> tempCities = data.map<String>((item) {
            final name = item['name'].toString();
            tempIds[name] = int.parse(item['id'].toString());
            return name;
          }).toList();

          if (!mounted) return;

          setState(() {
            cities = tempCities;
            cityIds = tempIds;
          });
        } else {
          showMessage(
            decoded['message']?.toString() ?? 'Unable to load cities',
          );
        }
      } else {
        showMessage('Unable to load cities');
      }
    } catch (e) {
      debugPrint('CITY API ERROR: $e');
      showMessage('Something went wrong while loading cities');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingCities = false;
        });
      }
    }
  }

  // SELECT STATE
  Future<void> selectState() async {
    if (isLoadingStates) {
      showMessage('Please wait, states are loading');
      return;
    }

    if (states.isEmpty) {
      await loadStates();
    }

    if (!mounted) return;

    if (states.isEmpty) {
      showMessage('No states available');
      return;
    }

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.65,
        child: SelectionSheet(
          title: "Select your State",
          items: states,
          selectedItem: selectedState,
        ),
      ),
    );

    if (result != null && mounted) {
      final int? id = stateIds[result];

      setState(() {
        selectedState = result;
        selectedStateId = id;

        selectedCity = '';
        selectedCityId = null;

        cities.clear();
        cityIds.clear();
      });

      if (id != null) {
        await loadCities(id);
      }
    }
  }

  // SELECT CITY
  Future<void> selectCity() async {
    if (selectedStateId == null) {
      showMessage('Please select your state first');
      return;
    }

    if (isLoadingCities) {
      showMessage('Please wait, cities are loading');
      return;
    }

    if (cities.isEmpty) {
      await loadCities(selectedStateId!);
    }

    if (!mounted) return;

    if (cities.isEmpty) {
      showMessage('No cities available for this state');
      return;
    }

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.65,
        child: SelectionSheet(
          title: "Select your City",
          items: cities,
          selectedItem: selectedCity,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        selectedCity = result;
        selectedCityId = cityIds[result];
      });
    }
  }

  // ACTUAL GOOGLE MAP PICKER
  Future<void> getCurrentLocation() async {
    try {
      final bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        showMessage('Please enable your device location');
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        showMessage('Please allow location permission');
        return;
      }

      // FIRST USE PREVIOUSLY AVAILABLE LOCATION
      double lat = latitude ?? 26.8467;
      double lng = longitude ?? 80.9462;

      try {
        final Position? lastPosition =
        await Geolocator.getLastKnownPosition();

        if (latitude == null &&
            longitude == null &&
            lastPosition != null) {
          lat = lastPosition.latitude;
          lng = lastPosition.longitude;
        }
      } catch (e) {
        debugPrint('LAST LOCATION ERROR: $e');
      }

      if (!mounted) return;

      // OPEN MAP WITHOUT WAITING FOR FRESH GPS
      final result = await showDialog<MapLocationResult>(
        context: context,
        barrierDismissible: false,
        builder: (_) => MapPickerDialog(
          initialLatitude: lat,
          initialLongitude: lng,
        ),
      );

      if (result != null && mounted) {
        setState(() {
          latitude = result.latitude;
          longitude = result.longitude;
          locationController.text = result.address;
          addressController.text = result.address;
        });
      }
    } catch (e) {
      debugPrint('MAP LOCATION ERROR: $e');
      showMessage('Unable to open map. Please try again.');
    }
  }

  // PICK STORE PHOTO
  Future<void> pickStorePhoto(ImageSource source) async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          storeImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('IMAGE PICKER ERROR: $e');
      showMessage('Unable to select image');
    }
  }

  void showStorePhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 55),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                      "Store Photo",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (storeImage != null)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          storeImage = null;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: const Icon(
                        Icons.delete_outline,
                        size: 25,
                        color: orange,
                      ),
                    )
                  else
                    const SizedBox(width: 25),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: orange,
                  size: 26,
                ),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickStorePhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: orange,
                  size: 26,
                ),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickStorePhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void removeStorePhoto() {
    setState(() {
      storeImage = null;
    });
  }

  // CHOOSE TIME
  Future<void> chooseTime(bool isOpening) async {
    final result = await showTimePicker(
      context: context,
      initialTime: isOpening
          ? (openingTime ?? const TimeOfDay(hour: 9, minute: 0))
          : (closingTime ?? const TimeOfDay(hour: 18, minute: 0)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: orange,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            timePickerTheme: const TimePickerThemeData(
              dialHandColor: orange,
              dialBackgroundColor: Color(0xFFFFE8D2),
              hourMinuteColor: Color(0xFFFFE8D2),
              hourMinuteTextColor: orange,
              dayPeriodColor: Color(0xFFFFE8D2),
              dayPeriodTextColor: orange,
              entryModeIconColor: orange,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result != null && mounted) {
      setState(() {
        if (isOpening) {
          openingTime = result;
          openingController.text = result.format(context);
        } else {
          closingTime = result;
          closingController.text = result.format(context);
        }
      });
    }
  }

  // SAVE STORE INFORMATION API
  Future<void> saveStoreInfo() async {
    if (isSaving) return;

    // REQUIRED FIELD VALIDATION
    if (ownerController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        businessController.text.trim().isEmpty ||
        storeController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      showMessage('Please fill all required store details');
      return;
    }

    if (selectedStateId == null || selectedCityId == null) {
      showMessage('Please select your state and city');
      return;
    }

    if (selectedDays.isEmpty) {
      showMessage('Please select working days');
      return;
    }

    if (openingTime == null || closingTime == null) {
      showMessage('Please select opening and closing time');
      return;
    }

    if (storeImage == null) {
      showMessage('Please upload your store photo');
      return;
    }

    if (latitude == null || longitude == null) {
      showMessage('Please get your current store location');
      return;
    }

    // PROVIDER DATA
    final user = context.read<UserProvider>();

    // IMPORTANT: partner_id = SIGNUP API ID
    final int? partnerId = int.tryParse(user.signupId ?? '');

    final String token = user.bearerToken ?? '';

    if (partnerId == null || token.isEmpty) {
      showMessage('User ID or authentication token is missing');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
// IMAGE COMPRESSION + SIZE VALIDATION
      final compressedImage =
      await FlutterImageCompress.compressWithFile(
        storeImage!.path,
        minWidth: 800,
        minHeight: 800,
        quality: 60,
        format: CompressFormat.jpeg,
      );

      if (compressedImage == null) {
        showMessage('Unable to compress store image');
        return;
      }

      if (compressedImage.length > 200 * 1024) {
        showMessage(
          'Image is still larger than 200 KB. Please select another image.',
        );
        return;
      }

      final String base64Image = base64Encode(compressedImage);

      // WORKING DAYS ARRAY
      final List<String> days = weekdays
          .where((day) => selectedDays.contains(day))
          .toList();

      // REQUEST BODY
      final Map<String, dynamic> requestBody = {
        'partner_id': partnerId,
        'owner': ownerController.text.trim(),
        'contact': int.tryParse(mobileController.text.trim()) ?? mobileController.text.trim(),
        'emailid': emailController.text.trim(),
        'legal_business_name': businessController.text.trim(),
        'store_name': storeController.text.trim(),
        'address': addressController.text.trim(),
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'state': selectedStateId,
        'city': selectedCityId,
        'days': days.toString(),
        'opening_time': formatApiTime(openingTime),
        'closing_time': formatApiTime(closingTime),
        'store_image': 'data:image/jpeg;base64,$base64Image',
      };

      const url =
          'https://dizitalcodes.com/api/v1/fashion/fashion-information';

      debugPrint('FASHION INFORMATION REQUEST: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('FASHION INFO STATUS: ${response.statusCode}');
      debugPrint('FASHION INFO RESPONSE: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (decoded['success'] == true) {
          showMessage(
            decoded['message']?.toString() ??
                'Store information saved successfully',
          );

          if (mounted) {
            Navigator.pop(context, true);
          }
        } else {
          showMessage(
            decoded['message']?.toString() ??
                'Unable to save store information',
          );
        }
      } else {
        showMessage(
          decoded['message']?.toString() ??
              'API error: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('FASHION INFORMATION API ERROR: $e');
      showMessage('Something went wrong while saving store information');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // SECTION TITLE
  Widget sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black54,
            ),
          ),
        ],
        const SizedBox(height: 5),
        SizedBox(
          width: 50,
          child: Divider(
            height: 3,
            thickness: 3,
            color: orange,
          ),
        ),
      ],
    );
  }

  // INPUT FIELD
  Widget inputField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    bool orangeBorder = false,
  }) {
    final bool isFocused = focusedField == hint;

    return SizedBox(
      height: 45,
      child: Focus(
        onFocusChange: (hasFocus) {
          setState(() {
            if (hasFocus) {
              focusedField = hint;
            } else if (focusedField == hint) {
              focusedField = null;
            }
          });
        },
        child: TextField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 20, right: 20),
              child: Icon(
                icon,
                size: 24,
                color: isFocused ? orange : Colors.grey.shade600,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 49,
              minHeight: 45,
            ),
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 0,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isFocused ? orange : fieldBorder,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: orange,
                width: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // STATE / CITY DROPDOWN
  Widget locationDropdown({
    required String hint,
    required String value,
    required VoidCallback onTap,
    required bool isActive,
  }) {
    return SizedBox(
      height: 45,
      child: Focus(
        onFocusChange: (hasFocus) {
          setState(() {
            if (hasFocus) {
              focusedField = hint;
            } else if (focusedField == hint) {
              focusedField = null;
            }
          });
        },
        child: Builder(
          builder: (context) {
            final bool isFocused = focusedField == hint;

            return InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 45,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isFocused || isActive
                        ? orange
                        : Colors.grey.shade400,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        value.isEmpty ? hint : value,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: value.isEmpty
                              ? Colors.grey.shade600
                              : Colors.black87,
                        ),
                      ),
                    ),
                    if ((hint == "Select your State" && isLoadingStates) ||
                        (hint == "Select your City" && isLoadingCities))
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: orange,
                        ),
                      )
                    else
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 25,
                        color: isFocused || isActive
                            ? orange
                            : Colors.black87,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }


  // WORKING DAY CHECKBOX
  Widget dayCheckbox(String day) {
    return InkWell(
      onTap: () {
        setState(() {
          if (selectedDays.contains(day)) {
            selectedDays.remove(day);
          } else {
            selectedDays.add(day);
          }
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 35,
            child: Checkbox(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              value: selectedDays.contains(day),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    selectedDays.add(day);
                  } else {
                    selectedDays.remove(day);
                  }
                });
              },
              activeColor: orange,
              side: const BorderSide(
                color: Colors.black26,
                width: 0.8,
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: const VisualDensity(
                horizontal: -4,
                vertical: -4,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(day, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  // OPENING / CLOSING TIME ROW
  Widget timingRow({
    required String label,
    required TextEditingController controller,
    required bool isOpening,
  }) {
    final time = isOpening ? openingTime : closingTime;

    Widget period(String value, bool selected) {
      return InkWell(
        onTap: () {
          setState(() {
            final oldTime = isOpening ? openingTime : closingTime;

            if (oldTime == null) {
              final initial = isOpening
                  ? const TimeOfDay(hour: 9, minute: 0)
                  : const TimeOfDay(hour: 18, minute: 0);

              if (isOpening) {
                openingTime = initial;
              } else {
                closingTime = initial;
              }
            }

            final current = isOpening ? openingTime! : closingTime!;

            int hour = current.hour % 12;

            if (value == "PM") {
              hour += 12;
            }

            final updated = TimeOfDay(
              hour: hour,
              minute: current.minute,
            );

            if (isOpening) {
              openingTime = updated;
              openingController.text = updated.format(context);
            } else {
              closingTime = updated;
              closingController.text = updated.format(context);
            }
          });
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? orange : Colors.black38,
              size: 25,
            ),
            const SizedBox(width: 10),
            Text(value, style: const TextStyle(fontSize: 14)),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: SizedBox(
            height: 45,
            child: TextField(
              controller: controller,
              readOnly: true,
              onTap: () => chooseTime(isOpening),
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Enter $label Time',
                hintStyle: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.grey.shade400,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: orange),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              period("AM", time != null && time.hour < 12),
              period("PM", time != null && time.hour >= 12),
            ],
          ),
        ),
      ],
    );
  }

  // BUILD UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.arrow_back, size: 25),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Store Info",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle("Owner Details"),
              const SizedBox(height: 20),

              inputField(
                hint: "Owner Name",
                icon: Icons.person,
                controller: ownerController,
              ),
              const SizedBox(height: 10),

              inputField(
                hint: "Owner Mobile Number",
                icon: Icons.phone_android,
                controller: mobileController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),

              inputField(
                hint: "Email ID",
                icon: Icons.email,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              sectionTitle(
                "Store Details",
                subtitle: "Onboard your brand",
              ),
              const SizedBox(height: 10),

              inputField(
                hint: "Legal Business Name",
                icon: Icons.business,
                controller: businessController,
              ),
              const SizedBox(height: 10),

              inputField(
                hint: "Store Name",
                icon: Icons.store,
                controller: storeController,
              ),
              const SizedBox(height: 10),

              inputField(
                hint: "Address",
                icon: Icons.location_on_outlined,
                controller: addressController,
              ),
              const SizedBox(height: 10),

              inputField(
                hint: "Store Location",
                icon: Icons.my_location,
                controller: locationController,
                readOnly: true,
                onTap: getCurrentLocation,
              ),

              const SizedBox(height: 20),

              const Text(
                "Location Map",
                style: TextStyle(
                  color: orange,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),

              locationDropdown(
                hint: "Select your State",
                value: selectedState,
                isActive: isStateDropdownActive,
                onTap: () async {
                  setState(() {
                    isStateDropdownActive = true;
                    isCityDropdownActive = false;
                  });

                  await selectState();

                  if (mounted) {
                    setState(() {
                      isStateDropdownActive = false;
                    });
                  }
                },
              ),

              const SizedBox(height: 10),

              locationDropdown(
                hint: "Select your City",
                value: selectedCity,
                isActive: isCityDropdownActive,
                onTap: () async {
                  setState(() {
                    isCityDropdownActive = true;
                    isStateDropdownActive = false;
                  });

                  await selectCity();

                  if (mounted) {
                    setState(() {
                      isCityDropdownActive = false;
                    });
                  }
                },
              ),

              const SizedBox(height: 25),

              // WORKING DAYS
              Container(
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        sectionTitle("Working Days"),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (selectedDays.length == weekdays.length) {
                                selectedDays.clear();
                              } else {
                                selectedDays.addAll(weekdays);
                              }
                            });
                          },
                          child: Text(
                            selectedDays.length == weekdays.length
                                ? "Unselect All"
                                : "Select All",
                            style: const TextStyle(
                              color: orange,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: weekdays.take(4).map(dayCheckbox).toList(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: weekdays.skip(4).map(dayCheckbox).toList(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              sectionTitle(
                "Upload your store Photo",
                subtitle: "(Max file size 200kb)",
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: showStorePhotoOptions,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (storeImage != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            storeImage!,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),

                      if (storeImage == null)
                        const Center(
                          child: Icon(
                            Icons.add_circle,
                            size: 25,
                            color: orange,
                          ),
                        ),

                      if (storeImage != null)
                        Positioned(
                          top: -7,
                          right: -7,
                          child: GestureDetector(
                            onTap: removeStorePhoto,
                            child: Container(
                              width: 21,
                              height: 21,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: orange,
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 15,
                                color: orange,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              sectionTitle("Opening and Closing Timing"),
              const SizedBox(height: 20),

              timingRow(
                label: "Opening",
                controller: openingController,
                isOpening: true,
              ),
              const SizedBox(height: 10),

              timingRow(
                label: "Closing",
                controller: closingController,
                isOpening: false,
              ),

              const SizedBox(height: 35),

              // SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveStoreInfo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    disabledBackgroundColor: orange.withValues(alpha: 0.7),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    "SAVE",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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
}

// REUSABLE STATE / CITY SELECTION SHEET
class SelectionSheet extends StatefulWidget {
  final String title;
  final List<String> items;
  final String selectedItem;

  const SelectionSheet({
    super.key,
    required this.title,
    required this.items,
    required this.selectedItem,
  });

  @override
  State<SelectionSheet> createState() => _SelectionSheetState();
}

class _SelectionSheetState extends State<SelectionSheet> {
  final TextEditingController searchController =
  TextEditingController();

  String searchText = '';
  String selected = '';

  @override
  void initState() {
    super.initState();
    selected = widget.selectedItem;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = widget.items
        .where(
          (item) => item.toLowerCase().contains(
        searchText.toLowerCase(),
      ),
    )
        .toList();

    return FractionallySizedBox(
      heightFactor: 0.96,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(15),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 10),

              Container(
                width: 52,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 15),

              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: widget.title == "Select your State"
                          ? "Search State..."
                          : "Search City...",
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 20, right: 20),
                        child: Icon(
                          Icons.search,
                          size: 24,
                          color: Colors.grey,
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 35,
                        minHeight: 40,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFFEAEAEA),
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
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    final isSelected = selected == item;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          selected = item;
                        });

                        Navigator.pop(context, item);
                      },
                      child: SizedBox(
                        height: 46,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(-10, 0),
                              child: SizedBox(
                                width: 15,
                                height: 15,
                                child: Checkbox(
                                  value: isSelected,
                                  onChanged: (value) {
                                    setState(() {
                                      selected = value == true ? item : '';
                                    });

                                    if (value == true) {
                                      Navigator.pop(context, item);
                                    }
                                  },
                                  activeColor: orange,
                                  side: const BorderSide(
                                    color: Colors.black26,
                                    width: 0.8,
                                  ),
                                  materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: const VisualDensity(
                                    horizontal: -4,
                                    vertical: -4,
                                  ),
                                ),
                              ),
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
      ),
    );
  }
}

// MAP LOCATION RESULT
class MapLocationResult {
  final double latitude;
  final double longitude;
  final String address;

  MapLocationResult({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

// GOOGLE MAP PICKER DIALOG
class MapPickerDialog extends StatefulWidget {
  final double initialLatitude;
  final double initialLongitude;

  const MapPickerDialog({
    super.key,
    required this.initialLatitude,
    required this.initialLongitude,
  });

  @override
  State<MapPickerDialog> createState() => _MapPickerDialogState();
}

class _MapPickerDialogState extends State<MapPickerDialog> {
  GoogleMapController? mapController;

  late LatLng selectedPosition;

  String selectedAddress = '';
  bool isLoadingAddress = true;
  bool isLocating = false;

  int _addressRequestId = 0;

  @override
  void initState() {
    super.initState();
    // selectedPosition = LatLng(
    //   widget.initialLatitude,
    //   widget.initialLongitude,
    // );
    selectedPosition = (widget.initialLatitude == 0 && widget.initialLongitude == 0)
        ? const LatLng(26.8467, 80.9462) // Lucknow fallback
        : LatLng(widget.initialLatitude, widget.initialLongitude);

    getAddressFromCoordinates();
  }

  @override
  void dispose() {
    mapController?.dispose();
    super.dispose();
  }

  // LAT/LNG -> ADDRESS
  Future<void> getAddressFromCoordinates() async {
    if (!mounted) return;

    final int requestId = ++_addressRequestId;

    setState(() {
      isLoadingAddress = true;
    });

    String address = '';

    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        selectedPosition.latitude,
        selectedPosition.longitude,
      );

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;

        final List<String> parts = [
          place.name ?? '',
          place.street ?? '',
          place.subLocality ?? '',
          place.locality ?? '',
          place.subAdministrativeArea ?? '',
          place.administrativeArea ?? '',
          place.postalCode ?? '',
          place.country ?? '',
        ];

        final List<String> uniqueParts = [];
        for (final part in parts) {
          final value = part.trim();
          if (value.isEmpty) continue;

          final exists = uniqueParts.any(
                (e) =>
            e.toLowerCase() == value.toLowerCase() ||
                e.toLowerCase().contains(value.toLowerCase()),
          );

          if (!exists) uniqueParts.add(value);
        }

        address = uniqueParts.join(', ');
      }
    } catch (e) {
      debugPrint('REVERSE GEOCODING ERROR: $e');
    }

    if (!mounted || requestId != _addressRequestId) return;

    setState(() {
      selectedAddress = address;
      isLoadingAddress = false;
    });
  }

  void _setPosition(LatLng position, {bool moveCamera = false}) {
    setState(() {
      selectedPosition = position;
    });

    if (moveCamera) {
      mapController?.animateCamera(
        CameraUpdate.newLatLng(position),
      );
    }

    getAddressFromCoordinates();
  }

  // CURRENT LOCATION BUTTON
  Future<void> _goToCurrentLocation() async {
    if (isLocating) return;
    setState(() => isLocating = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return; // finally block isLocating reset kar dega
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final newPosition = LatLng(position.latitude, position.longitude);

      await mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(newPosition, 17),
      );
      if (mounted) _setPosition(newPosition);
    } catch (e) {
      debugPrint('CURRENT LOCATION ERROR: $e');
    } finally {
      if (mounted) setState(() => isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 25,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 15, 10, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Store Location',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // GOOGLE MAP
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: selectedPosition,
                        zoom: 17,
                      ),
                      mapType: MapType.normal,

                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      compassEnabled: true,

                      gestureRecognizers: {
                        Factory<OneSequenceGestureRecognizer>(
                              () => EagerGestureRecognizer(),
                        ),
                      },

                      // DRAGGABLE MARKER
                      markers: {
                        Marker(
                          markerId: const MarkerId('store_marker'),
                          position: selectedPosition,
                          draggable: true,
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                            BitmapDescriptor.hueOrange,
                          ),
                          onDragEnd: (newPosition) {
                            _setPosition(newPosition, moveCamera: true);
                          },
                        ),
                      },

                      onTap: (position) {
                        _setPosition(position, moveCamera: true);
                      },

                      onMapCreated: (controller) {
                        mapController = controller;
                      },
                    ),
                  ),

                  // CUSTOM ZOOM IN / ZOOM OUT BUTTONS
                  Positioned(
                    right: 12,
                    bottom: 85,
                    child: Column(
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'map_zoom_in',
                          backgroundColor: Colors.white,
                          onPressed: () {
                            mapController?.animateCamera(
                              CameraUpdate.zoomIn(),
                            );
                          },
                          child: const Icon(
                            Icons.add,
                            color: Colors.black,
                            size: 25,
                          ),
                        ),

                        const SizedBox(height: 5),

                        FloatingActionButton.small(
                          heroTag: 'map_zoom_out',
                          backgroundColor: Colors.white,
                          onPressed: () {
                            mapController?.animateCamera(
                              CameraUpdate.zoomOut(),
                            );
                          },
                          child: const Icon(
                            Icons.remove,
                            color: Colors.black,
                            size: 25,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // CURRENT LOCATION BUTTON
                  Positioned(
                    right: 12,
                    bottom: 15,
                    child: FloatingActionButton.small(
                      heroTag: 'map_current_location',
                      backgroundColor: Colors.white,
                      onPressed: _goToCurrentLocation,
                      child: isLocating
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: orange,
                        ),
                      )
                          : const Icon(Icons.my_location, color: orange),
                    ),
                  ),
                ],
              ),
            ),

            // SELECTED ADDRESS + CONFIRM
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Location (drag marker or tap on map)',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on, color: orange, size: 23),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isLoadingAddress
                              ? 'Fetching address...'
                              : (selectedAddress.isEmpty
                              ? 'Unable to find this address. Move the marker and try again.'
                              : selectedAddress),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${selectedPosition.latitude.toStringAsFixed(6)}, '
                        '${selectedPosition.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: isLoadingAddress || selectedAddress.isEmpty
                          ? null
                          : () {
                        Navigator.pop(
                          context,
                          MapLocationResult(
                            latitude: selectedPosition.latitude,
                            longitude: selectedPosition.longitude,
                            address: selectedAddress,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        disabledBackgroundColor: Colors.grey.shade300,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'CONFIRM LOCATION',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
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
    );
  }
}