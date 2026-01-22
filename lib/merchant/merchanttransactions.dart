import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Transaction {
  final String transactionId;
  final String biddingId;
  final String productId;
  final String productName;
  final String buyerId;
  final String buyerName;
  final String buyerEmail;
  final String buyerPhone;
  final String amount;
  final DateTime? transactionDate;
  final String status;
  final String paymentMethod;

  Transaction({
    required this.transactionId,
    required this.biddingId,
    required this.productId,
    required this.productName,
    required this.buyerId,
    required this.buyerName,
    required this.buyerEmail,
    required this.buyerPhone,
    required this.amount,
    this.transactionDate,
    required this.status,
    required this.paymentMethod,
  });
}

class MerchantTransactions extends StatefulWidget {
  const MerchantTransactions({super.key});

  @override
  State<MerchantTransactions> createState() => _MerchantTransactionsState();
}

class _MerchantTransactionsState extends State<MerchantTransactions> {
  final List<Transaction> _transactions = [];
  final Dio _dio = Dio();
  bool _isLoading = true;
  Map<String, dynamic> _statistics = {};
  List<dynamic> _monthlyEarnings = [];


  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _loadStatistics();
    _loadMonthlyEarnings();
  }

  // Load transactions from API
  Future<void> _loadTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/transactions/merchant/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _transactions.clear();
          for (var txData in response.data['data']) {
            _transactions.add(Transaction(
              transactionId: txData['transaction_id']?.toString() ?? 'N/A',
              biddingId: txData['bidding_id'].toString(),
              productId: txData['product_id'].toString(),
              productName: txData['product_name'] ?? 'Unknown Product',
              buyerId: txData['buyer_id'].toString(),
              buyerName: txData['buyer_name'] ?? 'Unknown Buyer',
              buyerEmail: txData['buyer_email'] ?? '',
              buyerPhone: txData['buyer_phone']?.toString() ?? '',
              amount: txData['amount']?.toString() ?? '0',
              transactionDate: txData['transaction_date'] != null 
                  ? DateTime.parse(txData['transaction_date']) 
                  : null,
              status: txData['status'] ?? 'Pending',
              paymentMethod: txData['payment_method'] ?? 'Unknown',
            ));
          }
        });
      }
    } catch (e) {
      print('Error loading transactions: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load transactions: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Load statistics
  Future<void> _loadStatistics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/transactions/statistics/',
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

  // Load monthly earnings
  Future<void> _loadMonthlyEarnings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/transactions/monthly-earnings/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _monthlyEarnings = response.data['monthly_earnings'];
        });
      }
    } catch (e) {
      print('Error loading monthly earnings: $e');
    }
  }

  // Create transaction for pending payment
  Future<void> _createTransaction(String biddingId) async {
    try {
      // Generate a transaction ID (in real app, this would come from payment gateway)
      final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
      
      final response = await _dio.post(
        '$baseUrl/transactions/create/',
        data: {
          'bidding_id': biddingId,
          'transaction_id': transactionId,
        },
      );

      if (response.data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('Transaction created successfully!'),
          ),
        );
        await _loadTransactions(); // Refresh transactions
        await _loadStatistics(); // Refresh statistics
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to create transaction: $e'),
        ),
      );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not Processed';
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return const Color.fromARGB(255, 187, 147, 45);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      body: Column(
        children: [
          const SizedBox(height: 60),
          const Center(
            child: Text(
              'TRANSACTIONS',
              style: TextStyle(
                color: Color.fromARGB(255, 238, 230, 208),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'View all your earnings',
            style: TextStyle(
              color: Color.fromARGB(180, 238, 230, 208),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          // Total Earnings Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromARGB(255, 117, 98, 35),
                    Color.fromARGB(255, 72, 61, 23),
                  ],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(255, 162, 123, 46).withOpacity(.5),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Total Earnings',
                    style: TextStyle(
                      color: Color.fromARGB(180, 255, 255, 255),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹${_statistics['total_earnings']?.toString() ?? '0'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_statistics['completed_transactions']?.toString() ?? '0'} completed transactions',
                    style: const TextStyle(
                      color: Color.fromARGB(180, 255, 255, 255),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Monthly Earnings Section
          if (_monthlyEarnings.isNotEmpty) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color.fromARGB(158, 187, 147, 45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Earnings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._monthlyEarnings.take(3).map((month) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            month['month_name'],
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          Text(
                            '₹${month['earnings']}',
                            style: const TextStyle(
                              color: Color.fromARGB(255, 187, 147, 45),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _transactions.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              color: Color.fromARGB(255, 187, 147, 45),
                              size: 64,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No Transactions Yet',
                              style: TextStyle(
                                color: Color.fromARGB(255, 238, 230, 208),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Transactions will appear here when payments are processed',
                              style: TextStyle(
                                color: Color.fromARGB(180, 238, 230, 208),
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadTransactions,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final transaction = _transactions[index];
                            return _buildTransactionCard(transaction);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet,
                        color: Color.fromARGB(255, 187, 147, 45),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.transactionId,
                          style: const TextStyle(
                            color: Color.fromARGB(180, 238, 230, 208),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          transaction.productName,
                          style: const TextStyle(
                            color: Color.fromARGB(255, 238, 230, 208),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(transaction.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _getStatusColor(transaction.status)),
                  ),
                  child: Text(
                    transaction.status,
                    style: TextStyle(
                      color: _getStatusColor(transaction.status),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _buildDetailRow('Buyer:', transaction.buyerName),
                  const SizedBox(height: 8),
                  _buildDetailRow('Email:', transaction.buyerEmail),
                  const SizedBox(height: 8),
                  _buildDetailRow('Phone:', transaction.buyerPhone),
                  const SizedBox(height: 8),
                  _buildDetailRow('Payment Method:', transaction.paymentMethod),
                  const SizedBox(height: 8),
                  _buildDetailRow('Date & Time:', _formatDate(transaction.transactionDate)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Amount',
                  style: TextStyle(
                    color: Color.fromARGB(180, 238, 230, 208),
                    fontSize: 14,
                  ),
                ),
                Text(
                  '₹${transaction.amount}',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 187, 147, 45),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (transaction.status == 'Pending') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    _createTransaction(transaction.biddingId);
                  },
                  child: const Text(
                    'Mark as Paid',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              color: Color.fromARGB(180, 238, 230, 208),
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color.fromARGB(255, 238, 230, 208),
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}