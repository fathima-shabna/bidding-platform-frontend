import 'package:flutter/material.dart';

class BiddingHistory extends StatefulWidget {
  const BiddingHistory({super.key});

  @override
  State<BiddingHistory> createState() => _BiddingHistoryState();
}

class _BiddingHistoryState extends State<BiddingHistory> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(172, 47, 45, 45),
      body: Column(
        children: [
          SizedBox(height: 60),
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
          Expanded(
            child: ListView.builder(
              itemCount: 3,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(
                        color: const Color.fromARGB(158, 187, 147, 45),
                        width: 1,
                      ),
                    ),
                    shadowColor: const Color.fromARGB(255, 162, 123, 46),
                    color: const Color(0xFF121212),
                    child: ListTile(
                      leading: Icon(
                        Icons.gavel,
                        color: const Color.fromARGB(255, 238, 230, 208),
                      ),
                      title: Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 10),
                        child: Text(
                          'Bidding Item ',
                          style: TextStyle(
                            color: const Color.fromARGB(255, 238, 230, 208),
                          ),
                        ),
                      ),

                      subtitle: Column(
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  'S_Date :',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      238,
                                      230,
                                      208,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '2023-10-01',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      238,
                                      230,
                                      208,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  'E_Date :',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      238,
                                      230,
                                      208,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '2023-10-01',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      238,
                                      230,
                                      208,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  'Bid Price :',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      238,
                                      230,
                                      208,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '1000',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      238,
                                      230,
                                      208,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  'Status :',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      238,
                                      230,
                                      208,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Active',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      119,
                                      170,
                                      76,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
