import 'package:biddingplatform/user/biddinghistory.dart';
import 'package:biddingplatform/user/complaints.dart';
import 'package:biddingplatform/user/login.dart';
import 'package:biddingplatform/user/manageprofile.dart';
import 'package:biddingplatform/user/transaction.dart';
import 'package:biddingplatform/user/userwonproducts.dart';
import 'package:biddingplatform/user/viewbidding.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class homepage extends StatefulWidget {
  const homepage({super.key});

  @override
  State<homepage> createState() => _homepageState();
}

void popb(context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF121212),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: Color.fromARGB(255, 187, 147, 45),
          width: 1,
        ),
      ),
      title: const Text(
        'Support',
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
          const SizedBox(height: 8),
          // Complaint button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 187, 147, 45),
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.report_problem_outlined, size: 22),
            label: const Text(
              "Complaint",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            onPressed: () {
              Navigator.pop(context);
              // TODO: Navigate to complaint page here
            },
          ),
          const SizedBox(height: 14),
          // Logout button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: const Color.fromARGB(255, 187, 147, 45),
              side: const BorderSide(
                color: Color.fromARGB(255, 187, 147, 45),
                width: 1.2,
              ),
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.logout, size: 22),
            label: const Text(
              "Logout",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            onPressed: () async{
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginPage(),), (route)=> false);
              final prefs = await SharedPreferences.getInstance();
              prefs.clear();
            },
          ),
        ],
      ),
    ),
  );
}

class _homepageState extends State<homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/bid1.png', width: 40, height: 40),
                    const SizedBox(width: 8),
                    const Text(
                      'BidWin',
                      style: TextStyle(color: Colors.white, fontSize: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color.fromARGB(255, 240, 189, 62).withOpacity(0.3),
                    width: 1.2,
                  ),
                ),
                height: 1,
                width: double.infinity,
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.only(left: 24.0),
                child: Text(
                  'HOME',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 24.0),
                child: Text(
                  'Your Marketplace Dashboard',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              const SizedBox(height: 40),
              // First row of cards
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.work_history_outlined,
                        title: 'MANAGE PROFILE',
                        subtitle: null,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Manageprofile()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.search_outlined,
                        title: 'VIEW BIDDING',
                        subtitle: 'Active Bids: 2',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Biddings()),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Second row of cards
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.history_edu_outlined,
                        title: 'BIDDING HISTORY',
                        subtitle: null,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const BiddingHistory()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.local_atm_sharp,
                        title: 'VIEW TRANSACTIONS',
                        subtitle: null,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => UserTransactionsPage()),
                        ),
                      ),
                    ),
                    
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Expanded(
                            child: _buildMenuCard(
                              icon: Icons.local_atm_sharp,
                              title: 'COMPLAINTS',
                              subtitle: null,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => UserComplaintsPage()),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                     Expanded(
                            child: _buildMenuCard(
                              icon: Icons.local_atm_sharp,
                              title: 'Winnings',
                              subtitle: null,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => UserWonProducts()),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
              
              const SizedBox(height: 50),
              // Support section
              Column(
                children: [
                  InkWell(
                    onTap: () => popb(context),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color.fromARGB(255, 187, 147, 45),
                      child: Icon(
                        Icons.support_agent,
                        color: const Color.fromARGB(255, 248, 244, 244),
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Support',
                    style: TextStyle(
                      color: const Color.fromARGB(255, 238, 230, 208),
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color.fromARGB(255, 187, 147, 45),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color.fromARGB(255, 162, 123, 46).withOpacity(.5),
              blurRadius: 4,
              offset: const Offset(4, 4),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: _getIconSize(icon),
                color: const Color.fromARGB(255, 187, 147, 45),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color.fromARGB(255, 238, 230, 208),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  height: 1.2,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color.fromARGB(120, 255, 255, 255),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  double _getIconSize(IconData icon) {
    switch (icon) {
      case Icons.search_outlined:
        return 40;
      case Icons.history_edu_outlined:
        return 45;
      case Icons.local_atm_sharp:
        return 42;
      default:
        return 38;
    }
  }
}