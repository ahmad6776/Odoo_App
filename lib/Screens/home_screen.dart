import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/receipt_list.dart';
import '../widgets/receipt_card.dart';
import 'receipt_details_screen.dart'; // You will create this next

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();

}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Warehouse Receipts"),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Receipt_List>>(
        future: _apiService.fetchReceipts(), // Calling your Service
        builder: (context, snapshot) {
          // Shows loading spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Shows error message
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          // 3. Shows No data available
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No receipts found."));
          }

          // 4.shows the list
          final allReceipts = snapshot.data!;

          final List<Receipt_List> filteredReceipts = _currentIndex == 0
              ? allReceipts.where((r) => r.state != 'done').toList()
              : allReceipts.where((r) => r.state == 'done').toList();

          if (filteredReceipts.isEmpty) {
            return Center(
              child: Text(_currentIndex == 0
                  ? "No pending orders."
                  : "No history found."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: filteredReceipts.length,
            itemBuilder: (context, index) {
              return ReceiptCard(
                receipt: filteredReceipts[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReceiptDetailsScreen(
                        receiptId: filteredReceipts[index].id,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}