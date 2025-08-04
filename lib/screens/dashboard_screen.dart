import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int genresCount = 0;
  int moviesCount = 0;
  int usersCount = 0;
  int transactionsCount = 0;
  double dailyRevenue = 0.0;
  double monthlyRevenue = 0.0;
  double yearlyRevenue = 0.0;

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    DateTime now = DateTime.now();
    String today = DateFormat('yyyy-MM-dd').format(now);
    String currentMonth = DateFormat('yyyy-MM').format(now);
    String currentYear = DateFormat('yyyy').format(now);

    // Fetch genres count
    var genresSnapshot = await firestore.collection('content').get();
    setState(() {
      genresCount = genresSnapshot.size;
    });

    // Fetch movies count
    var moviesSnapshot = await firestore.collectionGroup('shows').get();
    setState(() {
      moviesCount = moviesSnapshot.size;
    });

    // Fetch users count
    var usersSnapshot = await firestore.collection('users').get();
    setState(() {
      usersCount = usersSnapshot.size;
    });

    // Fetch transactions count and calculate revenues
    var transactionsSnapshot = await firestore.collection('transactions').get();
    int transactionCount = 0;
    double dailyRev = 0.0;
    double monthlyRev = 0.0;
    double yearlyRev = 0.0;

    for (var doc in transactionsSnapshot.docs) {
      transactionCount++;
      var data = doc.data();
      Timestamp timestamp = data['date'];
      DateTime date = timestamp.toDate();
      String dateString = DateFormat('yyyy-MM-dd').format(date);
      String monthString = DateFormat('yyyy-MM').format(date);
      String yearString = DateFormat('yyyy').format(date);
      double amount = double.parse(data['amount']);

      if (dateString == today) {
        dailyRev += amount;
      }
      if (monthString == currentMonth) {
        monthlyRev += amount;
      }
      if (yearString == currentYear) {
        yearlyRev += amount;
      }
    }

    setState(() {
      transactionsCount = transactionCount;
      dailyRevenue = dailyRev;
      monthlyRevenue = monthlyRev;
      yearlyRevenue = yearlyRev;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDashboardTile('Genres', genresCount),
            _buildDashboardTile('Movies', moviesCount),
            _buildDashboardTile('Users', usersCount),
            _buildDashboardTile('Transactions', transactionsCount),
            _buildDashboardTile('Daily Revenue', dailyRevenue),
            _buildDashboardTile('Monthly Revenue', monthlyRevenue),
            _buildDashboardTile('Yearly Revenue', yearlyRevenue),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTile(String title, num value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        title: Text(title),
        trailing: Text(value.toString(), style: const TextStyle(fontSize: 14),),
      ),
    );
  }
}