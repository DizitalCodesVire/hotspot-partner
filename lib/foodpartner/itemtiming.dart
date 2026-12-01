
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../user_provider2.dart';
// ============================================================
// COLORS
// ============================================================

const Color kOrange = Color(0xFFFF7900);
const Color kText = Color(0xFF242424);
const Color kSubText = Color(0xFF858585);
const Color kBorder = Color(0xFFE5E5E5);
const Color kDaysBg = Color(0xFFF0F0F0);

// ============================================================
// ITEM TIMING PAGE
// ============================================================

class ItemTimingPage extends StatefulWidget {
  const ItemTimingPage({super.key});

  @override
  State<ItemTimingPage> createState() => _ItemTimingPageState();
}

class _ItemTimingPageState extends State<ItemTimingPage> {
  final int currentStep = 5;

  // 0 = All Times
  // 1 = Same Time for All Days
  // 2 = Different Times
  int selectedOption = 0;

  // Option 2 ke dropdown values
  String? selectedDay;
  String? selectedStartTime;
  String? selectedEndTime;

  // Different Times ke liye alag-alag containers
  List<Map<String, String?>> differentTimeEntries = [
    {
      'day': null,
      'start': null,
      'end': null,
    },
  ];

  final List<String> days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final List<String> times = List.generate(24, (i) {
    final hour = i % 12 == 0 ? 12 : i % 12;
    final ampm = i < 12 ? 'AM' : 'PM';
    return '$hour:00 $ampm';
  });

  double getScale(BuildContext context) {
    return (MediaQuery.of(context).size.width / 390)
        .clamp(0.82, 1.15)
        .toDouble();
  }

  // ============================================================
  // ADD NEW CONTAINER
  // ============================================================

  void addTimeContainer() {
    if (differentTimeEntries.length >= 7) return;

    setState(() {
      differentTimeEntries.add({
        'day': null,
        'start': null,
        'end': null,
      });
    });
  }

  // ============================================================
  // REMOVE CONTAINER
  // ============================================================

