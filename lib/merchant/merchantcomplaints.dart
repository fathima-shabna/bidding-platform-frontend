import 'package:biddingplatform/user/registration.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Complaint {
  final String id;
  final String title;
  final String description;
  final String date;
  final String status;
  final String? response;

  Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
    this.response,
  });
}

class MerchantComplaintsPage extends StatefulWidget {
  const MerchantComplaintsPage({super.key});

  @override
  State<MerchantComplaintsPage> createState() => _MerchantComplaintsPageState();
}

class _MerchantComplaintsPageState extends State<MerchantComplaintsPage> {
  int _currentIndex = 0;
  final TextEditingController _complaintController = TextEditingController();
  final List<Complaint> _complaints = [];
  final Dio _dio = Dio();
  bool _isLoading = true;
  Map<String, dynamic> _statistics = {};

  @override
  void initState() {
    super.initState();
    _loadComplaints();
    _loadStatistics();
  }

  // Load complaints from API
// Load complaints from API
Future<void> _loadComplaints() async {
  try {
    setState(() {
      _isLoading = true;
    });
    
    final prefs = await SharedPreferences.getInstance();
    final loginId = prefs.getInt('login_id');
    print('Loading complaints for login_id: $loginId');

    final response = await _dio.get(
      '$baseUrl/complaints/merchant/',
      queryParameters: {'login_id': loginId},
    );

    print('API Response: ${response.data}');

    if (response.data['status'] == 'success') {
      setState(() {
        _complaints.clear();
        for (var complaintData in response.data['data']) {
          _complaints.add(Complaint(
            id: complaintData['id'].toString(),
            title: 'Complaint #${complaintData['id']}',
            description: complaintData['complaint'] ?? 'No description',
            date: _formatDateFromId(complaintData['id']),
            status: complaintData['status'] ?? 'Pending',
            response: complaintData['reply'],
          ));
        }
      });
      print('Loaded ${_complaints.length} complaints');
    } else {
      print('API returned error: ${response.data['message']}');
    }
  } catch (e) {
    print('Error loading complaints: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to load complaints: ${e.toString()}'),
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

  // Load statistics
  Future<void> _loadStatistics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.get(
        '$baseUrl/complaints/statistics/',
        queryParameters: {'login_id': loginId},
      );

      if (response.data['status'] == 'success') {
        setState(() {
          _statistics = response.data['statistics'];
        });
      }
    } catch (e) {
      print('Error loading statistics: $e');
      // Don't show error for statistics as it's not critical
    }
  }

  // Submit complaint
  Future<void> _submitComplaint() async {
    if (_complaintController.text.trim().isEmpty) {
      _showSnackBar('Please enter your complaint details');
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final loginId = prefs.getInt('login_id');

      final response = await _dio.post(
        '$baseUrl/complaints/submit/',
        data: {
          'login_id': loginId,
          'complaint': _complaintController.text.trim(),
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      if (response.data['status'] == 'success') {
        _showSnackBar('Complaint submitted successfully!');
        _complaintController.clear();
        await _loadComplaints();
        await _loadStatistics();
      } else {
        _showErrorSnackBar(response.data['message'] ?? 'Failed to submit complaint');
      }
    } catch (e) {
      print('Error submitting complaint: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Failed to submit complaint: ${e.toString()}'),
          ),
        );
      }
    }
  }

  String _formatDateFromId(int id) {
    final baseDate = DateTime.now().subtract(Duration(days: id * 2));
    return '${baseDate.day.toString().padLeft(2, '0')}/${baseDate.month.toString().padLeft(2, '0')}/${baseDate.year}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      case 'pending':
        return Colors.yellow;
      case 'rejected':
        return Colors.red;
      default:
        return const Color.fromARGB(255, 187, 147, 45);
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color.fromARGB(255, 187, 147, 45),
          content: Text(
            message,
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            message,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        foregroundColor: const Color.fromARGB(255, 238, 230, 208),
        title: const Text('Support & Complaints'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Statistics Card
          if (_statistics.isNotEmpty) _buildStatisticsCard(),

          // Tabs
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF121212),
              border: Border.all(
                color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                _buildTab(0, 'Send Complaint', Icons.report_problem_outlined),
                _buildTab(1, 'Previous Complaints', Icons.history_outlined),
              ],
            ),
          ),
          Expanded(
            child: _currentIndex == 0
                ? _buildSendComplaint()
                : _buildPreviousComplaints(),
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
          _buildStatItem('Total', _statistics['total_complaints']?.toString() ?? '0'),
          _buildStatItem('Resolved', _statistics['resolved_complaints']?.toString() ?? '0'),
          _buildStatItem('Pending', _statistics['pending_complaints']?.toString() ?? '0'),
          _buildStatItem('Rate', '${_statistics['resolution_rate']?.toStringAsFixed(0) ?? '0'}%'),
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

  Widget _buildTab(int index, String title, IconData icon) {
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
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
                      : const Color.fromARGB(255, 238, 230, 208).withOpacity(0.6),
                  fontSize: 12,
                  fontWeight:
                      _currentIndex == index ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSendComplaint() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Submit a Complaint',
            style: TextStyle(
              color: Color.fromARGB(255, 238, 230, 208),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF121212),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color.fromARGB(255, 187, 147, 45),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Complaint Details',
                  style: TextStyle(
                    color: Color.fromARGB(255, 238, 230, 208),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 150,
                  ),
                  child: TextField(
                    controller: _complaintController,
                    maxLines: null,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Type your complaint here...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 187, 147, 45),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 187, 147, 45),
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 187, 147, 45),
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _submitComplaint,
                    child: const Text(
                      'Submit Complaint',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousComplaints() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Previous Complaints',
            style: TextStyle(
              color: Color.fromARGB(255, 238, 230, 208),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You have ${_complaints.length} complaint${_complaints.length == 1 ? '' : 's'}',
            style: const TextStyle(
              color: Color.fromARGB(180, 238, 230, 208),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color.fromARGB(255, 187, 147, 45)),
                    ),
                  )
                : _complaints.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              color: const Color.fromARGB(255, 187, 147, 45),
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No complaints yet',
                              style: TextStyle(
                                color: Color.fromARGB(255, 238, 230, 208),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Your submitted complaints will appear here',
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
                        backgroundColor: const Color(0xFF121212),
                        color: const Color.fromARGB(255, 187, 147, 45),
                        onRefresh: _loadComplaints,
                        child: ListView.builder(
                          itemCount: _complaints.length,
                          itemBuilder: (context, index) {
                            final complaint = _complaints[index];
                            return _buildComplaintCard(complaint);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintCard(Complaint complaint) {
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(complaint.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getStatusColor(complaint.status),
                    ),
                  ),
                  child: Text(
                    complaint.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(complaint.status),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  complaint.date,
                  style: const TextStyle(
                    color: Color.fromARGB(180, 238, 230, 208),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              complaint.title,
              style: const TextStyle(
                color: Color.fromARGB(255, 238, 230, 208),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              complaint.description,
              style: const TextStyle(
                color: Color.fromARGB(180, 238, 230, 208),
                fontSize: 14,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            if (complaint.response != null && complaint.response!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Admin Response:',
                      style: TextStyle(
                        color: Color.fromARGB(255, 187, 147, 45),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      complaint.response!,
                      style: const TextStyle(
                        color: Color.fromARGB(180, 238, 230, 208),
                        fontSize: 12,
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

  @override
  void dispose() {
    _complaintController.dispose();
    super.dispose();
  }
}