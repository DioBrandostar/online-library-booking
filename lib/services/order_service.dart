import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_service.dart';

class OrderResult {
  const OrderResult({
    required this.success,
    required this.message,
    this.orderId,
  });

  final bool success;
  final String message;
  final String? orderId;
}

class OrderService {
  OrderService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<OrderResult> placeOrder({
    required String userId,
    required List<CartItem> items,
    required String customerName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String notes,
    required String paymentMethod,
  }) async {
    if (items.isEmpty) {
      return const OrderResult(
        success: false,
        message: 'Your cart is empty.',
      );
    }

    if (userId.isEmpty) {
      return const OrderResult(
        success: false,
        message: 'You must be signed in to place an order.',
      );
    }

    final orderRef = _firestore.collection('orders').doc();

    try {
      return await _firestore.runTransaction((transaction) async {
        final bookSnapshots = <DocumentSnapshot<Map<String, dynamic>>>[];

        // Read every book before performing any writes.
        for (final item in items) {
          final bookRef = _firestore.collection('books').doc(item.book.id);

          final snapshot = await transaction.get(bookRef);
          bookSnapshots.add(snapshot);
        }

        var subtotal = 0;
        final orderItems = <Map<String, dynamic>>[];

        for (var i = 0; i < items.length; i++) {
          final cartItem = items[i];
          final snapshot = bookSnapshots[i];

          if (!snapshot.exists || snapshot.data() == null) {
            throw Exception('${cartItem.book.title} no longer exists.');
          }

          final data = snapshot.data()!;

          final stock = (data['stock'] as num?)?.toInt() ?? 0;
          final price = (data['priceInPiastres'] as num?)?.toInt() ?? 0;
          final isActive = data['isActive'] as bool? ?? false;

          if (!isActive) {
            throw Exception('${cartItem.book.title} is unavailable.');
          }

          if (cartItem.quantity > stock) {
            throw Exception(
              'Only $stock copies of ${cartItem.book.title} remain.',
            );
          }

          if (price < 0) {
            throw Exception('Invalid price for ${cartItem.book.title}.');
          }

          final itemTotal = price * cartItem.quantity;
          subtotal += itemTotal;

          orderItems.add({
            'bookId': snapshot.id,
            'title': data['title'] ?? 'Untitled',
            'author': data['author'] ?? 'Unknown author',
            'priceInPiastres': price,
            'quantity': cartItem.quantity,
            'totalInPiastres': itemTotal,
          });
        }

        // All reads are complete. Now perform the writes.
        for (var i = 0; i < items.length; i++) {
          final bookRef = _firestore.collection('books').doc(items[i].book.id);

          final currentStock =
              (bookSnapshots[i].data()!['stock'] as num).toInt();

          transaction.update(bookRef, {
            'stock': currentStock - items[i].quantity,
          });

          // Clear the ordered books from the user's persisted cart in
          // the same transaction, so cart and order never disagree.
          transaction.delete(
            _firestore
                .collection('users')
                .doc(userId)
                .collection('cart')
                .doc(items[i].book.id),
          );
        }

        transaction.set(orderRef, {
          'userId': userId,
          'customerName': customerName,
          'email': email,
          'phone': phone,
          'address': address,
          'city': city,
          'deliveryNotes': notes,
          'items': orderItems,
          'subtotalInPiastres': subtotal,
          'totalInPiastres': subtotal,
          'currency': 'EGP',
          'paymentMethod': paymentMethod,
          'paymentStatus': paymentMethod == 'cod' ? 'unpaid' : 'paid_demo',
          'orderStatus': 'placed',
          'createdAt': FieldValue.serverTimestamp(),
        });

        return OrderResult(
          success: true,
          message: 'Order placed successfully!',
          orderId: orderRef.id,
        );
      });
    } catch (e) {
      return OrderResult(
        success: false,
        message: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}
