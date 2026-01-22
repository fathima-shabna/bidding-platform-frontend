// import 'package:flutter/material.dart';

// class transaction extends StatefulWidget {
//   const transaction({super.key});

//   @override
//   State<transaction> createState() => _transactionState();
// }

// class _transactionState extends State<transaction> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(172, 47, 45, 45),
//       body: Column(
//         children: [
//           SizedBox(height: 60),
//           Center(
//             child: Text(
//               'View Transactions',
//               style: TextStyle(
//                 color: const Color.fromARGB(255, 238, 230, 208),
//                 fontSize: 30,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Expanded(
//             child: ListView.builder(
//               itemCount: 3,
//               itemBuilder: (context, index) {
//                 return Padding(
//                   padding: const EdgeInsets.all(10.0),
//                   child: Card(
//                     elevation: 10,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15),
//                       side: BorderSide(
//                         color: const Color.fromARGB(158, 187, 147, 45),
//                         width: 1,
//                       ),
//                     ),
//                     shadowColor: const Color.fromARGB(255, 162, 123, 46),
//                     color: const Color(0xFF121212),
//                     child: ListTile(
//                       leading: Icon(
//                         Icons.gavel,
//                         color: const Color.fromARGB(255, 238, 230, 208),
//                       ),
//                       title: Padding(
//                         padding: const EdgeInsets.only(top: 10, bottom: 10),
//                         child: Text(
//                           'Bidding Item ',
//                           style: TextStyle(
//                             color: const Color.fromARGB(255, 238, 230, 208),
//                           ),
//                         ),
//                       ),

//                       subtitle: Column(
//                         children: [
//                           Text(
//                             'Prcie',
//                             style: TextStyle(
//                               color: const Color.fromARGB(255, 238, 230, 208),
//                             ),
//                           ),
//                           Text(
//                             'Date',
//                             style: TextStyle(
//                               color: const Color.fromARGB(255, 238, 230, 208),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Transaction {
  final String id;
  final String transactionId;
  final String productName;
  final String merchantName;
  final int bidAmount;
  final DateTime transactionDate;
  final String status;
  final String? productImage;

  Transaction({
    required this.id,
    required this.transactionId,
    required this.productName,
    required this.merchantName,
    required this.bidAmount,
    required this.transactionDate,
    required this.status,
    this.productImage,
  });
}

class UserTransactionsPage extends StatefulWidget {
  const UserTransactionsPage({super.key});

  @override
  State<UserTransactionsPage> createState() => _UserTransactionsPageState();
}

class _UserTransactionsPageState extends State<UserTransactionsPage> {
  final Dio _dio = Dio();
  final List<Transaction> _transactions = [];
  bool _isLoading = true;
  Map<String, dynamic> _statistics = {};

  @override
  void initState() {
    super.initState();
    _loadUserTransactions();
    _loadStatistics();
  }

  // Load user transactions
  Future<void> _loadUserTransactions() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      print('Loading transactions for login_id: $loginId');

      if (loginId == null) {
        _showErrorSnackBar('User not logged in');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final response = await _dio.get(
        '$baseUrl/transactions/user/',
        queryParameters: {'login_id': loginId},
      );

      print('API Response: ${response.data}');

      if (response.data['status'] == 'success') {
        setState(() {
          _transactions.clear();
          for (var txData in response.data['data']) {
            _transactions.add(Transaction(
              id: txData['id'].toString(),
              transactionId: txData['transaction_id']?.toString() ?? 'N/A',
              productName: txData['product_name'] ?? 'Unknown Product',
              merchantName: txData['merchant_name'] ?? 'Unknown Merchant',
              bidAmount: txData['bid_amount'] ?? 0,
              transactionDate: DateTime.parse(txData['transaction_date']),
              status: txData['status'] ?? 'Completed',
              productImage: txData['product_image'],
            ));
          }
        });
      } else {
        _showErrorSnackBar(response.data['message'] ?? 'Failed to load transactions');
      }
    } catch (e) {
      print('Error loading transactions: $e');
      _showErrorSnackBar('Failed to load transactions: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Load user transaction statistics
  Future<void> _loadStatistics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      if (loginId == null) return;

      final response = await _dio.get(
        '$baseUrl/transactions/user-statistics/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _statistics = response.data['statistics'];
        });
      }
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(message),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      case 'refunded':
        return Colors.blue;
      default:
        return const Color.fromARGB(255, 187, 147, 45);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatCurrency(int amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        foregroundColor: const Color.fromARGB(255, 238, 230, 208),
        title: const Text('My Transactions'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Statistics Card
          if (_statistics.isNotEmpty) _buildStatisticsCard(),

          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transaction History',
                  style: TextStyle(
                    color: const Color.fromARGB(255, 238, 230, 208),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Total: ${_transactions.length}',
                  style: TextStyle(
                    color: const Color.fromARGB(255, 187, 147, 45),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Transactions List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color.fromARGB(255, 187, 147, 45)),
                    ),
                  )
                : _transactions.isEmpty
                    ? _buildEmptyState()
                    : _buildTransactionsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color.fromARGB(158, 187, 147, 45),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', _statistics['total_transactions']?.toString() ?? '0'),
          _buildStatItem('Spent', '₹${_statistics['total_spent']?.toString() ?? '0'}'),
          _buildStatItem('Won', _statistics['successful_bids']?.toString() ?? '0'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color.fromARGB(255, 187, 147, 45),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color.fromARGB(180, 238, 230, 208),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            color: const Color.fromARGB(255, 187, 147, 45),
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'No Transactions Yet',
            style: TextStyle(
              color: const Color.fromARGB(255, 238, 230, 208),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your successful bids and purchases will appear here',
            style: TextStyle(
              color: const Color.fromARGB(180, 238, 230, 208),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 187, 147, 45),
              foregroundColor: Colors.black,
            ),
            onPressed: _loadUserTransactions,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    return RefreshIndicator(
      backgroundColor: const Color(0xFF121212),
      color: const Color.fromARGB(255, 187, 147, 45),
      onRefresh: _loadUserTransactions,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _transactions.length,
        itemBuilder: (context, index) {
          return _buildTransactionCard(_transactions[index]);
        },
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromARGB(255, 187, 147, 45),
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
            // Product and Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.productName,
                        style: const TextStyle(
                          color: Color.fromARGB(255, 238, 230, 208),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Merchant: ${transaction.merchantName}',
                        style: const TextStyle(
                          color: Color.fromARGB(180, 238, 230, 208),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(transaction.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getStatusColor(transaction.status),
                    ),
                  ),
                  child: Text(
                    transaction.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(transaction.status),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Product Image and Details
            Row(
              children: [
                // Product Image
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[800],
                    image: transaction.productImage != null
                        ? DecorationImage(
                            image: NetworkImage(transaction.productImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: transaction.productImage == null
                      ? Icon(
                          Icons.image_outlined,
                          color: Colors.grey[400],
                        )
                      : null,
                ),

                const SizedBox(width: 12),

                // Transaction Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Transaction ID: ${transaction.transactionId}',
                        style: const TextStyle(
                          color: Color.fromARGB(180, 238, 230, 208),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Amount: ${_formatCurrency(transaction.bidAmount)}',
                        style: const TextStyle(
                          color: Color.fromARGB(255, 187, 147, 45),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(transaction.transactionDate),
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
          ],
        ),
      ),
    );
  }
}