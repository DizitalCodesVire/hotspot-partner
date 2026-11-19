import 'package:fashion_partner/fashionPartFiles/packOrderManage.dart';
import 'package:fashion_partner/fashionPartFiles/packedOrderManage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

const Color orange = Color(0xFFF47C20);

class OrderDetailPackScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderDetailPackScreen({super.key, this.order = const {}});

  @override
  State<OrderDetailPackScreen> createState() => _OrderDetailPackScreenState();
}

class _OrderDetailPackScreenState extends State<OrderDetailPackScreen> {
  // ---------- Responsive helpers ----------
  double get _w => MediaQuery.of(context).size.width;
  double get _h => MediaQuery.of(context).size.height;
  double s(double x) => x * _w / 375; // width based
  double v(double x) => x * _h / 812; // height based

  late String _status;
  bool _isAcceptSelected = true;

  // ---------- Demo / fallback data ----------
  late final Map<String, dynamic> _data;

  @override
  void initState() {
    super.initState();
    _data = {
      'id': '#HSD1028e6',
      'status': 'Packing',
      'date': '10 Oct 2026, 09:16 am',
      'payment': 'Online (UPI)',
      'total': '₹2,499',
      'customer': {
        'name': 'Priya Sharma',
        'phone': '+91 98765 43210',
        'address': '123, Green Park Lucknow - 226001',
        'image': 'assets/images/girl1.png',
      },
      'products': [
        {
          'name': 'Women Solid Kurti',
          'size': 'M',
          'qty': 1,
          'price': '₹2,499',
          'image': 'assets/images/girl2.png',
        },
        {
          'name': 'Women Casual Shoes',
          'size': 'M',
          'qty': 1,
          'price': '₹2,499',
          'image': 'assets/images/shoes.png',
        },
        {
          'name': 'Women Solid Kurti',
          'size': 'M',
          'qty': 1,
          'price': '₹2,499',
          'image': 'assets/images/girl3.png',
        },
      ],
      'summary': {
        'subTotal': '₹299',
        'shipping': '₹299',
        'discount': '50%',
        'gst': '₹180',
        'grandTotal': '₹299',
      },
      ...widget.order, // order se aaya data fallback ko override karega
    };
    _status = _data['status'];
  }

  File? parcelImage;
  final ImagePicker _picker = ImagePicker();

