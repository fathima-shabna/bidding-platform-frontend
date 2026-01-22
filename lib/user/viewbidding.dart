import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiddingItem {
  final String id;
  final String productName;
  final String productImage;
  final String productDetails;
  final int startingPrice;
  final int highestBid;
  final int totalBids;
  final String status;
  final String? highestBidder;
  final DateTime? biddingEnds;

  BiddingItem({
    required this.id,
    required this.productName,
    required this.productImage,
    required this.productDetails,
    required this.category,
    required this.startingPrice,
    required this.highestBid,
    required this.totalBids,
    required this.status,
    this.highestBidder,
    this.biddingEnds,
    this.isSealed = false,
    this.winnerSelected = false,
  });

  final String category;

  final bool isSealed;
  final bool winnerSelected;
}

class UserBiddingHistory {
  final String id;
  final String productName;
  final String productImage;
  final int bidAmount;
  final String status;
  final DateTime bidTime;
  final String merchantName;

  UserBiddingHistory({
    required this.id,
    required this.productName,
    required this.productImage,
    required this.bidAmount,
    required this.status,
    required this.bidTime,
    required this.merchantName,
  });
}

class Biddings extends StatefulWidget {
  const Biddings({super.key});

  @override
  State<Biddings> createState() => _BiddingsState();
}

class _BiddingsState extends State<Biddings> {
  final Dio _dio = Dio();
  final List<BiddingItem> _activeBiddings = [];
  final List<UserBiddingHistory> _biddingHistory = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  bool _isHistoryLoading = false; // Separate loading state for history tab

  @override
  void initState() {
    super.initState();
    _loadActiveBiddings();
    // Don't load history initially, wait for tab switch
  }

  // Load active biddings
  Future<void> _loadActiveBiddings() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final response = await _dio.get('$baseUrl/bidding/active-products/');
      print(response.data);

