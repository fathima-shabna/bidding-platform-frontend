// import 'dart:io';
// import 'package:biddingplatform/user/registration.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class MerchantManageProducts extends StatefulWidget {
//   const MerchantManageProducts({super.key});

//   @override
//   State<MerchantManageProducts> createState() => _MerchantManageProductsState();
// }

// class Product {
//   final String id;
//   final String name;
//   final String category;
//   final String description;
//   final String startingPrice;
//   final String status;
//   File? image;
//   String? imageUrl;
//   final DateTime? biddingEndDate;
//   final bool isActive;
//   final int extendedCount;
//   final String biddingStatus;
//   final int? highestBid;
// //   final int totalBids;
//   final bool? winnerSelected; // New field to track if winner is selected

//   Product({
//     required this.id,
//     required this.name,
//     required this.category,
//     required this.description,
//     required this.startingPrice,
//     required this.status,
//     this.image,
//     this.imageUrl,
//     this.biddingEndDate,
//     required this.isActive,
//     required this.extendedCount,
//     required this.biddingStatus,
//     this.highestBid,
//     this.totalBids = 0,
//     this.winnerSelected = false, // Default to false
//   });
// }

// class _MerchantManageProductsState extends State<MerchantManageProducts> {
//   final List<Product> _products = [];
//   final Dio _dio = Dio();
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadProducts();
//   }

//   // Load products from API
//   // Load products from API
//   Future<void> _loadProducts() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final loginId = prefs.getInt('login_id');

//       final response = await _dio.get(
//         '$baseUrl/products/merchant/',
//         queryParameters: {'login_id': loginId},
//       );

