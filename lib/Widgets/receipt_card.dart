import 'package:flutter/material.dart';
import '../models/receipt_list.dart';

class ReceiptCard extends StatelessWidget {
  final Receipt_List receipt;
  final VoidCallback onTap;


  const ReceiptCard({
    super.key,
    required this.receipt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
     return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          receipt.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              receipt.supplierName,
              style: TextStyle(color: Colors.grey[700],fontSize: 23),
            ),
            const SizedBox(height: 4),
            Text(
              "Date: ${receipt.scheduledDate}",
              style: const TextStyle(fontSize: 20),
            ),
            SizedBox(height: 10,),
            Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  onPressed: () {
                    // later
                  },
                  child: const Icon(Icons.phone, color: Colors.white,size: 25,),// The Icon
                ),
                SizedBox(width: 10,),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  onPressed: () {
                    // later
                  },
                  child: const Icon(Icons.directions, color: Colors.white,size: 25,),// The Icon
                ),
              ],
            ),

          ],
        ),
        trailing: _buildStateBadge(receipt.state),
      ),
    );
  }

  // Helper method to show a colored status
  Widget _buildStateBadge(String state) {
    Color badgeColor = state == 'draft' ? Colors.orange : Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor),
      ),
      child: Text(
        state.toUpperCase(),
        style: TextStyle(
          color: badgeColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}