// =======================>> Flutter Core
import 'package:calendar/screen/s3-cashier/c2-sale/detail_sale_screen.dart';
import 'package:calendar/shared/component/show_bottom_sheet.dart';
import 'package:calendar/shared/skeleton/c_sale_skeleton.dart';
import 'package:flutter/material.dart';

// =======================>> Third-Party Packages
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// =======================>> Providers
import 'package:calendar/providers/local/sale_provider.dart';

// =======================>> Shared Components & Helpers
import 'package:calendar/shared/entity/helper/colors.dart';

class CashierSaleScreen extends StatefulWidget {
  const CashierSaleScreen({super.key});

  @override
  State<CashierSaleScreen> createState() => _CashierSaleScreenState();
}

class _CashierSaleScreenState extends State<CashierSaleScreen> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  bool _isFilterRowVisible = false; // State to toggle filter row visibility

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
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return TransactionDetailModal(transaction: transaction);
      },
    );
  }

  Widget _buildFilterButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HColors.grey.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.black),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: HColors.darkgrey,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SaleProvider>(
      builder: (context, provider, child) {
        return SafeArea(
          bottom: true,
          child: Scaffold(
            backgroundColor: Colors.white,

            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusScope.of(context).unfocus();
                if (_isFilterRowVisible) {
                  setState(() {
                    _isFilterRowVisible = false;
                  });
                }
              },
              child: Column(
                children: [
                  // Fixed Search and Filter Section
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: HColors.grey.withOpacity(0.2),
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Search Bar
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: HColors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          height: 50,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search_outlined,
                                color: HColors.grey,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  decoration: const InputDecoration(
                                    hintText: 'ស្វែងរក',
                                    hintStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: HColors.darkgrey,
                                      fontSize: 16,
                                    ),
                                    border: InputBorder.none,
                                    isCollapsed: true,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w400,
                                    color: HColors.darkgrey,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isFilterRowVisible = !_isFilterRowVisible;
                                  });
                                },
                                child: Icon(
                                  _isFilterRowVisible
                                      ? Icons.filter_list_off
                                      : Icons.filter_list_sharp,
                                  color: HColors.grey,
                                  size: 24,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Filter Row
                        Visibility(
                          visible: _isFilterRowVisible,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {},
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  // Sort Icon Button
                                  GestureDetector(
                                    onTap: () {
                                      showCustomBottomSheet(
                                        context: context,
                                        builder:
                                            (context) => SortOptionsSheet(
                                              headerTitle: 'តម្រៀបដោយ',
                                              options: [
                                                SortOption(
                                                  label: 'កាលបរិច្ឆេទ',
                                                  icon:
                                                      Icons
                                                          .calendar_today_outlined,
                                                  value: 1,
                                                ),
                                                SortOption(
                                                  label: 'តម្លៃលក់(រៀល)',
                                                  icon: Icons.money_outlined,
                                                  value: 2,
                                                ),
                                              ],
                                              initialSelectedValue: 1,
                                              onOptionSelected: (value) {
                                                setState(() {
                                                  // Update sort state if needed
                                                });
                                              },
                                            ),
                                        useRootNavigator: true,
                                      );
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: HColors.grey.withOpacity(0.4),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.swap_vert,
                                        color: HColors.grey,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildFilterButton('ឧបករណ៍', () {
                                    showCustomBottomSheet(
                                      context: context,
                                      builder:
                                          (context) => SortOptionsSheet(
                                            headerTitle: 'ឧបករណ៍',
                                            options: [
                                              SortOption(
                                                label: 'តាមរយៈកុំព្យូទ័រ',
                                                icon: Icons.computer,
                                                value: 1,
                                              ),
                                              SortOption(
                                                label: 'តាមរយៈទូរស័ព្ទ',
                                                icon: Icons.phone_android,
                                                value: 2,
                                              ),
                                            ],
                                            initialSelectedValue: 1,
                                            onOptionSelected: (value) {
                                              setState(() {
                                                // Update device filter state if needed
                                              });
                                            },
                                          ),
                                      useRootNavigator: true,
                                    );
                                  }),
                                  const SizedBox(width: 8),
                                  _buildFilterButton('កាលបរិច្ឆេទ', () {
                                    showCustomBottomSheet(
                                      context: context,
                                      builder:
                                          (context) => SortOptionsSheet(
                                            headerTitle: 'កាលបរិច្ឆេទ',
                                            options: [
                                              SortOption(
                                                label: 'ទាំងអស់',
                                                icon: Icons.event,
                                                value: 1,
                                              ),
                                              SortOption(
                                                label: 'ថ្ងៃនេះ',
                                                icon: Icons.today,
                                                value: 2,
                                              ),
                                              SortOption(
                                                label: 'សប្តាហ៍នេះ',
                                                icon: Icons.today,
                                                value: 3,
                                              ),
                                              SortOption(
                                                label: 'ខែនេះ',
                                                icon: Icons.today,
                                                value: 4,
                                              ),
                                              SortOption(
                                                label: '3 ខែមុន',
                                                icon: Icons.today,
                                                value: 5,
                                              ),
                                              SortOption(
                                                label: '6 ខែមុន',
                                                icon: Icons.today,
                                                value: 6,
                                              ),
                                            ],
                                            initialSelectedValue: 1,
                                            onOptionSelected: (value) {
                                              setState(() {
                                                // Update date filter state if needed
                                              });
                                            },
                                          ),
                                      useRootNavigator: true,
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Scrollable Transaction List
                  Expanded(
                    child: RefreshIndicator(
                      key: _refreshIndicatorKey,
                      color: Colors.blue[800],
                      backgroundColor: Colors.white,
                      onRefresh: () => _refreshData(provider),
                      child:
                          provider.isLoading
                              ? const CSaleSkeleton()
                              : provider.error != null
                              ? const Center(
                                child: Text('Something went wrong'),
                              )
                              : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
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

  Widget _buildDateHeader(String date) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
        await provider.deleteSale(id);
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
          _showTransactionDetails(context, fullTransaction);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: const BoxDecoration(color: Colors.white),
          child: Column(
            children: [
              Row(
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
              SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.only(left: 40),
                child: Divider(
                  thickness: 1,
                  color: Color(0xFFE5E5E5),
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceOptionsSheet() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text('ឧបករណ៍'),
          ListTile(title: Text('តាមរយៈកុំព្យូទ័រ')),
          ListTile(title: Text('តាមរយៈទូរស័ព្ទ')),
        ],
      ),
    );
  }

  Widget _buildCategoryOptionsSheet() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text('កាលបរិច្ឆេទ'),
          ListTile(title: Text('ទាំងអស់')),
          ListTile(title: Text('ថ្ងៃនេះ')),
        ],
      ),
    );
  }
}

// Reusable Sort Options Sheet
class SortOption {
  final String label;
  final IconData icon;
  final int value;

  SortOption({required this.label, required this.icon, required this.value});
}

class SortOptionsSheet extends StatefulWidget {
  final String headerTitle;
  final List<SortOption> options;
  final int initialSelectedValue;
  final Function(int) onOptionSelected;

  const SortOptionsSheet({
    super.key,
    required this.headerTitle,
    required this.options,
    required this.initialSelectedValue,
    required this.onOptionSelected,
  });

  @override
  State<SortOptionsSheet> createState() => _SortOptionsSheetState();
}

class _SortOptionsSheetState extends State<SortOptionsSheet> {
  late int _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialSelectedValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              widget.headerTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          ...widget.options.map((option) {
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: Icon(option.icon, color: HColors.darkgrey),
              title: Text(option.label),
              trailing:
                  _selectedValue == option.value
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
              onTap: () {
                setState(() {
                  _selectedValue = option.value;
                });
                widget.onOptionSelected(_selectedValue);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }
}
