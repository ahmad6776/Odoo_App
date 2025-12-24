import 'package:flutter/material.dart';
import '../models/receipt_details.dart';
import '../models/receipt_line_item.dart';
import '../models/receipt_list.dart';

class ReceiptDetailsLinesCard extends StatelessWidget {
  final ReceiptLineItem item; // This is where we get move_id, product_name, etc.

  const ReceiptDetailsLinesCard({
    super.key,
    required this.item
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(item.productName,style: TextStyle(fontSize: 20)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Barcode: ${item.barcode.isEmpty ? 'N/A' : item.barcode}",style: TextStyle(fontSize: 20)),
            Text("UOM: ${item.uomName}",style: TextStyle(fontSize: 20)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "${item.doneQty} / ${item.demandQty}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: item.doneQty == item.demandQty ? Colors.green : Colors.orange,
                fontSize: 20,
              ),
            ),
            const Text("Status",style: TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}