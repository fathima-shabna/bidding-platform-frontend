import 'package:biddingplatform/merchant/merchantbiddinghistory.dart';
import 'package:biddingplatform/merchant/merchantcomplaints.dart';
import 'package:biddingplatform/merchant/merchantmanageproducts.dart';
import 'package:biddingplatform/merchant/merchantmanageprofile.dart';
import 'package:biddingplatform/merchant/merchanttransactions.dart';
import 'package:biddingplatform/merchant/merchantviewbiddings.dart';
import 'package:biddingplatform/merchant/merchantwinnerslog.dart';
import 'package:biddingplatform/user/login.dart';
import 'package:flutter/material.dart';
// Import all the merchant pages here:
// import 'merchant_manage_profile.dart';
// import 'merchant_manage_products.dart';
// import 'merchant_bidding_history.dart';
// import 'merchant_winners_log.dart';
// import 'merchant_transactions.dart';
// import 'merchant_complaints.dart';

class MerchantHomepage extends StatefulWidget {
  const MerchantHomepage({super.key});

  @override
  State<MerchantHomepage> createState() => _MerchantHomepageState();
}

void merchantPopup(context) {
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
              Navigator.push(context, MaterialPageRoute(builder: (context) => MerchantComplaintsPage(),));
            },
          ),
          const SizedBox(height: 14),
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
            onPressed: () {
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginPage(),), (route)=>false);
            },
          ),
        ],
      ),
    ),
  );
}

class _MerchantHomepageState extends State<MerchantHomepage> {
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
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 187, 147, 45).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color.fromARGB(255, 187, 147, 45),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.store,
                            color: Color.fromARGB(255, 187, 147, 45),
                            size: 16,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'MERCHANT',
                            style: TextStyle(
                              color: Color.fromARGB(255, 187, 147, 45),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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
              const Padding(
                padding: EdgeInsets.only(left: 24.0),
                child: Text(
                  'MERCHANT HUB',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 24.0),
                child: Text(
                  'Manage your business & products',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.person_outline,
                        title: 'MANAGE PROFILE',
                        subtitle: null,
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => MerchantManageProfile(),));
                        },
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.inventory_2_outlined,
                        title: 'MANAGE PRODUCTS',
                        subtitle: null,
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => MerchantManageProducts(),));
                        },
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
                        icon: Icons.history_edu_outlined,
                        title: 'BIDDING HISTORY',
                        subtitle: '3 Active',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => MerchantBiddingHistory(),));
                        },
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.emoji_events_outlined,
                        title: 'WINNERS LOG',
                        subtitle: null,
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => MerchantWinnersLog(),));
                        },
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
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'TRANSACTIONS',
                        subtitle: null,
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => MerchantTransactions(),));
                        },
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildMenuCard(
                        icon: Icons.report_problem_outlined,
                        title: 'VIEW BIDDINGS',
                        subtitle: null,
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ViewBidsPage(),));
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              Column(
                children: [
                  InkWell(
                    onTap: () => merchantPopup(context),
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
                size: 40,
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
}