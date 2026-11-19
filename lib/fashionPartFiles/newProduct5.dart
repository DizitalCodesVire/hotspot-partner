import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'newProduct6.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:fashion_partner/user_provider.dart';

class NewProductFiveScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String productId;

  const NewProductFiveScreen({
    super.key,
    required this.productId,
    this.onBack,
    this.onNext,
  });

  @override
  State<NewProductFiveScreen> createState() => _NewProductFiveScreenState();
}

class _NewProductFiveScreenState extends State<NewProductFiveScreen> {
  final Color orange = const Color(0xFFF58220);
  final Color background = const Color(0xFFF2F2F2);
  final Color borderColor = const Color(0xFFE6E0DA);

  // RESPONSIVE SIZING
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  double s(double value) =>
      value * (screenWidth / 411).clamp(0.85, 1.25);

  double v(double value) =>
      value * (screenHeight / 890).clamp(0.80, 1.20);

  String selectedSystem = 'India';
  String selectedUnit = 'CM';
  String selectedFitGuide = 'True to size';

  bool isLoadingSizeChart = false;

  TextEditingController heightController = TextEditingController();
  TextEditingController wornSizeController = TextEditingController();

  List<String> sizeSystems = ['India', 'US', 'UK', 'EU'];
  List<String> units = ['CM', 'Inches'];
  List<Map<String, dynamic>> sizeChart = [];
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    fetchSizeChart();
  }

  @override
  void dispose() {
    heightController.dispose();
    wornSizeController.dispose();
    super.dispose();
  }

  Future<void> saveSizeFit() async {
    final userProvider = context.read<UserProvider>();

    final String? partnerId = userProvider.profileId;
    final String? token = userProvider.bearerToken;

    final int? partnerIdValue = int.tryParse(partnerId ?? '');
    final int? productIdValue = int.tryParse(widget.productId);

    if (partnerIdValue == null) {
      showSizeMessage('Partner ID not found. Please login again.');
      return;
    }

    if (token == null || token.isEmpty) {
      showSizeMessage('Authentication token not found.');
      return;
    }

    if (productIdValue == null) {
      showSizeMessage('Invalid Product ID.');
      return;
    }

    final num? heightValue =
    num.tryParse(heightController.text.trim());

    final String wornSize = wornSizeController.text.trim();

    if (heightValue == null || wornSize.isEmpty) {
      showSizeMessage('Please enter Height and Worn Size.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final List<Map<String, dynamic>> chartData =
      sizeChart.map((item) {
        return {
          'size': item['size'].toString(),
          'bust': num.tryParse(item['bust'].toString()) ?? 0,
          'waist': num.tryParse(item['waist'].toString()) ?? 0,
          'hip': num.tryParse(item['hip'].toString()) ?? 0,
        };
      }).toList();

      final requestBody = {
        'partner_id': partnerIdValue,
        'product_id': productIdValue,
        'size_system': selectedSystem,
        'units': selectedUnit,
        'size_chart': chartData,
        'fit_guide': selectedFitGuide,
        'height': heightValue,
        'wom_size': wornSize,
      };

      debugPrint('SIZE FIT REQUEST: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/size-fit',
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('SIZE FIT STATUS: ${response.statusCode}');
      debugPrint('SIZE FIT RESPONSE: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseData['success'] == true) {
        debugPrint('SIZE FIT SAVED SUCCESSFULLY');

        if (!mounted) return;

        showSizeMessage('Size chart saved successfully.');

        if (widget.onNext != null) {
          widget.onNext!();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewProductSixScreen(
                productId: widget.productId,
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;

        showSizeMessage(
          responseData['message']?.toString() ??
              'Size chart saving failed.',
        );
      }
    } catch (e) {
      debugPrint('SIZE FIT API ERROR: $e');

      if (mounted) {
        showSizeMessage('Unable to save size chart.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showSizeMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }


  // SIZE SYSTEM BUTTON
  Widget buildSystemButton(String title) {
    bool isSelected = selectedSystem == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSystem = title;
        });
      },
      child: Container(
        height: v(38),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(s(10)),
          border: Border.all(
            color: isSelected ? Colors.black : borderColor,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: s(15),
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // UNIT BUTTON
  Widget buildUnitButton(String title) {
    bool isSelected = selectedUnit == title;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedUnit = title;
          });
        },
        child: Container(
          height: v(38),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(s(10)),
            border: Border.all(
              color: isSelected ? Colors.black : borderColor,
            ),
          ),
          child: Text(
            title == 'CM' ? 'CM' : 'Inches',
            style: TextStyle(
              fontSize: s(14),
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // SECTION HEADING
  Widget buildSectionHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Size Chart & fit Guide',
          style: TextStyle(
            fontSize: s(17),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),

        SizedBox(height: v(5)),

        Text(
          'Add size chart for better costumer experience',
          style: TextStyle(
            fontSize: s(14),
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),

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

  // STEP INDICATOR
  Widget buildStepIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Row(
        children: List.generate(9, (index) {
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: s(30),
                  height: s(30),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index < 5 ? orange : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: s(4),
                        offset: Offset(0, v(2)),
                      ),
                    ],
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: s(13),
                      fontWeight: FontWeight.w600,
                      color: index < 5 ? Colors.white : Colors.black,
                    ),
                  ),
                ),

                if (index != 8)
                  Expanded(
                    child: Container(
                      height: v(2),
                      color: index < 4
                          ? orange
                          : const Color(0xFFD8D8DC),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // CM TO INCHES CONVERSION
  String getMeasurement(dynamic value) {
    final double measurement = (value as num).toDouble();

    return selectedUnit == 'CM'
        ? measurement.toStringAsFixed(0)
        : (measurement / 2.54).toStringAsFixed(1);
  }

  // TABLE CELL
  Widget buildTableCell(
      String value, {
        bool isHeader = false,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: s(2),
        vertical: v(7),
      ),
      child: Center(
        child: Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: s(12),
            color: Colors.black,
            fontWeight:
            isHeader ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Future<void> fetchSizeChart() async {
    if (!mounted) return;

    setState(() {
      isLoadingSizeChart = true;
    });

    try {
      final userProvider = context.read<UserProvider>();

      final String? partnerId = userProvider.profileId;
      final String? token = userProvider.bearerToken;

      if (partnerId == null || token == null) {
        throw Exception('Partner ID or token not found');
      }

      final response = await http.post(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/size-chart-list',
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'partner_id': partnerId,
          'product_id': widget.productId.toString(),
        },
      );

      debugPrint('SIZE CHART STATUS: ${response.statusCode}');
      debugPrint('SIZE CHART RESPONSE: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          final data = responseData['data'];

          // size_chart String ya List, dono handle honge
          final dynamic chartData = data['size_chart'];

          List<dynamic> decodedChart = [];

          if (chartData is String && chartData.isNotEmpty) {
            decodedChart = jsonDecode(chartData);
          } else if (chartData is List) {
            decodedChart = chartData;
          }

          final List<Map<String, dynamic>> loadedChart =
          decodedChart.map<Map<String, dynamic>>((item) {
            return {
              'size': item['size']?.toString() ?? '',
              'bust': (item['bust'] as num?)?.toDouble() ?? 0.0,
              'waist': (item['waist'] as num?)?.toDouble() ?? 0.0,
              'hip': (item['hip'] as num?)?.toDouble() ?? 0.0,
            };
          }).toList();

          if (!mounted) return;

          setState(() {
            sizeChart = loadedChart;

            selectedFitGuide =
                data['fit_guide']?.toString() ?? 'True to size';

            heightController.text =
                data['height']?.toString() ?? '';

            wornSizeController.text =
                data['wom_size']?.toString() ?? '';
          });

          debugPrint('LOADED SIZE CHART: $sizeChart');
        }
      } else {
        debugPrint('SIZE CHART API FAILED: ${response.body}');
      }
    } catch (e) {
      debugPrint('SIZE CHART ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingSizeChart = false;
        });
      }
    }
  }

  // SIZE CHART TABLE
  Widget buildSizeTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        border: Border.all(color: borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(s(9)),
        child: Table(
          border: TableBorder(
            verticalInside: BorderSide(
              color: borderColor,
              width: s(0.6),
            ),
            horizontalInside: BorderSide(
              color: borderColor,
              width: s(0.6),
            ),
          ),
          columnWidths: const {
            0: FlexColumnWidth(0.85),
            1: FlexColumnWidth(1.2),
            2: FlexColumnWidth(1.2),
            3: FlexColumnWidth(1.2),
          },
          children: [
            TableRow(
              decoration: const BoxDecoration(
                color: Color(0xFFF0F0F0),
              ),
              children: [
                buildTableCell('Size', isHeader: true),
                buildTableCell(
                  'Bust (${selectedUnit == 'CM' ? 'cm' : 'in'})',
                  isHeader: true,
                ),
                buildTableCell(
                  'Waist (${selectedUnit == 'CM' ? 'cm' : 'in'})',
                  isHeader: true,
                ),
                buildTableCell(
                  'Hip (${selectedUnit == 'CM' ? 'cm' : 'in'})',
                  isHeader: true,
                ),
              ],
            ),

            ...sizeChart.map((item) {
              return TableRow(
                children: [
                  buildTableCell(item['size'].toString()),
                  buildTableCell(getMeasurement(item['bust'])),
                  buildTableCell(getMeasurement(item['waist'])),
                  buildTableCell(getMeasurement(item['hip'])),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  // ADD CUSTOM SIZE
  void addCustomSize() {
    final TextEditingController sizeController = TextEditingController();
    final TextEditingController bustController = TextEditingController();
    final TextEditingController waistController = TextEditingController();
    final TextEditingController hipController = TextEditingController();

    final bool isInches = selectedUnit == 'Inches';
    final String unitLabel = isInches ? 'Inches' : 'CM';

    double convertToCM(String value) {
      final double measurement = double.parse(value);
      return isInches ? measurement * 2.54 : measurement;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Add Custom Size',
            style: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                customDialogField(sizeController, 'Size'),
                customDialogField(bustController, 'Bust ($unitLabel)'),
                customDialogField(waistController, 'Waist ($unitLabel)'),
                customDialogField(hipController, 'Hip ($unitLabel)'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (sizeController.text.trim().isEmpty ||
                    bustController.text.trim().isEmpty ||
                    waistController.text.trim().isEmpty ||
                    hipController.text.trim().isEmpty) {
                  return;
                }

                final bust = double.tryParse(bustController.text.trim());
                final waist = double.tryParse(waistController.text.trim());
                final hip = double.tryParse(hipController.text.trim());

                if (bust == null || waist == null || hip == null) {
                  return;
                }

                setState(() {
                  sizeChart.add({
                    'size': sizeController.text.trim(),
                    'bust': convertToCM(bust.toString()),
                    'waist': convertToCM(waist.toString()),
                    'hip': convertToCM(hip.toString()),
                  });
                });

                Navigator.pop(dialogContext);
              },
              child: Text(
                'ADD',
                style: TextStyle(fontSize: s(14)),
              ),
            ),
          ],
        );
      },
    );
  }

  // CUSTOM DIALOG FIELD
  Widget customDialogField(
      TextEditingController controller,
      String hint,
      ) {
    return Padding(
      padding: EdgeInsets.only(bottom: v(10)),
      child: TextField(
        controller: controller,
        cursorColor: orange,
        style: TextStyle(
          fontSize: s(14),
          color: Colors.black,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: s(14),
            color: Colors.grey,
          ),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: s(12),
            vertical: v(12),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(10)),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(10)),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(s(10)),
            borderSide: BorderSide(
              color: orange,
              width: s(1.5),
            ),
          ),
        ),
      ),
    );
  }

  // FIT GUIDE DROPDOWN
  Widget buildFitGuideDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedFitGuide,
      isExpanded: true,
      decoration: InputDecoration(
        label: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Fit Guide',
                style: TextStyle(
                  fontSize: s(16),
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              TextSpan(
                text: '*',
                style: TextStyle(
                  fontSize: s(16),
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: s(12),
          vertical: v(10),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(s(10)),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(s(10)),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(s(10)),
          borderSide: BorderSide(color: orange),
        ),
      ),
      icon: Icon(
        Icons.keyboard_arrow_down,
        color: Colors.grey,
        size: s(24),
      ),
      style: TextStyle(
        fontSize: s(14),
        color: Colors.black,
      ),
      items: [
        'Regular fit. Choose your normal size.',
        'True to size',
        'Runs small',
        'Runs large',
        'Relaxed fit',
        'Slim fit',
      ].map((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: TextStyle(fontSize: s(14)),
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            selectedFitGuide = value;
          });
        }
      },
    );
  }

  // HEIGHT AND WORN SIZE FIELDS
  Widget buildInputField(
      String title,
      TextEditingController controller,
      ) {
    return Expanded(
      child: SizedBox(
        height: v(45),
        child: TextField(
          controller: controller,
          style: TextStyle(
            fontSize: s(14),
            color: Colors.black,
          ),
          decoration: InputDecoration(
            labelText: title,
            labelStyle: TextStyle(
              fontSize: s(14),
              color: Colors.black,
            ),
            floatingLabelStyle: TextStyle(
              fontSize: s(16),
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            hintText: 'Enter',
            hintStyle: TextStyle(
              fontSize: s(14),
              color: Colors.grey,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: s(12),
              vertical: v(10),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(s(10)),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(s(10)),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(s(10)),
              borderSide: BorderSide(color: orange),
            ),
          ),
        ),
      ),
    );
  }

  // BOTTOM BUTTONS
  Widget buildBottomButtons() {
    return Container(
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
                  'BACK',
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
                onPressed: isSaving ? null : saveSizeFit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(s(10)),
                  ),
                ),
                child: isSaving
                    ? SizedBox(
                  height: s(20),
                  width: s(20),
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: s(2),
                  ),
                )
                    : Text(
                  'NEXT',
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        leading: IconButton(
          onPressed: widget.onBack ??
                  () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: s(24),
          ),
        ),
        title: Text(
          'New Products',
          style: TextStyle(
            color: Colors.black,
            fontSize: s(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Column(
        children: [
          SizedBox(height: v(15)),

          buildStepIndicator(),

          SizedBox(height: v(20)),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: s(17)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildSectionHeading(),

                  SizedBox(height: v(25)),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(s(8)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(10)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: s(8),
                          offset: Offset(0, v(3)),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Size System',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(10)),

                        Row(
                          children: List.generate(
                            sizeSystems.length,
                                (index) {
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: index == 3 ? 0 : s(5),
                                  ),
                                  child: buildSystemButton(
                                    sizeSystems[index],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        SizedBox(height: v(20)),

                        Text(
                          'Units',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(10)),

                        Row(
                          children: [
                            buildUnitButton('CM'),
                            SizedBox(width: s(5)),
                            buildUnitButton('Inches'),
                          ],
                        ),

                        SizedBox(height: v(20)),

                        Text(
                          'Size Chart',
                          style: TextStyle(
                            fontSize: s(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: v(10)),

                        isLoadingSizeChart
                            ? const Center(
                          child: CircularProgressIndicator(),
                        )
                            : buildSizeTable(),

                        GestureDetector(
                          onTap: addCustomSize,
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.only(
                              top: v(6),
                              bottom: v(1),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '+ Add Custom Size',
                              style: TextStyle(
                                color: orange,
                                fontSize: s(14),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: v(20)),

                        buildFitGuideDropdown(),

                        SizedBox(height: v(20)),

                        Row(
                          children: [
                            buildInputField(
                              'Height',
                              heightController,
                            ),

                            SizedBox(width: s(10)),

                            buildInputField(
                              'Wom Size',
                              wornSizeController,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: v(15)),
                ],
              ),
            ),
          ),
          buildBottomButtons(),
        ],
      ),
    );
  }
}
