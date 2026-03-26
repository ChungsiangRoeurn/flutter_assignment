import 'package:calendar/providers/local/order_provider.dart';
import 'package:calendar/shared/component/bottom_appbar.dart';
import 'package:calendar/shared/entity/enum/e_ui.dart';
import 'package:calendar/shared/entity/helper/colors.dart';
import 'package:calendar/shared/entity/helper/show_top.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos_universal_printer/pos_universal_printer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecieptScreen extends StatefulWidget {
  final String? orderId;
  final List<Map<String, dynamic>>? cartItems;
  final double? totalAmount;
  final Map<String, dynamic>? orderResponse;

  const RecieptScreen({
    super.key,
    this.orderId,
    this.cartItems,
    this.totalAmount,
    this.orderResponse,
  });

  @override
  State<RecieptScreen> createState() => _RecieptScreenState();
}

class _RecieptScreenState extends State<RecieptScreen> {
  bool isLoading = true;

  // Printer related
  final PosUniversalPrinter pos = PosUniversalPrinter.instance;
  List<PrinterDevice> _printers = [];
  bool _isPrinting = false;
  String? _defaultPrinterAddress;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    });
    _initializePrinter();
    _loadDefaultPrinter();
  }

  Future<void> _loadDefaultPrinter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _defaultPrinterAddress = prefs.getString('default_printer_address');
    });
  }

  Future<void> _initializePrinter() async {
    await _requestPermissions();
    await _scanForPrinters();
  }

  Future<void> _requestPermissions() async {
    final statuses =
        await [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
          Permission.bluetooth,
          Permission.location,
        ].request();

    final denied = statuses.entries.where((e) => !e.value.isGranted);
    if (denied.isNotEmpty) {
      debugPrint(
        "Some permissions denied: ${denied.map((e) => e.key).join(', ')}",
      );
    }
  }

  Future<void> _scanForPrinters() async {
    setState(() => _printers.clear());
    try {
      final stream = pos.scanBluetooth();
      final printers = await stream.toList();
      if (mounted) {
        setState(() => _printers = printers);
      }
    } catch (e) {
      _showSnackBar("Failed to scan printers: $e", isError: true);
    }
  }

  Future<void> _printReceipt(PrinterDevice printer) async {
    if (widget.cartItems == null || widget.cartItems!.isEmpty) {
      _showSnackBar("No items to print", isError: true);
      return;
    }

    setState(() => _isPrinting = true);

    try {
      await pos.registerDevice(PosPrinterRole.cashier, printer);

      final builder = EscPosBuilder();
      final date = DateTime.now().toUtc().add(const Duration(hours: 7));
      final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(date);

      // ── Header ──────────────────────────────────────────────
      builder.text('RECEIPT', align: PosAlign.center, bold: true);
      if (widget.orderId != null) {
        builder.text('Order ID: ${widget.orderId}', align: PosAlign.center);
      }
      builder.text('Date: $formattedDate', align: PosAlign.center);
      builder.feed(1);

      // ── Separator ────────────────────────────────────────────
      builder.text('-' * 32, align: PosAlign.center);

      // ── Items ────────────────────────────────────────────────
      builder.text('ITEM                QTY   PRICE', align: PosAlign.center);
      builder.text('-' * 32, align: PosAlign.center);

      double calculatedTotal = 0;
      for (var item in widget.cartItems!) {
        final name = (item['name'] ?? 'Unknown').toString();
        final qty = (item['quantity'] ?? 1).toString();
        final totalPrice = (item['total_price'] ?? 0).toDouble();
        calculatedTotal += totalPrice;

        final itemLine = _formatReceiptLine(
          name,
          'x$qty',
          '${NumberFormat('#,##0').format(totalPrice)}R',
        );
        builder.text(itemLine, align: PosAlign.center);
      }

      builder.text('-' * 32, align: PosAlign.center);

      // ── Total ─────────────────────────────────────────────────
      final totalStr = NumberFormat('#,##0').format(calculatedTotal);
      builder.text(
        'TOTAL${' ' * 10}${totalStr}R',
        align: PosAlign.center,
        bold: true,
      );

      builder.feed(2);
      builder.text('Thank you for your purchase!', align: PosAlign.center);
      builder.feed(1);
      builder.cut();

      pos.printEscPos(PosPrinterRole.cashier, builder);
      await Future.delayed(const Duration(seconds: 2));
      await pos.unregisterDevice(PosPrinterRole.cashier);

      // Save as default printer after successful print
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('default_printer_address', printer.address ?? '');
      if (mounted) setState(() => _defaultPrinterAddress = printer.address);

      _showSnackBar("Receipt printed successfully!");
    } catch (e) {
      _showSnackBar("Failed to print receipt: $e", isError: true);
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  /// Formats a single receipt line to fit within 32 chars.
  String _formatReceiptLine(String item, String qty, String price) {
    const int totalWidth = 32;
    const int qtyWidth = 5;
    const int priceWidth = 8;
    final int itemWidth = totalWidth - qtyWidth - priceWidth;

    String itemText =
        item.length > itemWidth
            ? '${item.substring(0, itemWidth - 3)}...'
            : item;

    itemText = itemText.padRight(itemWidth);
    qty = qty.padLeft(qtyWidth);
    price = price.padLeft(priceWidth);

    return '$itemText$qty$price';
  }

  /// Smart print: auto-print to default/only printer, otherwise show sheet.
  Future<void> _handlePrint() async {
    await _scanForPrinters();

    if (_printers.isEmpty) {
      _showSnackBar("No printers found", isError: true);
      return;
    }

    PrinterDevice? printerToUse;

    // Try default printer first
    if (_defaultPrinterAddress != null) {
      for (var p in _printers) {
        if (p.address == _defaultPrinterAddress) {
          printerToUse = p;
          break;
        }
      }
    }

    // Fall back to the only available printer
    if (printerToUse == null && _printers.length == 1) {
      printerToUse = _printers[0];
    }

    if (printerToUse != null) {
      await _printReceipt(printerToUse);
    } else {
      _showPrintBottomSheet();
    }
  }

  void _showPrintBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder:
          (modalContext) => StatefulBuilder(
            builder:
                (modalContext, setModalState) => Container(
                  height: MediaQuery.of(context).size.height * 0.6,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Select Printer',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child:
                            _printers.isEmpty
                                ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.print_disabled,
                                        size: 64,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'No printers found',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          await _scanForPrinters();
                                          setModalState(() {});
                                        },
                                        icon: const Icon(Icons.refresh),
                                        label: const Text('Scan Again'),
                                      ),
                                    ],
                                  ),
                                )
                                : ListView.builder(
                                  itemCount: _printers.length,
                                  itemBuilder: (_, index) {
                                    final printer = _printers[index];
                                    final isDefault =
                                        printer.address ==
                                        _defaultPrinterAddress;
                                    return Card(
                                      color: Colors.white,
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.print,
                                          color:
                                              isDefault
                                                  ? HColors.blue
                                                  : Colors.grey,
                                        ),
                                        title: Row(
                                          children: [
                                            Text(
                                              printer.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            if (isDefault) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: HColors.blue
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'Default',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: HColors.blue,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        subtitle: Text(
                                          'Address: ${printer.address ?? 'N/A'}',
                                        ),
                                        trailing:
                                            _isPrinting
                                                ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                                )
                                                : null,
                                        onTap:
                                            _isPrinting
                                                ? null
                                                : () async {
                                                  Navigator.pop(modalContext);
                                                  await _printReceipt(printer);
                                                },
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

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: Text(message),
    //     backgroundColor: isError ? Colors.red : Colors.green,
    //     duration: const Duration(seconds: 3),
    //     behavior: SnackBarBehavior.floating,
    //   ),
    // );
    showTopSnackBar(context, message, type: isError ? SnackBarType.error : SnackBarType.success);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, homeProvider, child) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
            title: const Text('វិក្ក័យបត្រ'),
          ),
          backgroundColor: Colors.grey[100],
          body: SafeArea(
            child: TicketCard(
              title: "បញ្ជាទិញបានជោគជ័យ",
              orderId: widget.orderId,
              cartItems: widget.cartItems,
              totalAmount: widget.totalAmount,
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child:
                  isLoading
                      ? null
                      : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ── Print button ──────────────────────────
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isPrinting ? null : _handlePrint,
                              icon:
                                  _isPrinting
                                      ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                      : const Icon(Icons.print),
                              label: Text(
                                _isPrinting ? 'Printing...' : 'បោះពុម្ព',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: HColors.blue,
                                side: const BorderSide(color: HColors.blue),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // ── Done button ───────────────────────────
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                homeProvider.getHome();
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: HColors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Text(
                                'រួចរាល់',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TicketCard — redesigned with card-based layout (no DashedLinePainter)
// ─────────────────────────────────────────────────────────────────────────────

class TicketCard extends StatelessWidget {
  final double? latitude;
  final double? longitude;
  final bool? isMockLocation;
  final String? address;
  final String title;
  final String? orderId;
  final List<Map<String, dynamic>>? cartItems;
  final double? totalAmount;

  const TicketCard({
    super.key,
    this.latitude,
    this.longitude,
    this.isMockLocation,
    this.address,
    required this.title,
    this.orderId,
    this.cartItems,
    this.totalAmount,
  });

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: HColors.blue,
      fontFamily: 'KantumruyPro',
    ),
  );

  /// Grey rounded info card — list of label/value rows.
  Widget _buildInfoCard(List<_InfoItem> items) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      children:
          items
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: HColors.darkgrey,
                          fontFamily: 'KantumruyPro',
                        ),
                      ),
                      Text(
                        item.value,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'KantumruyPro',
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
    ),
  );

  /// Individual item card (quantity badge + name + price).
  Widget _buildItemCard(Map<String, dynamic> item) {
    final name = item['name'] as String? ?? 'Unknown Product';
    final qty = item['quantity'] ?? 1;
    final totalPrice = (item['total_price'] ?? 0).toDouble();
    final unitPrice = item['unit_price'];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quantity badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: HColors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'x$qty',
              style: const TextStyle(
                fontSize: 11,
                color: HColors.blue,
                fontWeight: FontWeight.w500,
                fontFamily: 'KantumruyPro',
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Name + unit price
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'KantumruyPro',
                  ),
                ),
                if (unitPrice != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${NumberFormat('#,##0').format(unitPrice)}៛ / មុខ',
                    style: const TextStyle(
                      fontSize: 11,
                      color: HColors.darkgrey,
                      fontFamily: 'KantumruyPro',
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Total price
          Text(
            '${NumberFormat('#,##0').format(totalPrice)}៛',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: 'KantumruyPro',
            ),
          ),
        ],
      ),
    );
  }

  /// Summary row (subtotal / total line).
  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 15 : 12,
                fontWeight: isTotal ? FontWeight.w500 : FontWeight.w400,
                color: isTotal ? HColors.blue : HColors.darkgrey,
                fontFamily: 'KantumruyPro',
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: isTotal ? 15 : 12,
                fontWeight: isTotal ? FontWeight.w500 : FontWeight.w500,
                color: isTotal ? HColors.blue : Colors.black87,
                fontFamily: 'KantumruyPro',
              ),
            ),
          ],
        ),
      );

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final date = DateTime.now().toUtc().add(const Duration(hours: 7));
    final formattedDate = DateFormat('dd-MM-yyyy • HH:mm').format(date);

    double calculatedTotal = 0;
    if (cartItems != null) {
      for (var item in cartItems!) {
        calculatedTotal += (item['total_price'] ?? 0).toDouble();
      }
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Status icon + title ───────────────────────────────
            const Icon(Icons.check_circle, size: 64, color: HColors.green),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                color: HColors.blue,
                fontWeight: FontWeight.w500,
                fontFamily: 'KantumruyPro',
              ),
            ),

            // Mock location warning
            if (isMockLocation == true) ...[
              const SizedBox(height: 8),
              const Text(
                "Warning: Mock location detected. Location may not be accurate.",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.red,
                  fontFamily: 'KantumruyPro',
                ),
                textAlign: TextAlign.center,
              ),
            ],

            const SizedBox(height: 20),

            // ── Receipt card ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total amount header
                  Row(
                    children: [
                      const Icon(
                        Icons.receipt_outlined,
                        color: HColors.blue,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${NumberFormat('#,##0').format(calculatedTotal)}៛',
                        style: const TextStyle(
                          fontSize: 26,
                          color: HColors.blue,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'KantumruyPro',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Items ─────────────────────────────────────
                  if (cartItems != null && cartItems!.isNotEmpty) ...[
                    _buildSectionTitle('បញ្ជីទំនិញ'),
                    const SizedBox(height: 10),
                    ...cartItems!.map(_buildItemCard),
                    const SizedBox(height: 16),
                  ],

                  // ── Order details ─────────────────────────────
                  // _buildSectionTitle('ព័ត៌មានការកម្មង់'),
                  // const SizedBox(height: 8),
                  // _buildInfoCard([
                  //   if (orderId != null)
                  //     _InfoItem('លេខការកម្មង់', orderId!),
                  //   _InfoItem('កាលបរិច្ឆេទ', formattedDate),
                  // ]),

                  // const SizedBox(height: 16),

                  // ── Order summary ─────────────────────────────
                  _buildSectionTitle('សង្ខេបការកម្មង់'),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          'ចំនួនទំនិញ',
                          '${cartItems?.fold<int>(0, (s, i) => s + ((i['quantity'] ?? 1) as int)) ?? 0} មុខ',
                        ),
                        const Divider(height: 16),
                        _buildSummaryRow(
                          'សរុប',
                          '${NumberFormat('#,##0').format(calculatedTotal)}៛',
                          isTotal: true,
                        ),
                        _buildSummaryRow(
                          'កាលបរិច្ឆេទ',
                          formattedDate,
                          isTotal: false,
                        ),
                      ],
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

// ─────────────────────────────────────────────────────────────────────────────
// Internal helper model
// ─────────────────────────────────────────────────────────────────────────────

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
}

// ─────────────────────────────────────────────────────────────────────────────
// InvoiceTextWidget — kept for backwards compatibility
// ─────────────────────────────────────────────────────────────────────────────

class InvoiceTextWidget extends StatelessWidget {
  final String text;
  final IconData? icons;
  final VoidCallback? onTap;
  final IconData leadIcon;

  const InvoiceTextWidget({
    super.key,
    required this.text,
    this.icons,
    this.onTap,
    required this.leadIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Row(
                children: [
                  Icon(leadIcon, color: HColors.darkgrey),
                  const SizedBox(width: 5),
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'KantumruyPro',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
        if (icons != null) InkWell(onTap: onTap, child: Icon(icons, size: 18)),
      ],
    );
  }
}