  // ---------- Small reusable widgets ----------
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(s(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: s(6),
            offset: Offset(0, v(2)),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: s(17), fontWeight: FontWeight.bold),
        ),
        SizedBox(height: v(5)),
        SizedBox(
          width: s(50),
          child: Divider(height: v(3), thickness: v(3), color: orange),
        ),
      ],
    );
  }

  Widget _networkOrAsset(String path, double w, double h, double radius) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        path,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: w,
          height: h,
          color: const Color(0xFFF2F2F2),
          child: Icon(
            Icons.image_not_supported_outlined,
            size: w * 0.5,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  // ---------- Sections ----------
  Widget _buildHeaderCard() {
    final customer = _data['customer'] as Map<String, dynamic>;
    final products = _data['products'] as List;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _data['id'],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: s(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: s(8)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: s(6),
                            vertical: v(2),
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x1AE39730),
                            borderRadius: BorderRadius.circular(s(3)),
                          ),
                          child: Text(
                            _status,
                            style: TextStyle(color: const Color(0xFFE39730), fontSize: s(11)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: v(8)),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Order Date:  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w600, // SemiBold
                              fontSize: s(12),
                              height: 1, // line-height: 100%
                              letterSpacing: 0,
                              color: Colors.black,
                            ),
                          ),
                          TextSpan(
                            text: '${_data['date']}',
                            style: TextStyle(
                              fontWeight: FontWeight.w500, // Medium
                              fontSize: s(12),
                              height: 1,
                              letterSpacing: 0,
                              color: const Color(0x99000000),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: v(8)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: s(10),
                        vertical: v(5),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3EBFF),
                        borderRadius: BorderRadius.circular(s(20)),
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Payment:  ',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: s(12),
                              ),
                            ),
                            TextSpan(
                              text: _data['payment'],
                              style: TextStyle(fontSize: s(12)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: s(8)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s(14),
                  vertical: v(10),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDEEE3),
                  borderRadius: BorderRadius.circular(s(8)),
                ),
                child: Column(
                  children: [
                    Text(
                      _data['total'],
                      style: TextStyle(
                        fontSize: s(18),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: v(3)),
                    Text(
                      '${products.length} Items',
                      style: TextStyle(fontSize: s(12), color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: v(12)),
          Divider(height: v(1), color: Colors.grey.shade300),
          SizedBox(height: v(12)),
          _sectionTitle('Customer Details'),
          SizedBox(height: v(15)),
          Row(
            children: [
              ClipOval(
                child: _networkOrAsset(
                  customer['image'],
                  s(50),
                  s(50),
                  s(25),
                ),
              ),
              SizedBox(width: s(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer['name'],
                      style: TextStyle(
                        fontSize: s(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: v(3)),
                    Text(
                      customer['phone'],
                      style: TextStyle(fontSize: s(12), color: Colors.black87),
                    ),
                    SizedBox(height: v(3)),
                    Text(
                      customer['address'],
                      style: TextStyle(fontSize: s(12), color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard() {
    final products = _data['products'] as List;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Order Items'),
          SizedBox(height: v(12)),
          ...List.generate(products.length, (i) {
            final p = products[i] as Map<String, dynamic>;
            return Column(
              children: [
                Row(
                  children: [
                    _networkOrAsset(p['image'], s(50), v(60), s(6)),
                    SizedBox(width: s(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['name'],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: s(13),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: v(6)),
                          Text(
                            'Size: ${p['size']}  •  Qty. : ${p['qty']}',
                            style: TextStyle(
                              fontSize: s(11),
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      p['price'],
                      style: TextStyle(
                        fontSize: s(13),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (i != products.length - 1)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: v(10)),
                    child: Divider(height: v(1), color: Colors.grey.shade300),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: v(6)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: s(13), color: color)),
          Text(
            value,
            style: TextStyle(
              fontSize: s(13),
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final sm = _data['summary'] as Map<String, dynamic>;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Order Summery'),
          SizedBox(height: v(10)),
          _summaryRow('Sub Total', sm['subTotal']),
          _summaryRow('Shipping', sm['shipping']),
          _summaryRow('Discount', sm['discount'], color: Colors.green),
          _summaryRow('GST', sm['gst']),
          SizedBox(height: v(4)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: s(10), vertical: v(8)),
            decoration: BoxDecoration(
              color: const Color(0xFFDFF3E3),
              borderRadius: BorderRadius.circular(s(6)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: s(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sm['grandTotal'],
                  style: TextStyle(
                    fontSize: s(13),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- IMAGE PICK ----------
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked == null) return;

      if (!mounted) return;
      setState(() => parcelImage = File(picked.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image select nahi ho payi, permission check karo')),
      );
    }
  }

// ---------- CAMERA / GALLERY OPTIONS ----------
  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(s(16))),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: v(10)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: s(40),
                height: v(4),
                margin: EdgeInsets.only(bottom: v(10)),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(s(10)),
                ),
              ),
              ListTile(
                leading: Icon(Icons.photo_camera_outlined, color: orange, size: s(24)),
                title: Text(
                  'Camera',
                  style: TextStyle(fontSize: s(14), fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: orange, size: s(24)),
                title: Text(
                  'Gallery',
                  style: TextStyle(fontSize: s(14), fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

// ---------- DASHED BOX ----------
  Widget dashedBox({required double radius, required Widget child}) {
    return CustomPaint(
      painter: _DashedRectPainter(color: Colors.grey.shade400, radius: radius),
      child: child,
    );
  }

// ---------- IMAGE UPLOAD BOX ----------
  Widget imageUploadBox() {
    return GestureDetector(
      onTap: showImageOptions,
      child: dashedBox(
        radius: s(10),
        child: Container(
          height: double.infinity,
          width: double.infinity,
          alignment: Alignment.center,
          child: parcelImage == null
              ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                color: orange,
                size: s(28),
              ),
              SizedBox(height: v(3)),
              Text(
                'Add Parcel Image',
                style: TextStyle(
                  fontSize: s(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Up to 1',
                style: TextStyle(
                  fontSize: s(12),
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ],
          )
              : Stack(
            children: [
              // Selected image preview
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(s(10)),
                  child: Image.file(parcelImage!, fit: BoxFit.cover),
                ),
              ),

              // Delete button
              Positioned(
                top: v(5),
                right: s(5),
                child: GestureDetector(
                  onTap: () => setState(() => parcelImage = null),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(s(2)),
                    child: Icon(Icons.close, color: Colors.white, size: s(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// ---------- PACKED IMAGE CARD ----------
  Widget _buildPackedImageCard() {
    return Container(
      width: double.infinity,
      height: v(155),
      padding: EdgeInsets.symmetric(horizontal: s(10), vertical: v(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: s(6),
            offset: Offset(0, v(2)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Packed Image'), // title + 5 gap + orange divider
          SizedBox(height: v(15)),
          Expanded(child: imageUploadBox()),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: SizedBox(
        height: v(45),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: selected ? orange : Colors.white,
            foregroundColor: selected ? Colors.white : Colors.grey,
            surfaceTintColor: Colors.transparent,
            side: BorderSide(color: selected ? orange : Colors.grey.shade300),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(s(10)),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: s(14),
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: s(16), vertical: v(10)),
        color: Colors.white,
        child: Row(
          children: [
            _actionButton(
              label: 'SUPPORT',
              selected: !_isAcceptSelected,
              onTap: () async {
                setState(() {
                  _isAcceptSelected = false;
                  _status = 'Cancelled';
                });
                // TODO: cancel order API
                await Future.delayed(const Duration(milliseconds: 250));
                if (!mounted) return;
                Navigator.pop(context);
              },
            ),
            SizedBox(width: s(15)),
            _actionButton(
              label: 'MARK AS PACKED',
              selected: _isAcceptSelected,
              onTap: () {
                setState(() {
                  _isAcceptSelected = true;
                  _status = 'Accepted';
                });
                // TODO: accept order API
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PackedOrderManageScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Order Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: s(16),
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: s(10)),
            child: Center(
              child: Material(
                color: const Color(0xFFED8023),
                borderRadius: BorderRadius.circular(s(10)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(s(10)),
                  onTap: () {
                    // TODO: support page / call
                  },
                  child: Container(
                    width: s(91),
                    height: v(26),
                    padding: EdgeInsets.symmetric(horizontal: s(10), vertical: v(5)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.headset_mic_outlined,
                            size: s(14),
                            color: Colors.white,
                          ),
                          SizedBox(width: s(5)), // gap: 5
                          Text(
                            'Support',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: s(12),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(s(15)),
        child: Column(
          children: [
            _buildHeaderCard(),
            SizedBox(height: v(15)),
            _buildItemsCard(),
            SizedBox(height: v(15)),
            _buildSummaryCard(),
            SizedBox(height: v(15)),
            _buildPackedImageCard(),
            SizedBox(height: v(10)),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButtons(),
    );
  }
}
class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedRectPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(radius),
      ));

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9; // 5 dash + 4 gap
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter old) =>
      old.color != color || old.radius != radius;
}