//       if (response.data['status'] == 'success') {
//         setState(() {
//           _products.clear();
//           for (var productData in response.data['data']) {
//             _products.add(Product(
//               id: productData['id'].toString(),
//               name: productData['name'] ?? '',
//               category: productData['category'] ?? 'Uncategorized',
//               description: productData['productdetails'] ?? '',
//               startingPrice: productData['price']?.toString() ?? '0',
//               status: productData['status'] ?? 'Pending',
//               imageUrl: productData['image'],
//               biddingEndDate: productData['bidding_end_date'] != null
//                   ? DateTime.parse(productData['bidding_end_date'])
//                   : null,
//               isActive: productData['is_active'] ?? true,
//               extendedCount: productData['extended_count'] ?? 0,
//               biddingStatus: productData['bidding_status'] ?? 'Active',
//               highestBid: productData['highest_bid'],
// //               totalBids: productData['total_bids'] ?? 0,
//               winnerSelected: productData['winner_selected'] ?? false, // Add this field
//             ));
//           }
//         });
//       }
//     } catch (e) {
//       print('Error loading products: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to load products: $e')),
//       );
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _addProduct({
//     required String name,
//     required String category,
//     required String description,
//     required String price,
//     required int biddingDays,
//     required File? image,
//   }) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final loginId = prefs.getInt('login_id');

//       // First get merchant ID from login ID
//       final merchantResponse = await _dio.get(
//         '$baseUrl/profile/merchant/',
//         queryParameters: {'login_id': loginId},
//       );

//       if (merchantResponse.data['status'] != 'success') {
//         throw Exception('Failed to get merchant information');
//       }

//       final merchantId = merchantResponse.data['data']['id'];

//       FormData formData = FormData.fromMap({
//         'name': name,
//         'category': category,
//         'productdetails': description,
//         'price': int.parse(price),
//         'bidding_duration_days': biddingDays,
//         'MERCHANTID': merchantId,
//         if (image != null)
//           'image': await MultipartFile.fromFile(image.path, filename: 'product_${DateTime.now().millisecondsSinceEpoch}.jpg'),
//       });

//       final response = await _dio.post(
//         '$baseUrl/products/',
//         data: formData,
//       );

//       if (response.data['status'] == 'success') {
//         await _loadProducts(); // Reload products list
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             backgroundColor: Colors.green,
//             content: Text('Product added successfully!'),
//           ),
//         );
//       }
//     } catch (e) {
//       print('Error adding product: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.red,
//           content: Text('Failed to add product: ${e.toString()}'),
//         ),
//       );
//     }
//   }

//   // Delete product
//   Future<void> _deleteProduct(String productId) async {
//     try {
//       final response = await _dio.delete(
//         '$baseUrl/products/$productId/',
//       );

//       if (response.data['status'] == 'success') {
//         setState(() {
//           _products.removeWhere((product) => product.id == productId);
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             backgroundColor: Colors.green,
//             content: Text('Product deleted successfully!'),
//           ),
//         );
//       }
//     } catch (e) {
//       print('Error deleting product: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.red,
//           content: Text('Failed to delete product: ${e.toString()}'),
//         ),
//       );
//     }
//   }

//   // Extend bidding duration
//   Future<void> _extendBidding(String productId, int days) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final loginId = prefs.getInt('login_id');

//       final response = await _dio.post(
//         '$baseUrl/products/$productId/extend-bidding/',
//         data: {
//           'extension_days': days,
//           'login_id': loginId,
//         },
//       );

//       if (response.data['status'] == 'success') {
//         await _loadProducts();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             backgroundColor: Colors.green,
//             content: Text('Bidding extended by $days days!'),
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.red,
//           content: Text('Failed to extend bidding: ${e.toString()}'),
//         ),
//       );
//     }
//   }

//   // Select winner manually
//   Future<void> _selectWinner(String productId, String bidId) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final loginId = prefs.getInt('login_id');

//       final response = await _dio.post(
//         '$baseUrl/products/$productId/select-winner/',
//         data: {
//           'bid_id': bidId,
//           'login_id': loginId,
//         },
//       );

//       if (response.data['status'] == 'success') {
//         await _loadProducts();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             backgroundColor: Colors.green,
//             content: Text('Winner selected successfully!'),
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.red,
//           content: Text('Failed to select winner: ${e.toString()}'),
//         ),
//       );
//     }
//   }

//   // Auto-select highest bidder as winner
//   Future<void> _autoSelectWinner(String productId) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final loginId = prefs.getInt('login_id');

//       final response = await _dio.post(
//         '$baseUrl/products/$productId/auto-select-winner/',
//         data: {'login_id': loginId},
//       );

//       if (response.data['status'] == 'success') {
//         await _loadProducts();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             backgroundColor: Colors.green,
//             content: Text('Winner selected automatically!'),
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.red,
//           content: Text('Failed to select winner: ${e.toString()}'),
//         ),
//       );
//     }
//   }

//   void _showAddProductDialog() {
//     final nameController = TextEditingController();
//     final descriptionController = TextEditingController();
//     final priceController = TextEditingController();
//     final biddingDaysController = TextEditingController(text: '7');
//     String selectedCategory = 'antique pieces';
//     File? productImage;

//     final categories = [
//       'antique pieces',
//       'paintings',
//       'luxury products',
//       'electronic products'
//     ];

//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setDialogState) => AlertDialog(
//           backgroundColor: const Color(0xFF121212),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//             side: const BorderSide(
//               color: Color.fromARGB(255, 187, 147, 45),
//               width: 1.2,
//             ),
//           ),
//           title: const Text(
//             'Add New Product',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Color.fromARGB(255, 238, 230, 208),
//               fontWeight: FontWeight.bold,
//               fontSize: 20,
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 InkWell(
//                   onTap: () async {
//                     final picked = await ImagePicker().pickImage(
//                       source: ImageSource.gallery,
//                     );
//                     if (picked != null) {
//                       setDialogState(() {
//                         productImage = File(picked.path);
//                       });
//                     }
//                   },
//                   child: Container(
//                     width: 120,
//                     height: 120,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF1E1E1E),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color: const Color.fromARGB(255, 187, 147, 45),
//                       ),
//                     ),
//                     child: productImage != null
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: Image.file(productImage!, fit: BoxFit.cover),
//                           )
//                         : const Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(
//                                 Icons.add_photo_alternate,
//                                 color: Color.fromARGB(255, 187, 147, 45),
//                                 size: 40,
//                               ),
//                               SizedBox(height: 8),
//                               Text(
//                                 'Add Photo',
//                                 style: TextStyle(
//                                   color: Color.fromARGB(255, 238, 230, 208),
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             ],
//                           ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 _buildDialogTextField('Product Name', nameController),
//                 const SizedBox(height: 12),
//                 // Category Dropdown
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1E1E1E),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.5),
//                     ),
//                   ),
//                   child: DropdownButtonHideUnderline(
//                     child: DropdownButton<String>(
//                       value: selectedCategory,
//                       dropdownColor: const Color(0xFF1E1E1E),
//                       isExpanded: true,
//                       icon: const Icon(Icons.arrow_drop_down, color: Color.fromARGB(255, 187, 147, 45)),
//                       items: categories.map((String category) {
//                         return DropdownMenuItem<String>(
//                           value: category,
//                           child: Text(
//                             category[0].toUpperCase() + category.substring(1),
//                             style: const TextStyle(color: Color.fromARGB(255, 238, 230, 208)),
//                           ),
//                         );
//                       }).toList(),
//                       onChanged: (String? newValue) {
//                         if (newValue != null) {
//                           setDialogState(() {
//                             selectedCategory = newValue;
//                           });
//                         }
//                       },
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 _buildDialogTextField('Description', descriptionController, maxLines: 3),
//                 const SizedBox(height: 12),
//                 _buildDialogTextField('Starting Price (₹)', priceController, keyboardType: TextInputType.number),
//                 const SizedBox(height: 12),
//                 _buildDialogTextField('Bidding Duration (Days)', biddingDaysController, keyboardType: TextInputType.number),
//               ],
//             ),
//           ),
//           actionsAlignment: MainAxisAlignment.spaceEvenly,
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text(
//                 'Cancel',
//                 style: TextStyle(
//                   color: Color.fromARGB(255, 187, 147, 45),
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color.fromARGB(255, 187, 147, 45),
//                 foregroundColor: Colors.black,
//               ),
//               onPressed: () {
//                 if (nameController.text.isNotEmpty &&
//                     priceController.text.isNotEmpty &&
//                     biddingDaysController.text.isNotEmpty) {
//                   _addProduct(
//                     name: nameController.text,
//                     category: selectedCategory,
//                     description: descriptionController.text,
//                     price: priceController.text,
//                     biddingDays: int.parse(biddingDaysController.text),
//                     image: productImage,
//                   );
//                   Navigator.pop(context);
//                 } else {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       backgroundColor: Colors.red,
//                       content: Text('Please fill all required fields'),
//                     ),
//                   );
//                 }
//               },
//               child: const Text(
//                 'Add',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showExtendBiddingDialog(Product product) {
//     final daysController = TextEditingController(text: '7');

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: const Color(0xFF121212),
//         title: const Text(
//           'Extend Bidding',
//           style: TextStyle(color: Colors.white),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Extend bidding for: ${product.name}',
//               style: const TextStyle(color: Colors.white70),
//             ),
//             const SizedBox(height: 16),
//             TextField(
//               controller: daysController,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(
//                 labelText: 'Number of days',
//                 labelStyle: TextStyle(color: Colors.white70),
//                 border: OutlineInputBorder(),
//               ),
//               style: const TextStyle(color: Colors.white),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color.fromARGB(255, 187, 147, 45),
//             ),
//             onPressed: () {
//               final days = int.tryParse(daysController.text);
//               if (days != null && days > 0) {
//                 Navigator.pop(context);
//                 _extendBidding(product.id, days);
//               }
//             },
//             child: const Text('Extend'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showBidsDialog(Product product) {
//     // Navigate to bids listing page for this product
//     // You can create a separate BidsListPage for this
//     _showBidsList(product);
//   }

//  void _showBidsList(Product product) async {
//     try {
//       final response = await _dio.get(
//         '$baseUrl/products/${product.id}/bids/',
//       );

//       if (response.data['status'] == 'success') {
//         final bids = response.data['data'];
//         final highestBid = response.data['highest_bid'];
//         final winnerSelected = response.data['winner_selected'] ?? false;

//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             backgroundColor: const Color(0xFF121212),
//             title: Text(
//               'Bids for ${product.name}',
//               style: const TextStyle(color: Colors.white),
//             ),
//             content: SizedBox(
//               width: double.maxFinite,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Winner status banner
//                   if (winnerSelected)
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(12),
//                       margin: const EdgeInsets.only(bottom: 16),
//                       decoration: BoxDecoration(
//                         color: Colors.green.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.green),
//                       ),
//                       child: Row(
//                         children: [
//                           Icon(Icons.emoji_events, color: Colors.yellow[700]),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               'Winner has already been selected for this product',
//                               style: TextStyle(
//                                 color: Colors.yellow[700],
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                   // Bids list
//                   Expanded(
//                     child: bids.isEmpty
//                         ? const Center(
//                             child: Text(
//                               'No bids yet for this product',
//                               style: TextStyle(color: Colors.white70),
//                             ),
//                           )
//                         : ListView.builder(
//                             shrinkWrap: true,
//                             itemCount: bids.length,
//                             itemBuilder: (context, index) {
//                               final bid = bids[index];
//                               return ListTile(
//                                 title: Text(
//                                   '${bid['user_name'] ?? 'Unknown User'} - ₹${bid['price']}',
//                                   style: const TextStyle(color: Colors.white),
//                                 ),
//                                 subtitle: Text(
//                                   'Date: ${_formatBidDate(bid['dateandtime'])}',
//                                   style: const TextStyle(color: Colors.white70),
//                                 ),
//                                 trailing: bid['is_winner'] == true
//                                     ? const Icon(Icons.emoji_events, color: Colors.yellow)
//                                     : (bid['id'] == highestBid?['id']
//                                         ? const Icon(Icons.arrow_upward, color: Colors.green)
//                                         : null),
//                                 onTap: winnerSelected
//                                     ? null // Disable tap if winner already selected
//                                     : () {
//                                         _showSelectWinnerConfirmation(product.id, bid['id'].toString(), bid['user_name'] ?? 'Unknown User');
//                                       },
//                               );
//                             },
//                           ),
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('Close', style: TextStyle(color: Colors.white70)),
//               ),
//               if (bids.isNotEmpty && !winnerSelected) // Only show if no winner selected
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                   ),
//                   onPressed: () {
//                     Navigator.pop(context);
//                     _autoSelectWinner(product.id);
//                   },
//                   child: const Text('Auto Select Highest Bidder'),
//                 ),
//             ],
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             backgroundColor: Colors.red,
//             content: Text(response.data['message'] ?? 'Failed to load bids'),
//           ),
//         );
//       }
//     } catch (e) {
//       print('Error loading bids: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           backgroundColor: Colors.red,
//           content: Text('Failed to load bids: ${e.toString()}'),
//         ),
//       );
//     }
//   }
// String _formatBidDate(String? dateString) {
//   if (dateString == null) return 'Unknown date';
//   try {
//     final date = DateTime.parse(dateString);
//     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
//   } catch (e) {
//     return 'Invalid date';
//   }
// }

