
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../user_provider2.dart';

// ============================================================
// COLORS
// ============================================================

const Color kOrange = Color(0xFFFF7900);
const Color kText = Color(0xFF242424);
const Color kSubText = Color(0xFF858585);
const Color kBorder = Color(0xFFECECEC);

// ============================================================
// CATEGORY PAGE
// ============================================================

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {

  List<Map<String, dynamic>> categoryList = [];

  bool isLoading = true;
// true = Static categories
// false = Backend API categories
  bool useStaticCategories = true;
  double getScale(BuildContext context) {
    return (MediaQuery.of(context).size.width / 390)
        .clamp(0.82, 1.15)
        .toDouble();
  }

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  // ============================================================
  // FETCH CATEGORIES
  // ============================================================


  Future<void> loadCategories() async {

    // ==========================================
    // STATIC CATEGORY DATA (TEMPORARY)
    // ==========================================

    if (useStaticCategories) {
      setState(() {
        categoryList = [
          {
            'id': 1,
            'category': 'Pizza',
            'category_status': '1',
          },
          {
            'id': 2,
            'category': 'Burger',
            'category_status': '1',
          },
          {
            'id': 3,
            'category': 'Pasta',
            'category_status': '1',
          },
          {
            'id': 4,
            'category': 'Sandwich',
            'category_status': '1',
          },
          {
            'id': 5,
            'category': 'Beverages',
            'category_status': '1',
          },
          {
            'id': 6,
            'category': 'Desserts',
            'category_status': '1',
          },
        ];

        isLoading = false;
      });

      return;
    }

    // ==========================================
    // BACKEND API DATA (FUTURE USE)
    // ==========================================

    final provider = Provider.of<UserProvider>(
      context,
      listen: false,
    );

    await provider.fetchCategories();

    if (!mounted) return;

    setState(() {
      categoryList = provider.categories
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      isLoading = false;
    });
  }


  // ============================================================
  // ADD CATEGORY DIALOG
  // ============================================================

  Future<void> addCategory() async {
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const _CategoryNameDialog(
          title: 'Create Categories',
          fieldLabel: 'Create your New Category',
          buttonText: 'SUBMIT',
        );
      },
    );

    if (!mounted) return;
    if (name == null || name.trim().isEmpty) return;

    setState(() {
      categoryList.add({
        'id': DateTime.now().microsecondsSinceEpoch,
        'category': name.trim(),
        'category_status': '1',
      });
    });
  }


  // ============================================================
  // EDIT CATEGORY
  // ============================================================


  Future<void> editCategory(int index) async {
    if (index < 0 || index >= categoryList.length) return;

    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _CategoryNameDialog(
          title: 'Edit Category',
          fieldLabel: 'Category Name',
          buttonText: 'SAVE',
          initialValue: categoryList[index]['category'].toString(),
        );
      },
    );

    if (!mounted) return;
    if (name == null || name.trim().isEmpty) return;
    if (index >= categoryList.length) return;

    setState(() {
      categoryList[index]['category'] = name.trim();
    });
  }



  // ============================================================
  // DELETE CATEGORY
  // ============================================================

  Future<void> deleteCategory(int index) async {

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            'Delete Category?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: kText,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this category?',
            style: TextStyle(
              fontSize: 14,
              color: kSubText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'CANCEL',
                style: TextStyle(color: kSubText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('DELETE'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        categoryList.removeAt(index);
      });
    }
  }

  // ============================================================
  // THREE DOT MENU

  // ============================================================
  // MAIN SCREEN
  // ============================================================

  @override
  Widget build(BuildContext context) {

    final double s = getScale(context);

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.18),
        scrolledUnderElevation: 3,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: kText,
            size: 24 * s,
          ),
        ),

        title: Text(
          'Create New Category',
          style: TextStyle(
            color: kText,
            fontSize: 19 * s,
            fontWeight: FontWeight.w700,
          ),
        ),

        actions: [
          TextButton(
            onPressed: addCategory,
            child: Text(
              '+ Add New',
              style: TextStyle(
                color: kOrange,
                fontSize: 13 * s,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: 15 * s),
        ],
      ),

      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 17 * s,
            vertical: 20 * s,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // SECTION TITLE
              Text(
                'Your Category',
                style: TextStyle(
                  color: kText,
                  fontSize: 17 * s,
                  fontWeight: FontWeight.w800,
                ),
              ),

              SizedBox(height: 1 * s),

              Container(
                width: 38 * s,
                height: 2 * s,
                decoration: BoxDecoration(
                  color: kOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              SizedBox(height: 20 * s),

              // CATEGORY LIST
              Expanded(
                child: isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: kOrange,
                  ),
                )
                    : categoryList.isEmpty
                    ? Center(
                  child: Text(
                    'No categories found',
                    style: TextStyle(
                      fontSize: 14 * s,
                      color: kSubText,
                    ),
                  ),
                )
                    : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: categoryList.length,
                  separatorBuilder: (context, index) {
                    return SizedBox(height: 7 * s);
                  },
                  itemBuilder: (context, index) {

                    final item = categoryList[index];

                    final bool isActive =
                        item['category_status'].toString() == '1';

                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10 * s,
                        vertical: 5 * s,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9 * s),
                        border: Border.all(
                          color: kBorder,
                          width: 0.7,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 7 * s,
                            offset: Offset(0, 2 * s),
                          ),
                        ],
                      ),

                      child: Row(
                        children: [
// CATEGORY NAME
                          Expanded(
                            child: Text(
                              item['category'].toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: kText,
                                fontSize: 15 * s,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          // ACTIVE / INACTIVE SWITCH
                          Transform.scale(
                            scale: 0.77 * s,
                            child: Switch(
                              value: isActive,
                              activeThumbColor: kOrange,
                              activeTrackColor:
                              const Color(0xFFFFE0CC),
                              inactiveThumbColor: Colors.grey,
                              inactiveTrackColor:
                              Colors.grey.shade300,
                              onChanged: (value) {
                                setState(() {
                                  item['category_status'] =
                                  value ? '1' : '0';
                                });
                              },
                            ),
                          ),
// THREE DOTS MENU
                          PopupMenuButton<String>(
                            color: Colors.white,
                            elevation: 8,

                            icon: Icon(
                              Icons.more_vert,
                              color: kSubText,
                              size: 22 * s,
                            ),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10 * s),
                            ),

                            onSelected: (value) {
                              if (value == 'edit') {
                                editCategory(index);
                              } else if (value == 'delete') {
                                deleteCategory(index);
                              }
                            },

                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined, size: 19, color: kText),
                                    SizedBox(width: 10),
                                    Text('Edit'),
                                  ],
                                ),
                              ),

                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline, size: 19, color: Colors.red),
                                    SizedBox(width: 10),
                                    Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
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
// ============================================================
// ADD / EDIT CATEGORY DIALOG
// ============================================================


