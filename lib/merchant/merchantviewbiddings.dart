// import 'dart:async';

// import 'package:biddingplatform/user/registration.dart';
// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class Bid {
//   final String id;
//   final String userId;
//   final String productId;
//   final String price;
//   final String status;
//   final DateTime dateTime;
//   final String userName;
//   final String userEmail;
//   final String userPhone;
//   final String productName;
//   final String productImage;
//   final String productDetails;
//   final String merchantName;

//   Bid({
//     required this.id,
//     required this.userId,
//     required this.productId,
//     required this.price,
//     required this.status,
//     required this.dateTime,
//     required this.userName,
//     required this.userEmail,
//     required this.userPhone,
//     required this.productName,
//     required this.productImage,
//     required this.productDetails,
//     required this.merchantName,
//   });
// }

// class ViewBidsPage extends StatefulWidget {
//   final String? productId; // If null, shows all merchant bids

//   const ViewBidsPage({super.key, this.productId});

//   @override
//   State<ViewBidsPage> createState() => _ViewBidsPageState();
// }

// class _ViewBidsPageState extends State<ViewBidsPage> {
//   final List<Bid> _bids = [];
//   final Dio _dio = Dio();
//   bool _isLoading = true;
//   Timer? _timer;


//   @override
//   void initState() {
//     super.initState();
//     _loadBids();
//     // Set up periodic refresh every 5 seconds
//     _timer = Timer.periodic(const Duration(seconds: 5), (Timer t) {
//       _loadBids();
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   // Load bids from API
//   Future<void> _loadBids() async {
//     try {
//       String url;
//       if (widget.productId != null) {
//         url = '$baseUrl/bids/product/${widget.productId}/';
//       } else {
//         final prefs = await SharedPreferences.getInstance();
//         final loginId = prefs.getInt('login_id');
//         url = '$baseUrl/bids/merchant/?login_id=$loginId';
//       }

//       final response = await _dio.get(url);

//       if (response.data['status'] == 'success') {
//         setState(() {
//           _bids.clear();
//           for (var bidData in response.data['data']) {
//             _bids.add(Bid(
//               id: bidData['id'].toString(),
//               userId: bidData['USERID'].toString(),
//               productId: bidData['PRODUCTID'].toString(),
//               price: bidData['price'].toString(),
//               status: bidData['status'] ?? 'Active',
//               dateTime: DateTime.parse(bidData['dateandtime']),
//               userName: bidData['user_name'] ?? 'Unknown User',
//               userEmail: bidData['user_email'] ?? '',
//               userPhone: bidData['user_phone']?.toString() ?? '',
//               productName: bidData['product_name'] ?? 'Unknown Product',
//               productImage: bidData['product_image'] ?? '',
//               productDetails: bidData['product_details'] ?? '',
//               merchantName: bidData['merchant_name'] ?? '',
//             ));
//           }
//         });
//       }
//     } catch (e) {
//       print('Error loading bids: $e');
//       if (_isLoading) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to load bids: $e')),
//         );
//       }
//     } finally {
//       if (_isLoading) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Update bid status
//   Future<void> _updateBidStatus(String bidId, String status) async {
//     try {
//       final response = await _dio.put(
//         '$baseUrl/bids/$bidId/status/',
//         data: {'status': status},
//       );

//       if (response.data['status'] == 'success') {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             backgroundColor: Colors.green,
//             content: Text('Bid $status successfully!'),
//           ),
//         );
//         await _loadBids(); // Refresh bids
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.red,
//           content: Text('Failed to update bid: $e'),
//         ),
//       );
//     }
//   }

