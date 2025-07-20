// =======================>> Flutter Core
import 'package:calendar/screen/s3-cashier/c2-sale/detail_sale_modal.dart';
import 'package:flutter/material.dart';

// =======================>> Third-Party Packages
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

// =======================>> Providers
import 'package:calendar/providers/local/sale_provider.dart';

// =======================>> Shared Components & Helpers
import 'package:calendar/shared/component/bottom_appbar.dart';
import 'package:calendar/shared/entity/helper/colors.dart';

class CashierSaleScreen2 extends StatefulWidget {
  const CashierSaleScreen2({super.key});

  @override
  State<CashierSaleScreen2> createState() => _CashierSaleScreen2State();
}

class _CashierSaleScreen2State extends State<CashierSaleScreen2> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  Future<void> _refreshData(SaleProvider provider) async {
    await provider.getDataCashier(); // Refresh data from API
  }

  // Function to show modal bottom sheet with fade-in animation
  void _showTransactionDetails(
    BuildContext context,
    Map<String, dynamic> transaction,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible:
          false, // Prevent dismissal except via explicit actions
      barrierColor: Colors.transparent, // Handled by Scaffold background
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return TransactionDetailModal(transaction: transaction);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SaleProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text(
              'ការលក់',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.more_horiz, color: HColors.darkgrey),
              ),
            ],
            centerTitle: true,
            bottom: const CustomHeader(),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              key: _refreshIndicatorKey,
              color: Colors.blue[800],
              backgroundColor: Colors.white,
              onRefresh: () => _refreshData(provider),
              child:
                  provider.isLoading
                      ? const Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 60,
                              width: 60,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.0,
                              ),
                            ),
                            Text(
                              'សូមរងចាំ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      )
                      : provider.error != null
                      ? const Center(child: Text('Something went wrong'))
                      : SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            // Total Sales Section
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                border: Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFE5E5E5),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ការលក់សរុប',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: HColors.darkgrey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    NumberFormat(
                                      "#,##0 ៛",
                                    ).format(provider.totalSales),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Transaction List
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: provider.groupedTransactions.length,
                              itemBuilder: (context, index) {
                                final group =
                                    provider.groupedTransactions[index];
                                return Column(
                                  children: [
                                    _buildDateHeader(group['date']),
                                    ...group['transactions']
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                          final transaction = entry.value;
                                          final DateTime orderedAt =
                                              DateTime.parse(
                                                transaction['ordered_at'],
                                              ).toLocal();
                                          final String formattedDate =
                                              DateFormat(
                                                'dd-MM-yyyy',
                                              ).format(orderedAt);
                                          final String formattedTime =
                                              DateFormat(
                                                'hh:mm a',
                                              ).format(orderedAt);
                                          return _buildTransactionItem(
                                            '#${transaction['receipt_number']}',
                                            formattedDate,
                                            formattedTime,
                                            NumberFormat("#,##0 ៛").format(
                                              transaction['total_price'],
                                            ),
                                            transaction['platform'],
                                            transaction['id'],
                                            transaction,
                                            provider,
                                          );
                                        })
                                        .toList(),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateHeader(String date) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: const Color(0xFFF0F2F5),
      child: Text(
        date,
        style: const TextStyle(
          fontSize: 14,
          color: HColors.darkgrey,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTransactionItem(
    String transactionId,
    String date,
    String time,
    String amount,
    String platform,
    int id,
    Map<String, dynamic> fullTransaction,
    SaleProvider provider,
  ) {
    return Dismissible(
      key: Key(id.toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
              context: context,
              builder:
                  (context) => AlertDialog(
                    title: const Text('លុបការវិក្ក័យបត្រ'),
                    content: const Text('តើអ្នកប្រាកដថាចង់លុបមែនទេ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('បិទ'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text(
                          'បាទ/ចាស',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
            ) ??
            false;
      },
      onDismissed: (direction) async {
        await provider.deleteSale(id); // Call provider to delete sale
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('បានលុប $transactionId')));
      },
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: () {
          // Show modal bottom sheet with fade-in animation
          _showTransactionDetails(context, fullTransaction);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFE5E5E5), width: 1),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: HColors.grey,
                  size: 20,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transactionId,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$date • $time',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: HColors.greenData,
                ),
              ),
              const SizedBox(width: 5),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  platform == 'Mobile'
                      ? Icons.phone_android_outlined
                      : Icons.monitor,
                  color: HColors.grey,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