      if (response.data['status'] == 'success') {
        setState(() {
          _activeBiddings.clear();
          for (var item in response.data['data']) {
            _activeBiddings.add(
              BiddingItem(
                id: item['id'].toString(),
                productName: item['name'] ?? 'Unknown Product',
                productImage: '$baseUrl${item['image']}',
                productDetails:
                    item['productdetails'] ?? 'No details available',
                category: item['category'] ?? 'Uncategorized',
                startingPrice: item['price'] ?? 0,
                highestBid: item['highest_bid'] ?? item['price'] ?? 0,
                totalBids: item['total_bids'] ?? 0,
                status: 'Active',
                highestBidder: item['highest_bidder'],
                biddingEnds: item['bidding_ends'] != null
                    ? DateTime.parse(item['bidding_ends'])
                    : null,
                isSealed: item['is_sealed'] ?? false,
                winnerSelected: item['winner_selected'] ?? false,
              ),
            );
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading active biddings: $e');
      _showErrorSnackBar('Failed to load active biddings');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Load user's bidding history using login_id
  Future<void> _loadBiddingHistory() async {
    try {
      setState(() {
        _isHistoryLoading = true;
      });

      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      print('Retrieved login_id from shared preferences: $loginId');

      if (loginId == null) {
        _showErrorSnackBar('User not logged in');
        setState(() {
          _isHistoryLoading = false;
        });
        return;
      }

      final response = await _dio.get(
        '$baseUrl/bidding/user-history/',
        queryParameters: {'login_id': loginId},
      );

      print('API Response: ${response.data}');

      if (response.data['status'] == 'success') {
        setState(() {
          _biddingHistory.clear();
          for (var item in response.data['data']) {
            _biddingHistory.add(
              UserBiddingHistory(
                id: item['id'].toString(),
                productName: item['product']['name'] ?? 'Unknown Product',
                productImage: item['product']['image'] ?? '',
                bidAmount: item['price'] ?? 0,
                status: item['status'] ?? 'Pending',
                bidTime: DateTime.parse(item['dateandtime']),
                merchantName: item['merchant_name'] ?? 'Unknown Merchant',
              ),
            );
          }
          _isHistoryLoading = false;
        });
      } else {
        _showErrorSnackBar(
          response.data['message'] ?? 'Failed to load bidding history',
        );
        setState(() {
          _isHistoryLoading = false;
        });
      }
    } catch (e) {
      print('Error loading bidding history: $e');
      _showErrorSnackBar('Failed to load bidding history: ${e.toString()}');
      setState(() {
        _isHistoryLoading = false;
      });
    }
  }

  // Place a bid
  Future<void> _placeBid(String productId, int bidAmount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      print(
        'Placing bid - login_id: $loginId, product_id: $productId, bid_amount: $bidAmount',
      );

      final response = await _dio.post(
        '$baseUrl/bidding/place-bid/',
        data: {'login_id': loginId, 'PRODUCTID': productId, 'price': bidAmount},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      print('Bid response: ${response.data}');

      if (response.data['status'] == 'success') {
        _showSuccessSnackBar('Bid placed successfully!');
        // Refresh both lists
        await _loadActiveBiddings();
        // If we're on the history tab, refresh that too
        if (_currentIndex == 1) {
          await _loadBiddingHistory();
        }
      } else {
        _showErrorSnackBar(response.data['message'] ?? 'Failed to place bid');
      }
    } catch (e) {
      print('Error placing bid: $e');
      _showErrorSnackBar('Failed to place bid: ${e.toString()}');
    }
  }

  // Handle tab change
  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Load data when switching to history tab
    if (index == 1 && _biddingHistory.isEmpty) {
      _loadBiddingHistory();
    }
  }

  void _showBidDialog(BiddingItem item) {
    final TextEditingController bidController = TextEditingController(
      text: (item.isSealed && (item.winnerSelected == false))
          ? ''
          : (item.highestBid + 100).toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        title: Text(
          'Place Bid',
          style: TextStyle(
            color: const Color.fromARGB(255, 238, 230, 208),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.productName,
              style: TextStyle(
                color: const Color.fromARGB(255, 238, 230, 208),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.isSealed && !item.winnerSelected
                  ? 'Current Highest: Sealed'
                  : 'Current Highest: ₹${item.highestBid}',
              style: TextStyle(
                color: const Color.fromARGB(255, 187, 147, 45),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: bidController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Your Bid Amount',
                labelStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 187, 147, 45),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 187, 147, 45),
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 187, 147, 45),
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              final bidAmount = int.tryParse(bidController.text);
              if (bidAmount != null) {
                // If sealed, we only check if it's greater than starting price (or just valid positive number)
                // If not sealed, we check against highest bid
                bool isValidBid = false;
                if (item.isSealed && !item.winnerSelected) {
                  isValidBid = bidAmount > item.startingPrice;
                } else {
                  isValidBid = bidAmount > item.highestBid;
                }

                if (isValidBid) {
                  Navigator.pop(context);
                  _placeBid(item.id, bidAmount);
                } else {
                  _showErrorSnackBar(
                    item.isSealed && !item.winnerSelected
                        ? 'Bid must be higher than starting price'
                        : 'Bid must be higher than current highest bid',
                  );
                }
              }
            },
            child: const Text('Place Bid'),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.green, content: Text(message)),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      body: Column(
        children: [
          const SizedBox(height: 60),
          Center(
            child: Text(
              'BIDDINGS',
              style: TextStyle(
                color: const Color.fromARGB(255, 238, 230, 208),
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Tabs
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF121212),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                _buildTab(0, 'Active Biddings', Icons.gavel),
                _buildTab(1, 'My Bids', Icons.history),
              ],
            ),
          ),
          Expanded(
            child: _currentIndex == 0
                ? _buildActiveBiddings()
                : _buildBiddingHistory(),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title, IconData icon) {
    return Expanded(
      child: InkWell(
        onTap: () => _onTabChanged(index), // Use the new tab change handler
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: _currentIndex == index
                ? const Color.fromARGB(255, 187, 147, 45).withOpacity(0.2)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: _currentIndex == index
                    ? const Color.fromARGB(255, 187, 147, 45)
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: _currentIndex == index
                    ? const Color.fromARGB(255, 187, 147, 45)
                    : const Color.fromARGB(255, 238, 230, 208).withOpacity(0.6),
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  color: _currentIndex == index
                      ? const Color.fromARGB(255, 238, 230, 208)
                      : const Color.fromARGB(
                          255,
                          238,
                          230,
                          208,
                        ).withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: _currentIndex == index
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveBiddings() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            Color.fromARGB(255, 187, 147, 45),
          ),
        ),
      );
    }

    return _activeBiddings.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.gavel_outlined,
                  color: const Color.fromARGB(255, 187, 147, 45),
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Active Biddings',
                  style: TextStyle(
                    color: const Color.fromARGB(255, 238, 230, 208),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check back later for new bidding opportunities',
                  style: TextStyle(
                    color: const Color.fromARGB(180, 238, 230, 208),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        : RefreshIndicator(
            backgroundColor: const Color(0xFF121212),
            color: const Color.fromARGB(255, 187, 147, 45),
            onRefresh: _loadActiveBiddings,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _activeBiddings.length,
              itemBuilder: (context, index) {
                return _buildBiddingItem(_activeBiddings[index]);
              },
            ),
          );
  }

  Widget _buildBiddingItem(BiddingItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(15),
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
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[800],
                    image: item.productImage.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(item.productImage),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: item.productImage.isEmpty
                      ? Icon(Icons.image_outlined, color: Colors.grey[400])
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.productName,
                              style: const TextStyle(
                                color: Color.fromARGB(255, 238, 230, 208),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(
                                255,
                                187,
                                147,
                                45,
                              ).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color.fromARGB(255, 187, 147, 45),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              item.category.toUpperCase(),
                              style: const TextStyle(
                                color: Color.fromARGB(255, 187, 147, 45),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.productDetails,
                        style: const TextStyle(
                          color: Color.fromARGB(180, 238, 230, 208),
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildBidInfo('Starting Price', '₹${item.startingPrice}'),
                _buildBidInfo(
                  'Highest Bid',
                  (item.isSealed && !item.winnerSelected)
                      ? 'Sealed'
                      : '₹${item.highestBid}',
                ),
                _buildBidInfo('Total Bids', item.totalBids.toString()),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _showBidDialog(item),
                child: const Text(
                  'Place Bid',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBidInfo(String label, String value) {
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

  Widget _buildBiddingHistory() {
    // Show loading indicator only for history tab
    if (_isHistoryLoading && _biddingHistory.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            Color.fromARGB(255, 187, 147, 45),
          ),
        ),
      );
    }

    return _biddingHistory.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history_outlined,
                  color: const Color.fromARGB(255, 187, 147, 45),
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Bidding History',
                  style: TextStyle(
                    color: const Color.fromARGB(255, 238, 230, 208),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your bidding history will appear here',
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
                  onPressed: _loadBiddingHistory,
                  child: const Text('Refresh History'),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            backgroundColor: const Color(0xFF121212),
            color: const Color.fromARGB(255, 187, 147, 45),
            onRefresh: _loadBiddingHistory,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _biddingHistory.length,
              itemBuilder: (context, index) {
                return _buildHistoryItem(_biddingHistory[index]);
              },
            ),
          );
  }

  Widget _buildHistoryItem(UserBiddingHistory item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromARGB(255, 187, 147, 45),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[800],
                image: item.productImage.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage('$baseUrl${item.productImage}'),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: item.productImage.isEmpty
                  ? Icon(Icons.image_outlined, color: Colors.grey[400])
                  : null,
            ),
            const SizedBox(width: 16),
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
                  const SizedBox(height: 4),
                  Text(
                    'Merchant: ${item.merchantName}',
                    style: const TextStyle(
                      color: Color.fromARGB(180, 238, 230, 208),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bid: ₹${item.bidAmount}',
                    style: const TextStyle(
                      color: Color.fromARGB(255, 187, 147, 45),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(item.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getStatusColor(item.status)),
                  ),
                  child: Text(
                    item.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(item.status),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(item.bidTime),
                  style: const TextStyle(
                    color: Color.fromARGB(180, 238, 230, 208),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'active':
        return Colors.orange;
      case 'won':
        return Colors.green;
      case 'lost':
        return Colors.red;
      default:
        return const Color.fromARGB(255, 187, 147, 45);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