  void removeTimeContainer(int index) {
    setState(() {
      differentTimeEntries.removeAt(index);
    });
  }
// CONVERT 12 HOUR TIME TO 24 HOUR TIME
  String convertTimeTo24Hour(String time) {
    final parts = time.split(' ');
    final timeParts = parts[0].split(':');

    int hour = int.parse(timeParts[0]);
    final minute = timeParts[1];
    final period = parts[1];

    if (period == 'AM' && hour == 12) {
      hour = 0;
    } else if (period == 'PM' && hour != 12) {
      hour += 12;
    }

    return '${hour.toString().padLeft(2, '0')}:$minute';
  }
  // SUBMIT ITEM TIMING API
  Future<void> submitTiming() async {
    int itemTiming;

    String startTime = '';
    String endTime = '';

    List<Map<String, dynamic>> timingDays = [];

    // OPTION 1: ALL TIMES
    if (selectedOption == 0) {
      itemTiming = 1;
    }

    // OPTION 2: SAME TIME FOR ALL DAYS
    else if (selectedOption == 1) {
      itemTiming = 2;

      if (selectedStartTime == null ||
          selectedEndTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please select start time and end time',
            ),
          ),
        );
        return;
      }

      startTime = convertTimeTo24Hour(selectedStartTime!);
      endTime = convertTimeTo24Hour(selectedEndTime!);
    }

    // OPTION 3: DIFFERENT TIMES
    else {
      itemTiming = 3;

      if (differentTimeEntries.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please add at least one day'),
          ),
        );
        return;
      }

      for (int i = 0; i < differentTimeEntries.length; i++) {
        final entry = differentTimeEntries[i];

        if (entry['day'] == null ||
            entry['start'] == null ||
            entry['end'] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Please complete all fields in row ${i + 1}',
              ),
            ),
          );
          return;
        }

        timingDays.add({
          'day': entry['day'],
          'start_time': convertTimeTo24Hour(entry['start']!),
          'end_time': convertTimeTo24Hour(entry['end']!),
        });
      }
    }

    final provider = Provider.of<UserProvider>(
      context,
      listen: false,
    );

    final success = await provider.saveMenuTiming(
      itemTiming: itemTiming,
      startTime: startTime,
      endTime: endTime,
      days: timingDays,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Item timing saved successfully'
              : provider.timingErrorMessage ?? 'Timing save failed',
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final s = getScale(context);

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        toolbarHeight: 54 * s,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: kText, size: 24 * s),
        ),
        title: Text(
          'Add New Items',
          style: TextStyle(
            color: kText,
            fontSize: 17 * s,
            fontWeight: FontWeight.w700,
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
                    16 * s, 20 * s, 16 * s, 20 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildStepIndicator(s),

                    SizedBox(height: 18 * s),

                    Text(
                      'Item Timing',
                      style: TextStyle(
                        fontSize: 17.5 * s,
                        fontWeight: FontWeight.w800,
                        color: kText,
                      ),
                    ),

                    SizedBox(height: 1 * s),

                    Text(
                      'Please specify the timings when this item will be available',
                      style: TextStyle(
                        fontSize: 13.5 * s,
                        color: kSubText,
                      ),
                    ),

                    SizedBox(height: 2 * s),
                    orangeUnderline(s),

                    SizedBox(height: 23 * s),

                    buildOptionsCard(s),

                    if (selectedOption != 0) ...[
                      SizedBox(height: 16 * s),
                      buildDaysContainer(s),
                    ],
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

  // ============================================================
  // STEP INDICATOR
  // ============================================================

  Widget buildStepIndicator(double s) {
    return Row(
      children: List.generate(5, (index) {
        final step = index + 1;
        final active = step <= currentStep;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 30 * s,
                height: 30 * s,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? kOrange : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? kOrange : const Color(0xFFDADADA),
                    width: 1.3 * s,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 5 * s,
                      offset: Offset(0, 2 * s),
                    ),
                  ],
                ),
                child: Text(
                  '$step',
                  style: TextStyle(
                    fontSize: 14 * s,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : kText,
                  ),
                ),
              ),

              if (index != 4)
                Expanded(
                  child: Container(
                    height: 2 * s,
                    color: step < currentStep
                        ? kOrange
                        : const Color(0xFFE2E2E2),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ============================================================
  // ORANGE UNDERLINE
  // ============================================================

  Widget orangeUnderline(double s) {
    return Container(
      width: 53 * s,
      height: 2 * s,
      decoration: BoxDecoration(
        color: kOrange,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  // ============================================================
  // OPTIONS CARD
  // ============================================================

  Widget buildOptionsCard(double s) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          16 * s, 18 * s, 16 * s, 18 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11 * s),
        border: Border.all(
          color: const Color(0xFFEDEDED),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6 * s,
            offset: Offset(0, 2 * s),
          ),
        ],
      ),
      child: Column(
        children: [
          buildOption(
            index: 0,
            normalText: 'Item is available in ',
            boldText: 'all times',
            s: s,
          ),

          SizedBox(height: 20 * s),

          buildOption(
            index: 1,
            normalText: 'Item is available at ',
            boldText: 'same time for all days',
            s: s,
          ),

          SizedBox(height: 20 * s),

          buildOption(
            index: 2,
            normalText: 'Item is available at ',
            boldText: 'different times',
            s: s,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // OPTION
  // ============================================================

  Widget buildOption({
    required int index,
    required String normalText,
    required String boldText,
    required double s,
  }) {
    final bool selected = selectedOption == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          selectedOption = index;
        });
      },
      child: Row(
        children: [
          Container(
            width: 18 * s,
            height: 18 * s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: selected
                    ? kOrange
                    : const Color(0xFFBDBDBD),
                width: 1.3 * s,
              ),
            ),
            child: selected
                ? Center(
              child: Container(
                width: 10 * s,
                height: 10 * s,
                decoration: const BoxDecoration(
                  color: kOrange,
                  shape: BoxShape.circle,
                ),
              ),
            )
                : null,
          ),

          SizedBox(width: 10 * s),

          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: kText,
                  fontSize: 15 * s,
                ),
                children: [
                  TextSpan(text: normalText),
                  TextSpan(
                    text: boldText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DAYS CONTAINER
  // ============================================================

  Widget buildDaysContainer(double s) {

    // OPTION 3: DIFFERENT TIMES
    if (selectedOption == 2) {
      return Column(
        children: List.generate(
          differentTimeEntries.length,
              (index) {
            return Padding(
              padding: EdgeInsets.only(bottom: 12 * s),
              child: buildDifferentTimeContainer(index, s),
            );
          },
        ),
      );
    }

    // OPTION 2: SAME TIME FOR ALL DAYS
    return Container(
      width: double.infinity,
      height: 130 * s,
      padding: EdgeInsets.fromLTRB(
          14 * s, 14 * s, 14 * s, 18 * s),
      decoration: BoxDecoration(
        color: kDaysBg,
        borderRadius: BorderRadius.circular(11 * s),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DAYS',
                style: TextStyle(
                  color: kText,
                  fontSize: 14 * s,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'All Days',
                style: TextStyle(
                  color: kText,
                  fontSize: 14 * s,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          SizedBox(height: 12 * s),

          Row(
            children: [
              Expanded(
                child: buildBox(
                  label: 'Start Time',
                  s: s,
                  child: buildDropdown(
                    value: selectedStartTime,
                    items: times,
                    onChanged: (value) {
                      setState(() {
                        selectedStartTime = value;
                      });
                    },
                    s: s,
                  ),
                ),
              ),

              SizedBox(width: 8 * s),

              Expanded(
                child: buildBox(
                  label: 'End Time',
                  s: s,
                  child: buildDropdown(
                    value: selectedEndTime,
                    items: times,
                    onChanged: (value) {
                      setState(() {
                        selectedEndTime = value;
                      });
                    },
                    s: s,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DIFFERENT TIMES - MULTIPLE CONTAINERS
  // ============================================================

  Widget buildDifferentTimeContainer(int index, double s) {
    final entry = differentTimeEntries[index];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          10 * s, 14 * s, 8 * s, 14 * s),
      decoration: BoxDecoration(
        color: kDaysBg,
        borderRadius: BorderRadius.circular(11 * s),
      ),
      child: Row(
        children: [
          // DAYS
          // DAYS
          Expanded(
            flex: 11,
            child: buildBox(
              label: 'Days',
              s: s,
              child: buildDropdown(
                value: entry['day'],

                // Jo days kisi doosre container mein select hain,
                // unhe dropdown se hata denge.
                items: days.where((day) {
                  return !differentTimeEntries.asMap().entries.any(
                        (otherEntry) =>
                    otherEntry.key != index &&
                        otherEntry.value['day'] == day,
                  );
                }).toList(),

                onChanged: (value) {
                  setState(() {
                    entry['day'] = value;
                  });
                },
                s: s,
              ),
            ),
          ),

          SizedBox(width: 5 * s),

          // START TIME
          Expanded(
            flex: 11,
            child: buildBox(
              label: 'Start Time',
              s: s,
              child: buildDropdown(
                value: entry['start'],
                items: times,
                onChanged: (value) {
                  setState(() {
                    entry['start'] = value;
                  });
                },
                s: s,
              ),
            ),
          ),

          SizedBox(width: 5 * s),

          // END TIME
          Expanded(
            flex: 11,
            child: buildBox(
              label: 'End Time',
              s: s,
              child: buildDropdown(
                value: entry['end'],
                items: times,
                onChanged: (value) {
                  setState(() {
                    entry['end'] = value;
                  });
                },
                s: s,
              ),
            ),
          ),

          SizedBox(width: 3 * s),

          // PLUS / MINUS BUTTON
          SizedBox(
            width: 30 * s,
            height: 40 * s,
            child: index == 0
                ? IconButton(
              onPressed: differentTimeEntries.length < 7
                  ? addTimeContainer
                  : null,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(
                Icons.add_circle,
                color: differentTimeEntries.length < 7
                    ? kOrange
                    : Colors.grey,
                size: 27 * s,
              ),
            )
                : IconButton(
              onPressed: () {
                removeTimeContainer(index);
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(
                Icons.remove_circle,
                color: kOrange,
                size: 27 * s,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOX
  // ============================================================

  Widget buildBox({
    required String label,
    required Widget child,
    required double s,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: EdgeInsets.only(top: 6 * s),
          height: 46 * s,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9 * s),
            border: Border.all(
              color: const Color(0xFFEAEAEA),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 8 * s,
                offset: Offset(0, 3 * s),
              ),
            ],
          ),
          child: child,
        ),

        Positioned(
          left: 12 * s,
          top: 1,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4 * s),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6 * s),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: kText,
                fontSize: 12 * s,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // DROPDOWN
  // ============================================================

  Widget buildDropdown({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required double s,
  }) {
    return Padding(
      padding: EdgeInsets.only(
          left: 10 * s, right: 4 * s),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          hint: Text(
            'Select',
            style: TextStyle(
              color: kSubText,
              fontSize: 12 * s,
            ),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: kSubText,
            size: 20 * s,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: kText,
                  fontSize: 12 * s,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM BUTTONS
  // ============================================================

  Widget buildBottomButtons(double s) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16 * s, 12 * s, 16 * s, 14 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 8 * s,
            offset: Offset(0, -3 * s),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kSubText,
                  side: const BorderSide(color: kBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: Text(
                  'BACK',
                  style: TextStyle(
                    fontSize: 15 * s,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 12 * s),

          Expanded(
            child: SizedBox(
              height: 46 * s,
              child: ElevatedButton(
                onPressed: submitTiming,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: kOrange.withValues(alpha: 0.30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),
                child: Text(
                  'SUBMIT',
                  style: TextStyle(
                    fontSize: 15 * s,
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
