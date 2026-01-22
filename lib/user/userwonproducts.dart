// user_won_products.dart
import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserWonProducts extends StatefulWidget {
  const UserWonProducts({super.key});

  @override
  State<UserWonProducts> createState() => _UserWonProductsState();
}

class _UserWonProductsState extends State<UserWonProducts> {
  final Dio _dio = Dio();
  List<WonProduct> _wonProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWonProducts();
  }

  Future<void> _loadWonProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/user/won-products/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _wonProducts = (response.data['data'] as List).map((productData) {
            return WonProduct(
              bidId: productData['bid_id'].toString(),
              productId: productData['product_id'].toString(),
              productName: productData['product_name'] ?? '',
              productImage: productData['product_image'],
              productDetails: productData['product_details'] ?? '',
              winningBid: productData['winning_bid']?.toString() ?? '0',
              merchantName: productData['merchant_name'] ?? '',
              merchantEmail: productData['merchant_email'] ?? '',
              merchantPhone: productData['merchant_phone']?.toString() ?? '',
              bidDate: DateTime.parse(productData['bid_date']),
              paymentMade: productData['payment_made'] ?? false,
              paymentStatus: productData['payment_status'] ?? 'Pending',
            );
          }).toList();
        });
      }
    } catch (e) {
      print('Error loading won products: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _makePayment(String bidId, String amount) async {
    try {
      // Show payment confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => PaymentDialog(bidId: bidId, amount: amount),
      );

      if (confirmed == true) {
        // Simulate payment processing
        setState(() {
          _isLoading = true;
        });

        // Simulate API call delay
        await Future.delayed(const Duration(seconds: 2));

        // Make actual payment API call
        final response = await _dio.post(
          '$baseUrl/bids/$bidId/make-payment/',
          data: {
            'transaction_id': 'TXN_${DateTime.now().millisecondsSinceEpoch}',
            'payment_method': 'Online',
            'amount': int.parse(amount),
          },
        );

        if (response.data['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text('Payment of ₹$amount completed successfully!'),
            ),
          );
          await _loadWonProducts();
        }
      }
    } catch (e) {
      print('Payment error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Payment failed: ${e.toString()}'),
        ),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      appBar: AppBar(
        title: const Text('My Won Products'),
        backgroundColor: const Color(0xFF121212),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color.fromARGB(255, 187, 147, 45)),
              ),
            )
          : _wonProducts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        color: const Color.fromARGB(255, 187, 147, 45),
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Won Products Yet',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 238, 230, 208),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your won products will appear here',
                        style: TextStyle(
                          color: const Color.fromARGB(180, 238, 230, 208),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  backgroundColor: const Color(0xFF121212),
                  color: const Color.fromARGB(255, 187, 147, 45),
                  onRefresh: _loadWonProducts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _wonProducts.length,
                    itemBuilder: (context, index) {
                      return _WonProductCard(
                        product: _wonProducts[index],
                        onMakePayment: _makePayment,
                      );
                    },
                  ),
                ),
    );
  }
}

class _WonProductCard extends StatelessWidget {
  final WonProduct product;
  final Function(String, String) onMakePayment;

  const _WonProductCard({
    required this.product,
    required this.onMakePayment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color.fromARGB(158, 187, 147, 45),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 162, 123, 46).withOpacity(.3),
            blurRadius: 4,
            offset: const Offset(2, 2),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: product.productImage != null
                        ? DecorationImage(
                            image: NetworkImage('$baseUrl${product.productImage!}'),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: const Color(0xFF1E1E1E),
                  ),
                  child: product.productImage == null
                      ? Icon(
                          Icons.image,
                          color: Colors.grey[400],
                          size: 40,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.productName,
                        style: const TextStyle(
                          color: Color.fromARGB(255, 238, 230, 208),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.productDetails,
                        style: const TextStyle(
                          color: Color.fromARGB(180, 238, 230, 208),
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Merchant: ${product.merchantName}',
                        style: const TextStyle(
                          color: Color.fromARGB(180, 238, 230, 208),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Payment section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: product.paymentMade ? Colors.green : const Color.fromARGB(255, 187, 147, 45),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Winning Bid:',
                        style: TextStyle(
                          color: Color.fromARGB(255, 238, 230, 208),
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '₹${product.winningBid}',
                        style: const TextStyle(
                          color: Color.fromARGB(255, 187, 147, 45),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: product.paymentMade ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: product.paymentMade ? Colors.green : Colors.orange,
                          ),
                        ),
                        child: Text(
                          product.paymentStatus.toUpperCase(),
                          style: TextStyle(
                            color: product.paymentMade ? Colors.green : Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!product.paymentMade)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => onMakePayment(product.bidId, product.winningBid),
                          child: const Text(
                            'Pay Now',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Won on: ${_formatDate(product.bidDate)}',
                  style: const TextStyle(
                    color: Color.fromARGB(180, 238, 230, 208),
                    fontSize: 12,
                  ),
                ),
                if (product.merchantPhone.isNotEmpty)
                  Text(
                    'Contact: ${product.merchantPhone}',
                    style: const TextStyle(
                      color: Color.fromARGB(180, 238, 230, 208),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class PaymentDialog extends StatefulWidget {
  final String bidId;
  final String amount;

  const PaymentDialog({super.key, required this.bidId, required this.amount});

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF121212),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: Color.fromARGB(255, 187, 147, 45),
          width: 1.2,
        ),
      ),
      title: const Text(
        'Confirm Payment',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Color.fromARGB(255, 238, 230, 208),
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.payment_rounded,
            color: Color.fromARGB(255, 187, 147, 45),
            size: 50,
          ),
          const SizedBox(height: 16),
          const Text(
            'You are about to make a payment for your won product:',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color.fromARGB(180, 238, 230, 208),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color.fromARGB(255, 187, 147, 45),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    color: Color.fromARGB(255, 238, 230, 208),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${widget.amount}',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 187, 147, 45),
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_isProcessing)
            Column(
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color.fromARGB(255, 187, 147, 45)),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Processing payment...',
                  style: TextStyle(
                    color: Color.fromARGB(180, 238, 230, 208),
                  ),
                ),
              ],
            ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        if (!_isProcessing) ...[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color.fromARGB(255, 187, 147, 45),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 187, 147, 45),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              setState(() {
                _isProcessing = true;
              });
              
              // Simulate payment processing
              Future.delayed(const Duration(seconds: 2), () {
                Navigator.pop(context, true);
              });
            },
            child: const Text(
              'Confirm Payment',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class WonProduct {
  final String bidId;
  final String productId;
  final String productName;
  final String? productImage;
  final String productDetails;
  final String winningBid;
  final String merchantName;
  final String merchantEmail;
  final String merchantPhone;
  final DateTime bidDate;
  final bool paymentMade;
  final String paymentStatus;

  WonProduct({
    required this.bidId,
    required this.productId,
    required this.productName,
    this.productImage,
    required this.productDetails,
    required this.winningBid,
    required this.merchantName,
    required this.merchantEmail,
    required this.merchantPhone,
    required this.bidDate,
    required this.paymentMade,
    required this.paymentStatus,
  });
}