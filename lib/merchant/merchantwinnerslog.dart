import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Winner {
  final String productId;
  final String productName;
  final String? productImage;
  final String winnerId;
  final String winnerName;
  final String winnerEmail;
  final String winnerPhone;
  final String winningBid;
  final DateTime bidDate;
  final String paymentStatus;
  final String deliveryStatus;
  final String? transactionId;
  final DateTime? transactionDate;

  Winner({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.winnerId,
    required this.winnerName,
    required this.winnerEmail,
    required this.winnerPhone,
    required this.winningBid,
    required this.bidDate,
    required this.paymentStatus,
    required this.deliveryStatus,
    this.transactionId,
    this.transactionDate,
  });
}

class MerchantWinnersLog extends StatefulWidget {
  const MerchantWinnersLog({super.key});

  @override
  State<MerchantWinnersLog> createState() => _MerchantWinnersLogState();
}

class _MerchantWinnersLogState extends State<MerchantWinnersLog> {
  final List<Winner> _winners = [];
  final Dio _dio = Dio();
  bool _isLoading = true;
  Map<String, dynamic> _statistics = {};
  bool _showTableView = true; // Toggle between card and table view


  @override
  void initState() {
    super.initState();
    _loadWinnersLog();
    _loadStatistics();
  }

  // Load winners log from API
  Future<void> _loadWinnersLog() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/winners-log/merchant/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _winners.clear();
          for (var winnerData in response.data['data']) {
            _winners.add(Winner(
              productId: winnerData['product_id'].toString(),
              productName: winnerData['product_name'] ?? 'Unknown Product',
              productImage: winnerData['product_image'],
              winnerId: winnerData['winner_id'].toString(),
              winnerName: winnerData['winner_name'] ?? 'Unknown Winner',
              winnerEmail: winnerData['winner_email'] ?? '',
              winnerPhone: winnerData['winner_phone']?.toString() ?? '',
              winningBid: winnerData['winning_bid']?.toString() ?? '0',
              bidDate: DateTime.parse(winnerData['bid_date']),
              paymentStatus: winnerData['payment_status'] ?? 'Pending',
              deliveryStatus: winnerData['delivery_status'] ?? 'Not Shipped',
              transactionId: winnerData['transaction_id']?.toString(),
              transactionDate: winnerData['transaction_date'] != null 
                  ? DateTime.parse(winnerData['transaction_date']) 
                  : null,
            ));
          }
        });
      }
    } catch (e) {
      print('Error loading winners log: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load winners log: $e')),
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
        '$baseUrl/winners-statistics/merchant/',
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

  // Update delivery status
  Future<void> _updateDeliveryStatus(String bidId, String status) async {
    try {
      final response = await _dio.put(
        '$baseUrl/winners-log/update-delivery/$bidId/',
        data: {'delivery_status': status},
      );

      if (response.data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(response.data['message']),
          ),
        );
        await _loadWinnersLog(); // Refresh data
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to update delivery status: $e'),
        ),
      );
    }
  }

  void _showDeliveryStatusDialog(Winner winner) {
    final List<String> statusOptions = ['Not Shipped', 'Processing', 'In Transit', 'Delivered'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: Color.fromARGB(255, 187, 147, 45),
            width: 1.2,
          ),
        ),
        title: const Text(
          'Update Delivery Status',
          style: TextStyle(
            color: Color.fromARGB(255, 238, 230, 208),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statusOptions.map((status) => ListTile(
            title: Text(
              status,
              style: TextStyle(
                color: Colors.white,
                fontWeight: winner.deliveryStatus == status ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: winner.deliveryStatus == status 
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
              Navigator.pop(context);
              _updateDeliveryStatus(winner.winnerId, status);
            },
          )).toList(),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'delivered':
        return Colors.green;
      case 'processing':
      case 'in transit':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      default:
        return Colors.red;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
              'WINNERS LOG',
              style: TextStyle(
                color: Color.fromARGB(255, 238, 230, 208),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Track all auction winners',
            style: TextStyle(
              color: Color.fromARGB(180, 238, 230, 208),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          // Statistics Card
          if (_statistics.isNotEmpty) _buildStatisticsCard(),

          // View Toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Table View:',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: _showTableView,
                  onChanged: (value) {
                    setState(() {
                      _showTableView = value;
                    });
                  },
                  activeColor: const Color.fromARGB(255, 187, 147, 45),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _winners.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.emoji_events_outlined,
                              color: Color.fromARGB(255, 187, 147, 45),
                              size: 64,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No winners yet',
                              style: TextStyle(
                                color: Color.fromARGB(255, 238, 230, 208),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Winners will appear here after auctions close',
                              style: TextStyle(
                                color: Color.fromARGB(180, 238, 230, 208),
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : _showTableView
                        ? _buildTableView()
                        : _buildCardView(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
          _buildStatItem('Products', _statistics['total_products']?.toString() ?? '0'),
          _buildStatItem('Winners', _statistics['products_with_winners']?.toString() ?? '0'),
          _buildStatItem('Revenue', '₹${_statistics['total_revenue']?.toString() ?? '0'}'),
          _buildStatItem('Paid', _statistics['paid_winners']?.toString() ?? '0'),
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

  Widget _buildCardView() {
    return RefreshIndicator(
      onRefresh: _loadWinnersLog,
      child: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: _winners.length,
        itemBuilder: (context, index) {
          final winner = _winners[index];
          return _buildWinnerCard(winner);
        },
      ),
    );
  }

  Widget _buildTableView() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          columnSpacing: 20,
          dataRowMinHeight: 60,
          dataRowMaxHeight: 80,
          headingRowColor: MaterialStateProperty.all(const Color(0xFF1E1E1E)),
          columns: const [
            DataColumn(
              label: Text(
                'Product',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Winner',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Bid Amount',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Payment',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Delivery',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Actions',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          rows: _winners.map((winner) => DataRow(
            cells: [
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      winner.productName,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _formatDate(winner.bidDate),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              DataCell(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      winner.winnerName,
                      style: const TextStyle(color: Colors.white),
                    ),
                    Text(
                      winner.winnerPhone,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              DataCell(
                Text(
                  '₹${winner.winningBid}',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 187, 147, 45),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(winner.paymentStatus).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getStatusColor(winner.paymentStatus)),
                  ),
                  child: Text(
                    winner.paymentStatus,
                    style: TextStyle(
                      color: _getStatusColor(winner.paymentStatus),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              DataCell(
                InkWell(
                  onTap: () => _showDeliveryStatusDialog(winner),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(winner.deliveryStatus).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _getStatusColor(winner.deliveryStatus)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          winner.deliveryStatus,
                          style: TextStyle(
                            color: _getStatusColor(winner.deliveryStatus),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit, size: 12, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.phone, color: Colors.green, size: 20),
                      onPressed: () {
                        // Make phone call
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.email, color: Colors.blue, size: 20),
                      onPressed: () {
                        // Send email
                      },
                    ),
                  ],
                ),
              ),
            ],
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildWinnerCard(Winner winner) {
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
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Color.fromARGB(255, 255, 215, 0),
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        winner.productName,
                        style: const TextStyle(
                          color: Color.fromARGB(255, 238, 230, 208),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Won on: ${_formatDate(winner.bidDate)}',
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Winner Details',
                    style: TextStyle(
                      color: Color.fromARGB(255, 187, 147, 45),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow('Name:', winner.winnerName),
                  const SizedBox(height: 8),
                  _buildDetailRow('Email:', winner.winnerEmail),
                  const SizedBox(height: 8),
                  _buildDetailRow('Phone:', winner.winnerPhone),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Winning Bid',
                        style: TextStyle(
                          color: Color.fromARGB(180, 238, 230, 208),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${winner.winningBid}',
                        style: const TextStyle(
                          color: Color.fromARGB(255, 187, 147, 45),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatusChip('Payment', winner.paymentStatus),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _showDeliveryStatusDialog(winner),
                        child: _buildStatusChip('Delivery', winner.deliveryStatus),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color.fromARGB(255, 187, 147, 45),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 187, 147, 45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('Call', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      // Make phone call
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color.fromARGB(255, 187, 147, 45),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 187, 147, 45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.email, size: 18),
                    label: const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      // Send email
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 70,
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

  Widget _buildStatusChip(String label, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _getStatusColor(status), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: _getStatusColor(status),
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            status,
            style: TextStyle(
              color: _getStatusColor(status),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}