class _CategoryNameDialog extends StatefulWidget {
  final String title;
  final String fieldLabel;
  final String buttonText;
  final String initialValue;

  const _CategoryNameDialog({
    required this.title,
    required this.fieldLabel,
    required this.buttonText,
    this.initialValue = '',
  });

  @override
  State<_CategoryNameDialog> createState() =>
      _CategoryNameDialogState();
}

class _CategoryNameDialogState
    extends State<_CategoryNameDialog> {

  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(
      text: widget.initialValue,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final double s = (MediaQuery.of(context).size.width / 390)
        .clamp(0.82, 1.15)
        .toDouble();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),

      child: Container(
        width: double.infinity,

        padding: EdgeInsets.fromLTRB(
          15 * s,
          12 * s,
          15 * s,
          35 * s,
        ),

        decoration: BoxDecoration(
          color: const Color(0xFFF3F3F3),

          borderRadius: BorderRadius.vertical(
            top: Radius.circular(23 * s),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 18 * s,
              offset: Offset(0, -4 * s),
            ),
          ],
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // TOP HANDLE
            Container(
              width: 65 * s,
              height: 4 * s,
              decoration: BoxDecoration(
                color: const Color(0xFFD8D8D8),
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            SizedBox(height: 17 * s),

            // TITLE
            Text(
              widget.title,
              style: TextStyle(
                color: kText,
                fontSize: 16 * s,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 29 * s),

            // CATEGORY NAME FIELD
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10 * s),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.13),
                    blurRadius: 13 * s,
                    spreadRadius: 1 * s,
                    offset: Offset(0, 5 * s),
                  ),
                ],
              ),

              child: TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,

                style: TextStyle(
                  color: kText,
                  fontSize: 13 * s,
                  fontWeight: FontWeight.w500,
                ),

                decoration: InputDecoration(
                  floatingLabelBehavior:
                  FloatingLabelBehavior.always,
                  labelStyle: TextStyle(
                    backgroundColor: Colors.white,
                  ),
                  label: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6 * s),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 5 * s,
                      vertical: 2 * s,
                    ),
                    child: RichText(
                      text: TextSpan(
                        text: widget.fieldLabel,
                        style: TextStyle(
                          color: kText,
                          fontSize: 14 * s,
                          fontWeight: FontWeight.w600,
                        ),
                        children: const [
                          TextSpan(
                            text: '*',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  hintText: 'Enter Category Name...',
                  hintStyle: TextStyle(
                    color: kSubText,
                    fontSize: 12 * s,
                  ),

                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 15 * s,
                    vertical: 15 * s,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10 * s),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E5E5),
                      width: 0.8,
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10 * s),
                    borderSide: const BorderSide(
                      color: Color(0xFFDADADA),
                      width: 1.0,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 27 * s),

            // SUBMIT / SAVE BUTTON
            SizedBox(
              width: double.infinity,
              height: 43 * s,

              child: ElevatedButton(
                onPressed: () {
                  final value = controller.text.trim();

                  if (value.isEmpty) return;

                  Navigator.pop(context, value);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: kOrange,
                  foregroundColor: Colors.white,
                  elevation: 4,

                  shadowColor: kOrange.withOpacity(0.30),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9 * s),
                  ),
                ),

                child: Text(
                  widget.buttonText,
                  style: TextStyle(
                    fontSize: 13 * s,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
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