//   void _showSelectWinnerConfirmation(String productId, String bidId, String userName) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: const Color(0xFF121212),
//         title: const Text(
//           'Select Winner',
//           style: TextStyle(color: Colors.white),
//         ),
//         content: Text(
//           'Are you sure you want to select $userName as the winner?',
//           style: const TextStyle(color: Colors.white70),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//             ),
//             onPressed: () {
//               Navigator.pop(context);
//               _selectWinner(productId, bidId);
//             },
//             child: const Text('Select Winner'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDialogTextField(
//     String label,
//     TextEditingController controller, {
//     int maxLines = 1,
//     TextInputType? keyboardType,
//   }) {
//     return TextField(
//       controller: controller,
//       maxLines: maxLines,
//       keyboardType: keyboardType,
//       style: const TextStyle(color: Colors.white),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.white70),
//         enabledBorder: const OutlineInputBorder(
//           borderSide: BorderSide(color: Color.fromARGB(255, 187, 147, 45)),
//         ),
//         focusedBorder: const OutlineInputBorder(
//           borderSide: BorderSide(color: Colors.white),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(172, 47, 45, 45),
//       body: Column(
//         children: [
//           const SizedBox(height: 60),
//           const Center(
//             child: Text(
//               'MANAGE PRODUCTS',
//               style: TextStyle(
//                 color: Color.fromARGB(255, 238, 230, 208),
//                 fontSize: 28,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           const SizedBox(height: 8),
//           const Text(
//             'Add and manage your bidding items',
//             style: TextStyle(
//               color: Color.fromARGB(180, 238, 230, 208),
//               fontSize: 14,
//             ),
//           ),
//           const SizedBox(height: 20),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: ElevatedButton.icon(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color.fromARGB(255, 187, 147, 45),
//                 foregroundColor: Colors.black,
//                 minimumSize: const Size(double.infinity, 50),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               icon: const Icon(Icons.add_circle_outline, size: 24),
//               label: const Text(
//                 'Add New Product',
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//               ),
//               onPressed: _showAddProductDialog,
//             ),
//           ),
//           const SizedBox(height: 20),
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _products.isEmpty
//                     ? const Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.inventory_2_outlined,
//                               color: Color.fromARGB(255, 187, 147, 45),
//                               size: 64,
//                             ),
//                             SizedBox(height: 16),
//                             Text(
//                               'No products yet',
//                               style: TextStyle(
//                                 color: Color.fromARGB(255, 238, 230, 208),
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             SizedBox(height: 8),
//                             Text(
//                               'Add your first product to start bidding',
//                               style: TextStyle(
//                                 color: Color.fromARGB(180, 238, 230, 208),
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     : ListView.builder(
//                         padding: const EdgeInsets.all(10),
//                         itemCount: _products.length,
//                         itemBuilder: (context, index) {
//                           final product = _products[index];
//                           return _buildProductCard(product);
//                         },
//                       ),
//           ),
//         ],
//       ),
//     );
//   }
//  Widget _buildProductCard(Product product) {
//     bool canSelectWinner = product.biddingStatus == 'Ended' &&
//                           product.isActive &&
//                           !(product.winnerSelected ?? false);

//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: const Color(0xFF121212),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(
//           color: const Color.fromARGB(158, 187, 147, 45),
//           width: 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: const Color.fromARGB(255, 162, 123, 46).withOpacity(.3),
//             blurRadius: 4,
//             offset: const Offset(2, 2),
//             spreadRadius: 1,
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1E1E1E),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(
//                       color: const Color.fromARGB(255, 187, 147, 45),
//                     ),
//                   ),
//                   child: product.image != null
//                       ? ClipRRect(
//                           borderRadius: BorderRadius.circular(10),
//                           child: Image.file(product.image!, fit: BoxFit.cover),
//                         )
//                       : product.imageUrl != null
//                           ? ClipRRect(
//                               borderRadius: BorderRadius.circular(10),
//                               child: Image.network(
//                                 '$baseUrl${product.imageUrl!}',
//                                 fit: BoxFit.cover,
//                                 errorBuilder: (context, error, stackTrace) {
//                                   return const Icon(
//                                     Icons.inventory_2,
//                                     color: Color.fromARGB(255, 187, 147, 45),
//                                     size: 40,
//                                   );
//                                 },
//                               ),
//                             )
//                           : const Icon(
//                               Icons.inventory_2,
//                               color: Color.fromARGB(255, 187, 147, 45),
//                               size: 40,
//                             ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               product.name,
//                               style: const TextStyle(
//                                 color: Color.fromARGB(255, 238, 230, 208),
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                             decoration: BoxDecoration(
//                               color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(4),
//                               border: Border.all(
//                                 color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.3),
//                               ),
//                             ),
//                             child: Text(
//                               product.category.toUpperCase(),
//                               style: const TextStyle(
//                                 color: Color.fromARGB(255, 187, 147, 45),
//                                 fontSize: 8,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         product.description,
//                         style: const TextStyle(
//                           color: Color.fromARGB(180, 238, 230, 208),
//                           fontSize: 12,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: _getStatusColor(product.biddingStatus).withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(color: _getStatusColor(product.biddingStatus)),
//                             ),
//                             child: Row(
//                               children: [
//                                 Text(
//                                   product.biddingStatus,
//                                   style: TextStyle(
//                                     color: _getStatusColor(product.biddingStatus),
//                                     fontSize: 10,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 if (product.winnerSelected == true) ...[
//                                   const SizedBox(width: 4),
//                                   Icon(Icons.emoji_events,
//                                       color: Colors.yellow[700],
//                                       size: 12),
//                                 ],
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: _getApprovalStatusColor(product.status).withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(color: _getApprovalStatusColor(product.status)),
//                             ),
//                             child: Text(
//                               product.status,
//                               style: TextStyle(
//                                 color: _getApprovalStatusColor(product.status),
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             '₹${product.startingPrice}',
//                             style: const TextStyle(
//                               color: Color.fromARGB(255, 187, 147, 45),
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 PopupMenuButton<String>(
//                   icon: const Icon(Icons.more_vert, color: Colors.white),
//                   color: const Color(0xFF121212),
//                   onSelected: (value) {
//                     _handleProductAction(value, product);
//                   },
//                   itemBuilder: (BuildContext context) {
//                     return [
//                       const PopupMenuItem<String>(
//                         value: 'view_bids',
//                         child: Row(
//                           children: [
//                             Icon(Icons.list, color: Colors.white),
//                             SizedBox(width: 8),
//                             Text('View Bids', style: TextStyle(color: Colors.white)),
//                           ],
//                         ),
//                       ),
//                       if (product.biddingStatus == 'Active' || product.biddingStatus == 'Ending Soon')
//                         const PopupMenuItem<String>(
//                           value: 'extend',
//                           child: Row(
//                             children: [
//                               Icon(Icons.timer, color: Colors.orange),
//                               SizedBox(width: 8),
//                               Text('Extend Bidding', style: TextStyle(color: Colors.orange)),
//                             ],
//                           ),
//                         ),
//                       if (canSelectWinner) // Only show if bidding ended and no winner selected
//                         const PopupMenuItem<String>(
//                           value: 'select_winner',
//                           child: Row(
//                             children: [
//                               Icon(Icons.emoji_events, color: Colors.green),
//                               SizedBox(width: 8),
//                               Text('Select Winner', style: TextStyle(color: Colors.green)),
//                             ],
//                           ),
//                         ),
//                       const PopupMenuItem<String>(
//                         value: 'delete',
//                         child: Row(
//                           children: [
//                             Icon(Icons.delete, color: Colors.red),
//                             SizedBox(width: 8),
//                             Text('Delete', style: TextStyle(color: Colors.red)),
//                           ],
//                         ),
//                       ),
//                     ];
//                   },
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             // Bidding information
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: const Color(0xFF1E1E1E),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       _buildInfoItem('Total Bids', product.totalBids.toString()),
//                       _buildInfoItem('Highest Bid', '₹${product.highestBid ?? product.startingPrice}'),
//                       if (product.biddingEndDate != null)
//                         _buildInfoItem(
//                           'Ends In',
//                           _getTimeRemaining(product.biddingEndDate!)
//                         ),
//                     ],
//                   ),
//                   if (product.biddingEndDate != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 8),
//                       child: Text(
//                         'Bidding ends: ${_formatDate(product.biddingEndDate!)}',
//                         style: const TextStyle(
//                           color: Colors.white70,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//                   if (product.extendedCount > 0)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 4),
//                       child: Text(
//                         'Extended ${product.extendedCount} time(s)',
//                         style: const TextStyle(
//                           color: Colors.orange,
//                           fontSize: 11,
//                         ),
//                       ),
//                     ),
//                   // Winner status
//                   if (product.winnerSelected == true)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 8),
//                       child: Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.green.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(6),
//                           border: Border.all(color: Colors.green),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(Icons.emoji_events, color: Colors.yellow[700], size: 16),
//                             const SizedBox(width: 8),
//                             Text(
//                               'Winner Selected',
//                               style: TextStyle(
//                                 color: Colors.yellow[700],
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoItem(String label, String value) {
//     return Column(
//       children: [
//         Text(
//           value,
//           style: const TextStyle(
//             color: Color.fromARGB(255, 187, 147, 45),
//             fontSize: 14,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         Text(
//           label,
//           style: const TextStyle(
//             color: Colors.white70,
//             fontSize: 10,
//           ),
//         ),
//       ],
//     );
//   }

//   void _handleProductAction(String action, Product product) {
//     switch (action) {
//       case 'view_bids':
//         _showBidsDialog(product);
//         break;
//       case 'extend':
//         _showExtendBiddingDialog(product);
//         break;
//       case 'select_winner':
//         _showBidsDialog(product); // This will show bids with winner selection option
//         break;
//       case 'delete':
//         _showDeleteConfirmation(product);
//         break;
//     }
//   }

//   void _showDeleteConfirmation(Product product) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: const Color(0xFF121212),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//           side: const BorderSide(
//             color: Color.fromARGB(255, 187, 147, 45),
//             width: 1.2,
//           ),
//         ),
//         title: const Text(
//           'Delete Product',
//           style: TextStyle(
//             color: Color.fromARGB(255, 238, 230, 208),
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         content: const Text(
//           'Are you sure you want to delete this product?',
//           style: TextStyle(color: Color.fromARGB(180, 238, 230, 208)),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 color: Color.fromARGB(255, 187, 147, 45),
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//             onPressed: () {
//               _deleteProduct(product.id);
//               Navigator.pop(context);
//             },
//             child: const Text(
//               'Delete',
//               style: TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'active':
//         return Colors.green;
//       case 'ending soon':
//         return Colors.orange;
//       case 'ended':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
//   }

//   String _getTimeRemaining(DateTime endDate) {
//     final now = DateTime.now();
//     final difference = endDate.difference(now);

//     if (difference.inDays > 0) {
//       return '${difference.inDays}d';
//     } else if (difference.inHours > 0) {
//       return '${difference.inHours}h';
//     } else if (difference.inMinutes > 0) {
//       return '${difference.inMinutes}m';
//     } else {
//       return 'Ended';
//     }
//   }
// }

import 'dart:io';
import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MerchantManageProducts extends StatefulWidget {
  const MerchantManageProducts({super.key});

  @override
  State<MerchantManageProducts> createState() => _MerchantManageProductsState();
}

class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final String startingPrice;
  final String status;
  File? image;
  String? imageUrl;
  final DateTime? biddingEndDate;
  final bool isActive;
  final int extendedCount;
  final String biddingStatus;
  final int? highestBid;
  final int totalBids;
  final bool? winnerSelected;
  final bool isSealed;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.startingPrice,
    required this.status,
    this.image,
    this.imageUrl,
    this.biddingEndDate,
    required this.isActive,
    required this.extendedCount,
    required this.biddingStatus,
    this.highestBid,
    this.totalBids = 0,
    this.winnerSelected = false,
    this.isSealed = false,
  });
}

class _MerchantManageProductsState extends State<MerchantManageProducts> {
  final List<Product> _products = [];
  final Dio _dio = Dio();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // Load products from API
  Future<void> _loadProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/products/merchant/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        if (mounted) {
          setState(() {
            _products.clear();
            for (var productData in response.data['data']) {
              _products.add(
                Product(
                  id: productData['id'].toString(),
                  name: productData['name'] ?? '',
                  category: productData['category'] ?? 'Uncategorized',
                  description: productData['productdetails'] ?? '',
                  startingPrice: productData['price']?.toString() ?? '0',
                  status: productData['status'] ?? 'Pending',
                  imageUrl: productData['image'],
                  biddingEndDate: productData['bidding_end_date'] != null
                      ? DateTime.parse(productData['bidding_end_date'])
                      : null,
                  isActive: productData['is_active'] ?? true,
                  extendedCount: productData['extended_count'] ?? 0,
                  biddingStatus: productData['bidding_status'] ?? 'Active',
                  highestBid: productData['highest_bid'],
                  totalBids: productData['total_bids'] ?? 0,
                  winnerSelected: productData['winner_selected'] ?? false,
                  isSealed: productData['is_sealed'] ?? false,
                ),
              );
            }
          });
        }
      }
    } catch (e) {
      print('Error loading products: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load products: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addProduct({
    required String name,
    required String category,
    required String description,
    required String price,
    required int biddingDays,
    required File? image,
    required bool isSealed,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      // First get merchant ID from login ID
      final merchantResponse = await _dio.get(
        '$baseUrl/profile/merchant/',
        queryParameters: {'login_id': loginId},
      );

      if (merchantResponse.data['status'] != 'success') {
        throw Exception('Failed to get merchant information');
      }

      final merchantId = merchantResponse.data['data']['id'];

      FormData formData = FormData.fromMap({
        'name': name,
        'category': category,
        'productdetails': description,
        'price': int.parse(price),
        'bidding_duration_days': biddingDays,
        'MERCHANTID': merchantId,
        'is_sealed': isSealed,
        if (image != null)
          'image': await MultipartFile.fromFile(
            image.path,
            filename: 'product_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
      });

      final response = await _dio.post('$baseUrl/products/', data: formData);

      if (response.data['status'] == 'success') {
        await _loadProducts(); // Reload products list
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text('Product added successfully!'),
            ),
          );
        }
      }
    } catch (e) {
      print('Error adding product: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to add product: ${e.toString()}'),
          ),
        );
      }
    }
  }

  // Delete product
  Future<void> _deleteProduct(String productId) async {
    try {
      final response = await _dio.delete('$baseUrl/products/$productId/');

      if (response.data['status'] == 'success') {
        if (mounted) {
          setState(() {
            _products.removeWhere((product) => product.id == productId);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text('Product deleted successfully!'),
            ),
          );
        }
      }
    } catch (e) {
      print('Error deleting product: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to delete product: ${e.toString()}'),
          ),
        );
      }
    }
  }

  // Extend bidding duration
  Future<void> _extendBidding(String productId, int days) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.post(
        '$baseUrl/products/$productId/extend-bidding/',
        data: {'extension_days': days, 'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        final successMsg =
            response.data['message'] ?? 'Bidding duration updated!';
        await _loadProducts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(backgroundColor: Colors.green, content: Text(successMsg)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to extend bidding: ${e.toString()}'),
          ),
        );
      }
    }
  }

  // Select winner manually
  Future<void> _selectWinner(String productId, String bidId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.post(
        '$baseUrl/products/$productId/select-winner/',
        data: {'bid_id': bidId, 'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        await _loadProducts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text('Winner selected successfully!'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to select winner: ${e.toString()}'),
          ),
        );
      }
    }
  }

  // Auto-select highest bidder as winner
  Future<void> _autoSelectWinner(String productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.post(
        '$baseUrl/products/$productId/auto-select-winner/',
        data: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        await _loadProducts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text('Winner selected automatically!'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to select winner: ${e.toString()}'),
          ),
        );
      }
    }
  }

  Future<void> _predictPrice({
    required String name,
    required String category,
    String description = '',
    required Function(Map<String, dynamic> result) onResult,
    required Function(bool loading) onLoading,
  }) async {
    try {
      onLoading(true);
      final response = await _dio.post(
        '$baseUrl/products/predict-price/',
        data: {'name': name, 'category': category, 'description': description},
      );
      print(response.data);

      if (response.data['status'] == 'success') {
        onResult(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get prediction');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Prediction Error: ${e.toString()}'),
          ),
        );
      }
    } finally {
      onLoading(false);
    }
  }

  void _showAddProductDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final biddingDaysController = TextEditingController(text: '7');
    String selectedCategory = 'antique pieces';
    File? productImage;
    bool isSealed = false;
    bool isPredicting = false;

    final categories = [
      'antique pieces',
      'paintings',
      'luxury products',
      'electronic products',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF121212),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: Color.fromARGB(255, 187, 147, 45),
              width: 1.2,
            ),
          ),
          title: const Text(
            'Add New Product',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color.fromARGB(255, 238, 230, 208),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () async {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                    );
                    if (picked != null) {
                      setDialogState(() {
                        productImage = File(picked.path);
                      });
                    }
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color.fromARGB(255, 187, 147, 45),
                      ),
                    ),
                    child: productImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(productImage!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate,
                                color: Color.fromARGB(255, 187, 147, 45),
                                size: 40,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Add Photo',
                                style: TextStyle(
                                  color: Color.fromARGB(255, 238, 230, 208),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildDialogTextField('Product Name', nameController),
                const SizedBox(height: 12),
                // Category Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color.fromARGB(
                        255,
                        187,
                        147,
                        45,
                      ).withOpacity(0.5),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      dropdownColor: const Color(0xFF1E1E1E),
                      isExpanded: true,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: Color.fromARGB(255, 187, 147, 45),
                      ),
                      items: categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(
                            category[0].toUpperCase() + category.substring(1),
                            style: const TextStyle(
                              color: Color.fromARGB(255, 238, 230, 208),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setDialogState(() {
                            selectedCategory = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildDialogTextField(
                  'Description',
                  descriptionController,
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                _buildDialogTextField(
                  'Starting Price (₹)',
                  priceController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: isPredicting
                        ? null
                        : () async {
                            if (nameController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter product name first',
                                  ),
                                ),
                              );
                              return;
                            }
                            await _predictPrice(
                              name: nameController.text,
                              category: selectedCategory,
                              description: descriptionController.text,
                              onLoading: (loading) {
                                setDialogState(() => isPredicting = loading);
                              },
                              onResult: (result) {
                                final startingPrice =
                                    result['suggested_starting_price'] ?? 0;
                                final marketPrice =
                                    result['actual_market_price'] ?? 0;
                                final highestBid =
                                    result['predicted_highest_bid'] ?? 0;
                                final explanation =
                                    result['explanation'] ??
                                    'No explanation available.';
                                final potential =
                                    result['potential_earnings'] ??
                                    'No data available.';
                                final confidence =
                                    result['confidence_score'] ?? 0.0;

                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: const Color(0xFF1E1E1E),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    title: Row(
                                      children: [
                                        const Icon(
                                          Icons.auto_awesome,
                                          color: Color.fromARGB(
                                            255,
                                            187,
                                            147,
                                            45,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        const Text(
                                          'AI Price Suggestion',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Suggested Starting Price',
                                            style: TextStyle(
                                              color: Colors.white54,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            '₹$startingPrice',
                                            style: const TextStyle(
                                              color: Color.fromARGB(
                                                255,
                                                187,
                                                147,
                                                45,
                                              ),
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 15),
                                          _buildPriceInfo(
                                            'Actual Market Price',
                                            '₹$marketPrice',
                                            Icons.shop_outlined,
                                          ),
                                          const SizedBox(height: 8),
                                          _buildPriceInfo(
                                            'Predicted Highest Bid',
                                            '₹$highestBid',
                                            Icons.trending_up,
                                          ),
                                          const SizedBox(height: 20),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Market Analysis',
                                            style: TextStyle(
                                              color: Colors.white54,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            explanation,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Future Value / Potential',
                                            style: TextStyle(
                                              color: Colors.white54,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            potential,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          // Row(
                                          //   children: [
                                          //     const Text(
                                          //       'AI Confidence:',
                                          //       style: TextStyle(
                                          //         color: Colors.white54,
                                          //         fontSize: 12,
                                          //       ),
                                          //     ),
                                          //     const SizedBox(width: 8),
                                          //     Expanded(
                                          //       child: ClipRRect(
                                          //         borderRadius:
                                          //             BorderRadius.circular(10),
                                          //         child: LinearProgressIndicator(
                                          //           value: confidence
                                          //               .toDouble(),
                                          //           backgroundColor:
                                          //               Colors.white12,
                                          //           valueColor:
                                          //               AlwaysStoppedAnimation<
                                          //                 Color
                                          //               >(
                                          //                 confidence > 0.7
                                          //                     ? Colors.green
                                          //                     : (confidence >
                                          //                               0.4
                                          //                           ? Colors
                                          //                                 .orange
                                          //                           : Colors
                                          //                                 .red),
                                          //               ),
                                          //         ),
                                          //       ),
                                          //     ),
                                          //     const SizedBox(width: 8),
                                          //     Text(
                                          //       '${(confidence * 100).toInt()}%',
                                          //       style: TextStyle(
                                          //         color: Colors.white,
                                          //         fontSize: 12,
                                          //         fontWeight: FontWeight.bold,
                                          //       ),
                                          //     ),
                                          //   ],
                                          // ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text(
                                          'Dismiss',
                                          style: TextStyle(
                                            color: Colors.white54,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color.fromARGB(
                                            255,
                                            187,
                                            147,
                                            45,
                                          ),
                                          foregroundColor: Colors.black,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                        onPressed: () {
                                          priceController.text = startingPrice
                                              .toString();
                                          Navigator.pop(context);
                                        },
                                        child: const Text(
                                          'Apply Price',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                    icon: isPredicting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color.fromARGB(255, 187, 147, 45),
                              ),
                            ),
                          )
                        : const Icon(Icons.auto_awesome, size: 16),
                    label: Text(
                      isPredicting ? 'Predicting...' : 'Predict Price with AI',
                      style: const TextStyle(
                        color: Color.fromARGB(255, 187, 147, 45),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const SizedBox(height: 12),
                const Text(
                  'Bidding Duration',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(
                          255,
                          187,
                          147,
                          45,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color.fromARGB(255, 187, 147, 45),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.remove, color: Colors.white),
                        onPressed: () {
                          int current =
                              int.tryParse(biddingDaysController.text) ?? 1;
                          if (current > 0) {
                            setDialogState(() {
                              biddingDaysController.text = (current - 1)
                                  .toString();
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: biddingDaysController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          hintText: 'Days',
                          hintStyle: TextStyle(color: Colors.white30),
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(
                          255,
                          187,
                          147,
                          45,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color.fromARGB(255, 187, 147, 45),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, color: Colors.white),
                        onPressed: () {
                          int current =
                              int.tryParse(biddingDaysController.text) ?? 0;
                          setDialogState(() {
                            biddingDaysController.text = (current + 1)
                                .toString();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text(
                    'Sealed Bidding',
                    style: TextStyle(color: Color.fromARGB(255, 238, 230, 208)),
                  ),
                  subtitle: const Text(
                    'Hide bids from other users',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  value: isSealed,
                  activeColor: const Color.fromARGB(255, 187, 147, 45),
                  onChanged: (bool value) {
                    setDialogState(() {
                      isSealed = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color.fromARGB(255, 187, 147, 45),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                if (nameController.text.isNotEmpty &&
                    priceController.text.isNotEmpty &&
                    biddingDaysController.text.isNotEmpty) {
                  _addProduct(
                    name: nameController.text,
                    category: selectedCategory,
                    description: descriptionController.text,
                    price: priceController.text,
                    biddingDays: int.parse(biddingDaysController.text),
                    image: productImage,
                    isSealed: isSealed,
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.red,
                      content: Text('Please fill all required fields'),
                    ),
                  );
                }
              },
              child: const Text(
                'Add',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExtendBiddingDialog(Product product) {
    final daysController = TextEditingController(text: '7');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF121212),
            title: const Text(
              'Extend Bidding',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Extend bidding for: ${product.name}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(
                          255,
                          187,
                          147,
                          45,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color.fromARGB(255, 187, 147, 45),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.remove, color: Colors.white),
                        onPressed: () {
                          int current = int.tryParse(daysController.text) ?? 1;
                          if (current > 0) {
                            setDialogState(() {
                              daysController.text = (current - 1).toString();
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: daysController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          hintText: 'Days',
                          hintStyle: TextStyle(color: Colors.white30),
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(
                          255,
                          187,
                          147,
                          45,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color.fromARGB(255, 187, 147, 45),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, color: Colors.white),
                        onPressed: () {
                          int current = int.tryParse(daysController.text) ?? 1;
                          setDialogState(() {
                            daysController.text = (current + 1).toString();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Number of days',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.withOpacity(0.8),
                ),
                onPressed: () {
                  final days = int.tryParse(daysController.text);
                  if (days != null && days > 0) {
                    Navigator.pop(context);
                    _extendBidding(product.id, -days);
                  }
                },
                child: const Text('Shorten'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                ),
                onPressed: () {
                  final days = int.tryParse(daysController.text);
                  if (days != null && days > 0) {
                    Navigator.pop(context);
                    _extendBidding(product.id, days);
                  }
                },
                child: const Text('Extend'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showBidsDialog(Product product) {
    _showBidsList(product);
  }

  void _showBidsList(Product product) async {
    try {
      final response = await _dio.get('$baseUrl/products/${product.id}/bids/');

      // Check if widget is still mounted before proceeding
      if (!mounted) return;

      if (response.data['status'] == 'success') {
        final bids = response.data['data'];
        final highestBid = response.data['highest_bid'];
        final winnerSelected = response.data['winner_selected'] ?? false;

        bool areBidsSealed =
            product.isSealed && product.biddingStatus != 'Ended';

        // FIXED: Correct logic for showing auto-select winner button
        // Only show if bidding has ended AND no winner has been selected AND there are bids
        bool canSelectWinner =
            product.biddingStatus == 'Ended' &&
            !winnerSelected &&
            bids.isNotEmpty;

        showDialog(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: const Color(0xFF121212),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(
                color: Color.fromARGB(255, 187, 147, 45),
                width: 1.2,
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Bids for ${product.name}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // Winner status banner
                  if (winnerSelected)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.emoji_events, color: Colors.yellow[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Winner has already been selected',
                              style: TextStyle(
                                color: Colors.yellow[700],
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (areBidsSealed)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock, color: Colors.orange),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Bids are sealed until the auction ends.',
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Bids list
                  Expanded(
                    child: bids.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No bids yet for this product',
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : (areBidsSealed
                              ? const Center(
                                  child: Text(
                                    'Bids are hidden',
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: bids.length,
                                  itemBuilder: (context, index) {
                                    final bid = bids[index];
                                    bool isWinner = bid['is_winner'] == true;

                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E1E1E),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: ListTile(
                                        title: Text(
                                          '${bid['user_name'] ?? 'Unknown User'} - ₹${bid['price']}',
                                          style: TextStyle(
                                            color: isWinner
                                                ? Colors.yellow
                                                : Colors.white,
                                            fontWeight: isWinner
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Date: ${_formatBidDate(bid['dateandtime'])}',
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        trailing: isWinner
                                            ? const Icon(
                                                Icons.emoji_events,
                                                color: Colors.yellow,
                                                size: 20,
                                              )
                                            : (highestBid != null &&
                                                      bid['id'] ==
                                                          highestBid['id']
                                                  ? const Icon(
                                                      Icons.arrow_upward,
                                                      color: Colors.green,
                                                      size: 20,
                                                    )
                                                  : null),
                                        // FIXED: Disable tap if winner is already selected OR this bid is already winner
                                        onTap: winnerSelected || isWinner
                                            ? null
                                            : () {
                                                Navigator.pop(context);
                                                _showSelectWinnerConfirmation(
                                                  product.id,
                                                  bid['id'].toString(),
                                                  bid['user_name'] ??
                                                      'Unknown User',
                                                );
                                              },
                                      ),
                                    );
                                  },
                                )),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Close',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                        // FIXED: Only show auto-select button when appropriate
                        if (canSelectWinner)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              backgroundColor: Colors.green,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              _autoSelectWinner(product.id);
                            },
                            child: const Text('Auto Select Highest Bidder'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(response.data['message'] ?? 'Failed to load bids'),
            ),
          );
        }
      }
    } catch (e) {
      print('Error loading bids: $e');
      // Don't show error if widget is unmounted
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to load bids: ${e.toString()}'),
          ),
        );
      }
    }
  }

  String _formatBidDate(String? dateString) {
    if (dateString == null) return 'Unknown date';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Invalid date';
    }
  }

  void _showSelectWinnerConfirmation(
    String productId,
    String bidId,
    String userName,
  ) async {
    // Double-check if winner can still be selected
    try {
      final response = await _dio.get('$baseUrl/products/$productId/');
      if (response.data['status'] == 'success') {
        final productData = response.data['data'];
        bool winnerSelected = productData['winner_selected'] ?? false;

        if (winnerSelected) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Colors.orange,
                content: Text(
                  'Winner has already been selected for this product.',
                ),
              ),
            );
          }
          return;
        }
      }
    } catch (e) {
      print('Error checking winner status: $e');
      // If we can't check, proceed anyway and let the backend handle it
    }

    // If we get here, winner can be selected (or we proceed despite error)
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        title: const Text(
          'Select Winner',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to select $userName as the winner?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              Navigator.pop(context);
              _selectWinner(productId, bidId);
            },
            child: const Text('Select Winner'),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInfo(String label, String price, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color.fromARGB(255, 187, 147, 45), size: 18),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const Spacer(),
          Text(
            price,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color.fromARGB(255, 187, 147, 45)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
      ),
    );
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
              'MANAGE PRODUCTS',
              style: TextStyle(
                color: Color.fromARGB(255, 238, 230, 208),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add and manage your bidding items',
            style: TextStyle(
              color: Color.fromARGB(180, 238, 230, 208),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_circle_outline, size: 24),
              label: const Text(
                'Add New Product',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              onPressed: _showAddProductDialog,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          color: Color.fromARGB(255, 187, 147, 45),
                          size: 64,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No products yet',
                          style: TextStyle(
                            color: Color.fromARGB(255, 238, 230, 208),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add your first product to start bidding',
                          style: TextStyle(
                            color: Color.fromARGB(180, 238, 230, 208),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      return _buildProductCard(product);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    // FIXED: Correct logic for showing select winner option in popup menu
    bool canSelectWinner =
        product.biddingStatus == 'Ended' && !(product.winnerSelected ?? false);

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
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color.fromARGB(255, 187, 147, 45),
                    ),
                  ),
                  child: product.image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(product.image!, fit: BoxFit.cover),
                        )
                      : product.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            '$baseUrl${product.imageUrl!}',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.inventory_2,
                                color: Color.fromARGB(255, 187, 147, 45),
                                size: 40,
                              );
                            },
                          ),
                        )
                      : const Icon(
                          Icons.inventory_2,
                          color: Color.fromARGB(255, 187, 147, 45),
                          size: 40,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          color: Color.fromARGB(255, 238, 230, 208),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.description,
                        style: const TextStyle(
                          color: Color.fromARGB(180, 238, 230, 208),
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                product.biddingStatus,
                              ).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getStatusColor(product.biddingStatus),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  product.biddingStatus,
                                  style: TextStyle(
                                    color: _getStatusColor(
                                      product.biddingStatus,
                                    ),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (product.winnerSelected == true) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.emoji_events,
                                    color: Colors.yellow[700],
                                    size: 12,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '₹${product.startingPrice}',
                            style: const TextStyle(
                              color: Color.fromARGB(255, 187, 147, 45),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  color: const Color(0xFF121212),
                  onSelected: (value) {
                    _handleProductAction(value, product);
                  },
                  itemBuilder: (BuildContext context) {
                    List<PopupMenuEntry<String>> menuItems = [
                      const PopupMenuItem<String>(
                        value: 'view_bids',
                        child: Row(
                          children: [
                            Icon(Icons.list, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'View Bids',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ];

                    // Only show extend option for active or ending soon bids
                    if (product.biddingStatus == 'Active' ||
                        product.biddingStatus == 'Ending Soon') {
                      menuItems.add(
                        const PopupMenuItem<String>(
                          value: 'extend',
                          child: Row(
                            children: [
                              Icon(Icons.timer, color: Colors.orange),
                              SizedBox(width: 8),
                              Text(
                                'Extend Bidding',
                                style: TextStyle(color: Colors.orange),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // FIXED: Only show select winner option if bidding ended and no winner selected
                    if (canSelectWinner) {
                      menuItems.add(
                        const PopupMenuItem<String>(
                          value: 'select_winner',
                          child: Row(
                            children: [
                              Icon(Icons.emoji_events, color: Colors.green),
                              SizedBox(width: 8),
                              Text(
                                'Select Winner',
                                style: TextStyle(color: Colors.green),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    menuItems.add(
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    );

                    return menuItems;
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Bidding information
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoItem(
                        'Total Bids',
                        product.totalBids.toString(),
                      ),
                      _buildInfoItem(
                        'Highest Bid',
                        product.isSealed && product.biddingStatus != 'Ended'
                            ? 'Sealed'
                            : '₹${product.highestBid ?? product.startingPrice}',
                      ),
                      _buildInfoItem(
                        'Status',
                        product.status,
                        valueColor: _getApprovalStatusColor(product.status),
                      ),
                      if (product.biddingEndDate != null)
                        _buildInfoItem(
                          'Ends In',
                          _getTimeRemaining(product.biddingEndDate!),
                        ),
                    ],
                  ),
                  if (product.biddingEndDate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Bidding ends: ${_formatDate(product.biddingEndDate!)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  if (product.extendedCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Extended ${product.extendedCount} time(s)',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  // Winner status
                  if (product.winnerSelected == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.emoji_events,
                              color: Colors.yellow[700],
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Winner Selected',
                              style: TextStyle(
                                color: Colors.yellow[700],
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, {Color? valueColor}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? const Color.fromARGB(255, 187, 147, 45),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }

  Color _getApprovalStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'assigned':
        return Colors.blue;
      case 'verified':
        return Colors.lightBlueAccent;
      default:
        return Colors.grey;
    }
  }

  void _handleProductAction(String action, Product product) {
    switch (action) {
      case 'view_bids':
        _showBidsDialog(product);
        break;
      case 'extend':
        _showExtendBiddingDialog(product);
        break;
      case 'select_winner':
        _showBidsDialog(product);
        break;
      case 'delete':
        _showDeleteConfirmation(product);
        break;
    }
  }

  void _showDeleteConfirmation(Product product) {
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
          'Delete Product',
          style: TextStyle(
            color: Color.fromARGB(255, 238, 230, 208),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this product?',
          style: TextStyle(color: Color.fromARGB(180, 238, 230, 208)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color.fromARGB(255, 187, 147, 45),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              _deleteProduct(product.id);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'ending soon':
        return Colors.orange;
      case 'ended':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getTimeRemaining(DateTime endDate) {
    final now = DateTime.now();
    final difference = endDate.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'Ended';
    }
  }
}
