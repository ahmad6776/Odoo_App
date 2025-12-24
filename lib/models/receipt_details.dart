import 'package:odoo_api_project/models/receipt_line_item.dart';

class Receipt_Details {
  final int id;
  final String name;
  final String state;
  final String supplierName;
  final String scheduledDate;
  final String origin;
  final int linesCount;

  final List<ReceiptLineItem> items;

  Receipt_Details( {
    required this.id,
    required this.name,
    required this.state,
    required this.supplierName,
    required this.scheduledDate,
    required this.origin,
    required this.linesCount,
    required this.items
  });

  // turns Postman JSON into a Dart Object
  factory Receipt_Details.fromJson(Map<String, dynamic> json) {
    return Receipt_Details(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      state: json['state'] ?? 'No State',
      supplierName: json['supplier_name'] ?? 'No Supplier',
      scheduledDate: '',
      origin: json['origin'] ?? 'No Origin',
      linesCount: json['lines_count'] ?? 0,
      items: (json['lines'] as List? ?? [])
          .map((item) => ReceiptLineItem.fromJson(item))
          .toList(),

    );
  }


}