//   Widget _buildBidCard(Bid bid) {
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//       elevation: 4,
//       color: const Color(0xFF1E1E1E),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Product Info
//             Row(
//               children: [
//                 Container(
//                   width: 60,
//                   height: 60,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(8),
//                     color: Colors.grey[800],
//                   ),
//                   child: bid.productImage.isNotEmpty
//                       ? ClipRRect(
//                           borderRadius: BorderRadius.circular(8),
//                           child: Image.network(
//                             '$baseUrl${bid.productImage}',
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) {
//                               return const Icon(Icons.image, color: Colors.grey);
//                             },
//                           ),
//                         )
//                       : const Icon(Icons.shopping_bag, color: Colors.grey),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         bid.productName,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Text(
//                         bid.productDetails,
//                         style: const TextStyle(
//                           color: Colors.grey,
//                           fontSize: 12,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
            
//             // Bidder Info
//             Row(
//               children: [
//                 const Icon(Icons.person, color: Colors.blue, size: 16),
//                 const SizedBox(width: 8),
//                 Text(
//                   bid.userName,
//                   style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//                 ),
//                 const Spacer(),
//                 const Icon(Icons.phone, color: Colors.green, size: 16),
//                 const SizedBox(width: 4),
//                 Text(
//                   bid.userPhone.isNotEmpty ? bid.userPhone : 'N/A',
//                   style: const TextStyle(color: Colors.white),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
            
//             // Bid Details
//             Row(
//               children: [
//                 const Icon(Icons.attach_money, color: Colors.amber, size: 16),
//                 const SizedBox(width: 8),
//                 Text(
//                   '₹${bid.price}',
//                   style: const TextStyle(
//                     color: Colors.amber,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const Spacer(),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: _getStatusColor(bid.status),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     bid.status,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 12,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
            
//             // Date and Time
//             Row(
//               children: [
//                 const Icon(Icons.access_time, color: Colors.grey, size: 14),
//                 const SizedBox(width: 4),
//                 Text(
//                   _formatDateTime(bid.dateTime),
//                   style: const TextStyle(color: Colors.grey, fontSize: 12),
//                 ),
//               ],
//             ),
            
//             // Action Buttons (for merchant)
//             if (widget.productId == null) ...[
//               const SizedBox(height: 12),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   ElevatedButton.icon(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       foregroundColor: Colors.white,
//                     ),
//                     icon: const Icon(Icons.check, size: 16),
//                     label: const Text('Accept'),
//                     onPressed: () {
//                       _showConfirmationDialog(bid.id, 'Accept');
//                     },
//                   ),
//                   ElevatedButton.icon(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       foregroundColor: Colors.white,
//                     ),
//                     icon: const Icon(Icons.close, size: 16),
//                     label: const Text('Reject'),
//                     onPressed: () {
//                       _showConfirmationDialog(bid.id, 'Reject');
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   void _showConfirmationDialog(String bidId, String action) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: const Color(0xFF121212),
//         title: Text(
//           'Confirm $action',
//           style: const TextStyle(color: Colors.white),
//         ),
//         content: Text(
//           'Are you sure you want to $action this bid?',
//           style: const TextStyle(color: Colors.grey),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: action == 'Accept' ? Colors.green : Colors.red,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//               _updateBidStatus(bidId, '${action}ed');
//             },
//             child: Text(action, style: const TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'accepted':
//         return Colors.green;
//       case 'rejected':
//         return Colors.red;
//       case 'active':
//         return Colors.blue;
//       default:
//         return Colors.grey;
//     }
//   }

//   String _formatDateTime(DateTime dateTime) {
//     return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(172, 47, 45, 45),
//       appBar: AppBar(
//         backgroundColor: const Color.fromARGB(255, 117, 98, 35),
//         title: Text(
//           widget.productId != null ? 'Product Bids' : 'All Bids',
//           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh, color: Colors.white),
//             onPressed: _loadBids,
//             tooltip: 'Refresh',
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _bids.isEmpty
//               ? const Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.gavel, size: 64, color: Colors.grey),
//                       SizedBox(height: 16),
//                       Text(
//                         'No Bids Yet',
//                         style: TextStyle(color: Colors.grey, fontSize: 18),
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         'Bids will appear here when users place them',
//                         style: TextStyle(color: Colors.grey),
//                         textAlign: TextAlign.center,
//                       ),
//                     ],
//                   ),
//                 )
//               : Column(
//                   children: [
//                     // Summary Card
//                     if (widget.productId != null)
//                       Card(
//                         margin: const EdgeInsets.all(16),
//                         color: const Color(0xFF2D2D2D),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               _buildSummaryItem('Total Bids', _bids.length.toString()),
//                               _buildSummaryItem('Highest Bid', 
//                                 '₹${_bids.isNotEmpty ? _bids.map((b) => int.parse(b.price)).reduce((a, b) => a > b ? a : b) : 0}'),
//                             ],
//                           ),
//                         ),
//                       ),
                    
//                     // Bids List
//                     Expanded(
//                       child: RefreshIndicator(
//                         onRefresh: _loadBids,
//                         child: ListView.builder(
//                           itemCount: _bids.length,
//                           itemBuilder: (context, index) {
//                             return _buildBidCard(_bids[index]);
//                           },
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//     );
//   }

//   Widget _buildSummaryItem(String title, String value) {
//     return Column(
//       children: [
//         Text(
//           title,
//           style: const TextStyle(color: Colors.grey, fontSize: 14),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             color: Colors.amber,
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'dart:async';

import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Bid {
  final String id;
  final String userId;
  final String productId;
  final String price;
  final String status;
  final DateTime dateTime;
  final String userName;
  final String userEmail;
  final String userPhone;
  final String productName;
  final String productImage;
  final String productDetails;
  final String merchantName;
  final bool isWinner;

  Bid({
    required this.id,
    required this.userId,
    required this.productId,
    required this.price,
    required this.status,
    required this.dateTime,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.productName,
    required this.productImage,
    required this.productDetails,
    required this.merchantName,
    required this.isWinner,
  });
}

class ViewBidsPage extends StatefulWidget {
  final String? productId; // If null, shows all merchant bids

  const ViewBidsPage({super.key, this.productId});

  @override
  State<ViewBidsPage> createState() => _ViewBidsPageState();
}

class _ViewBidsPageState extends State<ViewBidsPage> {
  final List<Bid> _bids = [];
  final Dio _dio = Dio();
  bool _isLoading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadBids();
    // Set up periodic refresh every 5 seconds
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer t) {
      _loadBids();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Load bids from API
  Future<void> _loadBids() async {
    try {
      String url;
      if (widget.productId != null) {
        url = '$baseUrl/products/${widget.productId}/bids/';
      } else {
        final prefs = await SharedPreferences.getInstance();
        final loginId = prefs.getInt('login_id');
        url = '$baseUrl/bids/merchant/?login_id=$loginId';
      }

      final response = await _dio.get(url);

      if (response.data['status'] == 'success') {
        setState(() {
          _bids.clear();
          for (var bidData in response.data['data']) {
            _bids.add(Bid(
              id: bidData['id'].toString(),
              userId: bidData['USERID'].toString(),
              productId: bidData['PRODUCTID'].toString(),
              price: bidData['price'].toString(),
              status: bidData['status'] ?? 'Active',
              dateTime: DateTime.parse(bidData['dateandtime']),
              userName: bidData['user_name'] ?? 'Unknown User',
              userEmail: bidData['user_email'] ?? '',
              userPhone: bidData['user_phone']?.toString() ?? '',
              productName: bidData['product_name'] ?? 'Unknown Product',
              productImage: bidData['product_image'] ?? '',
              productDetails: bidData['product_details'] ?? '',
              merchantName: bidData['merchant_name'] ?? '',
              isWinner: bidData['is_winner'] ?? false,
            ));
          }
        });
      }
    } catch (e) {
      print('Error loading bids: $e');
      if (_isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load bids: $e')),
        );
      }
    } finally {
      if (_isLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Update bid status
  Future<void> _updateBidStatus(String bidId, String status) async {
    try {
      final response = await _dio.put(
        '$baseUrl/bids/$bidId/status/',
        data: {'status': status},
      );

      if (response.data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('Bid $status successfully!'),
          ),
        );
        await _loadBids(); // Refresh bids
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to update bid: $e'),
        ),
      );
    }
  }

  // Select winner
  Future<void> _selectWinner(String bidId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.post(
        '$baseUrl/products/${widget.productId}/select-winner/',
        data: {
          'bid_id': bidId,
          'login_id': loginId,
        },
      );

      if (response.data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('Winner selected successfully!'),
          ),
        );
        await _loadBids(); // Refresh bids
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to select winner: $e'),
        ),
      );
    }
  }

  Widget _buildBidCard(Bid bid) {
    bool isWon = bid.status.toLowerCase() == 'won' || bid.isWinner;
    bool isAccepted = bid.status.toLowerCase() == 'accepted';
    bool isRejected = bid.status.toLowerCase() == 'rejected';
    bool isActive = bid.status.toLowerCase() == 'active';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 4,
      color: const Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Info
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[800],
                  ),
                  child: bid.productImage.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            '$baseUrl${bid.productImage}',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image, color: Colors.grey);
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
                        bid.productName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        bid.productDetails,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Winner badge
                if (isWon)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.yellow[700],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.emoji_events, size: 12, color: Colors.black),
                        SizedBox(width: 4),
                        Text(
                          'WINNER',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Bidder Info
            Row(
              children: [
                const Icon(Icons.person, color: Colors.blue, size: 16),
                const SizedBox(width: 8),
                Text(
                  bid.userName,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                const Icon(Icons.phone, color: Colors.green, size: 16),
                const SizedBox(width: 4),
                Text(
                  bid.userPhone.isNotEmpty ? bid.userPhone : 'N/A',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Bid Details
            Row(
              children: [
                const Icon(Icons.attach_money, color: Colors.amber, size: 16),
                const SizedBox(width: 8),
                Text(
                  '₹${bid.price}',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(bid.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    bid.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Date and Time
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.grey, size: 14),
                const SizedBox(width: 4),
                Text(
                  _formatDateTime(bid.dateTime),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            
            // Action Buttons (for merchant) - Only show for active bids that are not won
            if (widget.productId == null && isActive && !isWon) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Accept'),
                    onPressed: () {
                      _showConfirmationDialog(bid.id, 'Accept');
                    },
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Reject'),
                    onPressed: () {
                      _showConfirmationDialog(bid.id, 'Reject');
                    },
                  ),
                ],
              ),
            ],

            // Select Winner Button (for specific product page) - Only show for active bids that are not won
            if (widget.productId != null && isActive && !isWon) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow[700],
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.emoji_events, size: 16),
                  label: const Text('Select as Winner'),
                  onPressed: () {
                    _showWinnerConfirmationDialog(bid.id, bid.userName);
                  },
                ),
              ),
            ],

            // Won Status Message
            if (isWon) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emoji_events, color: Colors.yellow[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'This bid has been selected as the winner',
                      style: TextStyle(
                        color: Colors.yellow[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showConfirmationDialog(String bidId, String action) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        title: Text(
          'Confirm $action',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to $action this bid?',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: action == 'Accept' ? Colors.green : Colors.red,
            ),
            onPressed: () {
              Navigator.pop(context);
              _updateBidStatus(bidId, '${action}ed');
            },
            child: Text(action, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showWinnerConfirmationDialog(String bidId, String userName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        title: const Text(
          'Select Winner',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to select $userName as the winner? This action cannot be undone.',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellow[700],
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(context);
              _selectWinner(bidId);
            },
            child: const Text('Select Winner', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'won':
        return Colors.yellow[700]!;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'active':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 117, 98, 35),
        title: Text(
          widget.productId != null ? 'Product Bids' : 'All Bids',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadBids,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bids.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.gavel, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No Bids Yet',
                        style: TextStyle(color: Colors.grey, fontSize: 18),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Bids will appear here when users place them',
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Summary Card
                    if (widget.productId != null)
                      Card(
                        margin: const EdgeInsets.all(16),
                        color: const Color(0xFF2D2D2D),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSummaryItem('Total Bids', _bids.length.toString()),
                              _buildSummaryItem('Highest Bid', 
                                '₹${_bids.isNotEmpty ? _bids.map((b) => int.parse(b.price)).reduce((a, b) => a > b ? a : b) : 0}'),
                              _buildSummaryItem('Winners', 
                                _bids.where((b) => b.isWinner || b.status.toLowerCase() == 'won').length.toString()),
                            ],
                          ),
                        ),
                      ),
                    
                    // Bids List
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadBids,
                        child: ListView.builder(
                          itemCount: _bids.length,
                          itemBuilder: (context, index) {
                            return _buildBidCard(_bids[index]);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildSummaryItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.amber,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}