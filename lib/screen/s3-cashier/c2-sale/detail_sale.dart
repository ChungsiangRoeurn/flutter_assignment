// =======================>> Flutter Core
import 'package:flutter/material.dart';

// =======================>> Third-Party Packages
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

// =======================>> Shared Components & Helpers
import 'package:calendar/shared/component/bottom_appbar.dart';
import 'package:calendar/shared/entity/helper/colors.dart';
import 'package:calendar/shared/widget/helper.dart';


class ViewReceiptScreen extends StatelessWidget {
  final Map<String, dynamic> transaction;

  const ViewReceiptScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final DateTime orderedAt =
        DateTime.parse(transaction['ordered_at']).toLocal();
    final String formattedDate = DateFormat('dd-MM-yyyy').format(orderedAt);
    final String formattedTime = DateFormat('hh:mm a').format(orderedAt);
    final List<dynamic> details = transaction['details'] ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 24),
          onPressed: () => context.pop(), // Use go_router pop
        ),
        title: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'វិក្ក័យប័ត្រ #${transaction['receipt_number']} •',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                transaction['platform'] == 'Mobile'
                    ? Icons.phone_android_outlined
                    : Icons.monitor,
                color: Colors.black,
                size: 24,
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.download_outlined,
              color: HColors.grey,
              size: 24,
            ),
            onPressed: () {
              // Handle download action
              showConfirmDialog(
                context,
                'កុំពុងអភិវឌ្ឍន៍',
                'កុំចុច download ព្រោះកំពុងអភិវឌ្ឍន៍',
                DialogType.primary,
                () {},
              );
            },
          ),
        ],
        bottom: const CustomHeader(),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            // Cashier info section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipOval(
                      child: Container(
                        color: Colors.grey.shade300,
                        width: 40,
                        height: 40,
                        child:
                            transaction['cashier']?['avatar'] != null
                                ? Image.network(
                                  'https://pos-v2-file.uat.camcyber.com/${transaction['cashier']['avatar']}',
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                          const Icon(
                                            Icons.person,
                                            color: Color(0xFF6B7280),
                                            size: 24,
                                          ),
                                )
                                : const Icon(
                                  Icons.person,
                                  color: Color(0xFF6B7280),
                                  size: 24,
                                ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'អ្នកគិតប្រាក់',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: HColors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            transaction['cashier']?['name'] ?? 'Unknown User',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$formattedDate • $formattedTime',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.only(left: 52),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Item list
            Expanded(
              child: ListView.builder(
                itemCount: details.length + 1,
                itemBuilder: (context, index) {
                  if (index < details.length) {
                    final item = details[index];
                    final product = item['product'] ?? {};
                    final unitPrice =
                        (item['unit_price'] as num?)?.toDouble() ?? 0.0;
                    final qty = (item['qty'] as num?)?.toInt() ?? 1;
                    final totalItemPrice = unitPrice * qty;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.only(left: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Index
                          SizedBox(
                            width: 24,
                            child: Baseline(
                              baseline: 30,
                              baselineType: TextBaseline.alphabetic,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF6B7280),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Product details
                          Expanded(
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Product Image
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: const Color(0xFFF9FAFB),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child:
                                            product['image'] != null
                                                ? Image.network(
                                                  'https://pos-v2-file.uat.camcyber.com/${product['image']}',
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => const Icon(
                                                        Icons
                                                            .image_not_supported,
                                                        color: Color(
                                                          0xFF9CA3AF,
                                                        ),
                                                        size: 24,
                                                      ),
                                                )
                                                : const Icon(
                                                  Icons.image_not_supported,
                                                  color: Color(0xFF9CA3AF),
                                                  size: 24,
                                                ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Product Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  product['name'] ?? 'Unknown',
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w400,
                                                    color: Colors.black,
                                                    height: 1.2,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFD1FAE5,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  '${NumberFormat("#,##0").format(unitPrice)} ៛',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF10B981),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${product['code'] ?? ''} | ${product['type']?['name'] ?? 'Category'}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: HColors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Qty and Total Price
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '× $qty',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${NumberFormat("#,##0").format(totalItemPrice)} ៛',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF10B981),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                // Divider
                                Padding(
                                  padding: const EdgeInsets.only(left: 60),
                                  child: Divider(
                                    height: 16,
                                    thickness: 1,
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    // Total section
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text(
                          'សរុប ៖ ',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: HColors.grey,
                          ),
                        ),
                        Text(
                          '${NumberFormat("#,##0").format(transaction['total_price'] ?? 0)} ៛',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
