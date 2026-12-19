
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  String _formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }
    return 'Date unavailable';
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;

    if (uid.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view your orders.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load your orders.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final orders = snapshot.data?.docs.toList() ?? [];

          orders.sort((a, b) {
            final aDate = a.data()['createdAt'];
            final bDate = b.data()['createdAt'];

            final aMillis = aDate is Timestamp
                ? aDate.millisecondsSinceEpoch
                : 0;
            final bMillis = bDate is Timestamp
                ? bDate.millisecondsSinceEpoch
                : 0;

            return bMillis.compareTo(aMillis);
          });

          if (orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 65,
                      color: AppTheme.muted,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No orders yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your purchases will appear here.',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Continue shopping'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = orders[index].data();
              final items =
                  (order['items'] as List<dynamic>?) ?? [];

              final total =
                  (order['totalInPiastres'] as num?)?.toInt() ?? 0;

              final paymentMethod =
                  order['paymentMethod'] as String? ?? 'unknown';

              final paymentStatus =
                  order['paymentStatus'] as String? ?? 'unknown';

              final orderStatus =
                  order['orderStatus'] as String? ?? 'unknown';

              final orderId = orders[index].id;

              return Card(
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    16, 0, 16, 16,
                  ),
                  title: Text(
                    'Order #${orderId.substring(0, 8)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${_formatDate(order['createdAt'])} · ${items.length} item types',
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  trailing: Text(
                    'EGP ${(total / 100).toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppTheme.teal,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  children: [
                    const Divider(),
                    ...items.map((rawItem) {
                      final item =
                          Map<String, dynamic>.from(rawItem as Map);

                      final title =
                          item['title'] as String? ?? 'Unknown book';

                      final quantity =
                          (item['quantity'] as num?)?.toInt() ?? 0;

                      final itemTotal =
                          (item['totalInPiastres'] as num?)
                                  ?.toInt() ??
                              0;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 7,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('$title × $quantity'),
                            ),
                            Text(
                              'EGP ${(itemTotal / 100).toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 24),
                    _infoRow('Order status', orderStatus),
                    _infoRow(
                      'Payment method',
                      paymentMethod == 'cod'
                          ? 'Cash on Delivery'
                          : paymentMethod == 'online_demo'
                              ? 'Online Payment (Demo)'
                              : paymentMethod,
                    ),
                    _infoRow(
                      'Payment status',
                      paymentStatus == 'paid_demo'
                          ? 'Paid (Demo)'
                          : paymentStatus,
                    ),
                    _infoRow(
                      'Delivery address',
                      '${order['address'] ?? ''}, ${order['city'] ?? ''}',
                    ),
                    _infoRow(
                      'Phone',
                      order['phone'] as String? ?? '',
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
