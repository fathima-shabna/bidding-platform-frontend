import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiddingItem {
  final String productId;
  final String productName;
  final String? productImage;
  final String productDetails;
  final String startingPrice;
  final String highestBid;
  final int totalBids;
  final String status;
  final DateTime? firstBidDate;
  final DateTime? lastBidDate;

  BiddingItem({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.productDetails,
    required this.startingPrice,
    required this.highestBid,
    required this.totalBids,
    required this.status,
    this.firstBidDate,
    this.lastBidDate,
  });
}

class BidDetail {
  final String bidId;
  final String userName;
  final String userEmail;
  final String bidAmount;
  final DateTime bidTime;
  final String status;

  BidDetail({
    required this.bidId,
    required this.userName,
    required this.userEmail,
    required this.bidAmount,
    required this.bidTime,
    required this.status,
  });
}

class MerchantBiddingHistory extends StatefulWidget {
  const MerchantBiddingHistory({super.key});

  @override
  State<MerchantBiddingHistory> createState() => _MerchantBiddingHistoryState();
}

class _MerchantBiddingHistoryState extends State<MerchantBiddingHistory> {
  final List<BiddingItem> _biddingHistory = [];
  final Dio _dio = Dio();
  bool _isLoading = true;
  Map<String, dynamic> _statistics = {};


  @override
  void initState() {
    super.initState();
    _loadBiddingHistory();
    _loadStatistics();
  }

  // Load bidding history from API
  Future<void> _loadBiddingHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/bidding-history/merchant/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _biddingHistory.clear();
          for (var itemData in response.data['data']) {
            _biddingHistory.add(BiddingItem(
              productId: itemData['product_id'].toString(),
              productName: itemData['product_name'] ?? 'Unknown Product',
              productImage: itemData['product_image'],
              productDetails: itemData['product_details'] ?? '',
              startingPrice: itemData['starting_price']?.toString() ?? '0',
              highestBid: itemData['highest_bid']?.toString() ?? '0',
              totalBids: itemData['total_bids'] ?? 0,
              status: itemData['status'] ?? 'Closed',
              firstBidDate: itemData['first_bid_date'] != null 
                  ? DateTime.parse(itemData['first_bid_date']) 
                  : null,
              lastBidDate: itemData['last_bid_date'] != null 
                  ? DateTime.parse(itemData['last_bid_date']) 
                  : null,
            ));
          }
        });
      }
    } catch (e) {
      print('Error loading bidding history: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load bidding history: $e')),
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
        '$baseUrl/bidding-statistics/merchant/',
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

  // View detailed bidding for a product
  Future<void> _viewProductBiddingDetails(String productId, String productName) async {
    try {
      final response = await _dio.get(
        '$baseUrl/bidding-details/product/$productId/',
      );

      if (response.data['status'] == 'success') {
        final data = response.data;
        _showBiddingDetailsDialog(data, productName);
      }
    } catch (e) {
      print('Error loading bidding details: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load bidding details: $e')),
      );
    }
  }

  void _showBiddingDetailsDialog(Map<String, dynamic> data, String productName) {
    final productInfo = data['product_info'];
    final biddingStats = data['bidding_stats'];
    final bidDetails = data['bid_details'];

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
        title: Text(
          'Bidding Details - $productName',
          style: const TextStyle(
            color: Color.fromARGB(255, 238, 230, 208),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bidding Statistics
              const Text(
                'Bidding Statistics:',
                style: TextStyle(
                  color: Color.fromARGB(255, 238, 230, 208),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              _buildDetailRow('Total Bids:', '${biddingStats['total_bids']}'),
              _buildDetailRow('Highest Bid:', '₹${biddingStats['highest_bid']}'),
              _buildDetailRow('Lowest Bid:', '₹${biddingStats['lowest_bid']}'),
              _buildDetailRow('Highest Bidder:', biddingStats['highest_bidder'] ?? 'No bids yet'),
              
              const SizedBox(height: 16),
              const Text(
                'Recent Bids:',
                style: TextStyle(
                  color: Color.fromARGB(255, 238, 230, 208),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              
              // Bid List
              ...bidDetails.take(5).map<Widget>((bid) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color.fromARGB(255, 187, 147, 45)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, color: Colors.blue, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bid['user_name'],
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          Text(
                            '₹${bid['bid_amount']}',
                            style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatTime(DateTime.parse(bid['bid_time'])),
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  ],
                ),
              )).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(
                color: Color.fromARGB(255, 187, 147, 45),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Color.fromARGB(180, 238, 230, 208),
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color.fromARGB(255, 238, 230, 208),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'closed':
        return Colors.orange;
      case 'cancelled':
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
              'BIDDING HISTORY',
              style: TextStyle(
                color: Color.fromARGB(255, 238, 230, 208),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Track all your product biddings',
            style: TextStyle(
              color: Color.fromARGB(180, 238, 230, 208),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          // Statistics Card
          if (_statistics.isNotEmpty) _buildStatisticsCard(),

          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _biddingHistory.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.gavel, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No Bidding History',
                              style: TextStyle(color: Colors.grey, fontSize: 18),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Your product bidding history will appear here',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadBiddingHistory,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: _biddingHistory.length,
                          itemBuilder: (context, index) {
                            final item = _biddingHistory[index];
                            return _buildBiddingCard(item);
                          },
                        ),
                      ),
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
          _buildStatItem('Active', _statistics['active_products']?.toString() ?? '0'),
          _buildStatItem('Total Bids', _statistics['total_bids']?.toString() ?? '0'),
          _buildStatItem('Revenue', '₹${_statistics['total_revenue']?.toString() ?? '0'}'),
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

  Widget _buildBiddingCard(BiddingItem item) {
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
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[800],
                        ),
                        child: item.productImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  '$baseUrl${item.productImage!}',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(Icons.shopping_bag, color: Colors.grey);
                                  },
                                ),
                              )
                            : const Icon(Icons.shopping_bag, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              style: const TextStyle(
                                color: Color.fromARGB(255, 238, 230, 208),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (item.productDetails.isNotEmpty)
                              Text(
                                item.productDetails,
                                style: const TextStyle(
                                  color: Color.fromARGB(180, 238, 230, 208),
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(item.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _getStatusColor(item.status)),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(
                      color: _getStatusColor(item.status),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Starting Price:', '₹${item.startingPrice}'),
            const SizedBox(height: 8),
            _buildDetailRow('Highest Bid:', '₹${item.highestBid}'),
            const SizedBox(height: 8),
            _buildDetailRow('Total Bids:', '${item.totalBids} bids'),
            const SizedBox(height: 8),
            if (item.firstBidDate != null)
              _buildDetailRow('First Bid:', _formatDate(item.firstBidDate)),
            if (item.lastBidDate != null)
              _buildDetailRow('Last Bid:', _formatDate(item.lastBidDate)),
            const SizedBox(height: 16),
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
                  _viewProductBiddingDetails(item.productId, item.productName);
                },
                child: const Text(
                  'View Bidding Details',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}