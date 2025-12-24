class ReceiptLineItem {
  final int moveId;           // ID used to update this line later
  final String productName;
  final String uomName;       // Units, Kilograms, etc.
  final double demandQty;     // From "planned_qty"
  final double doneQty;       // From "done_qty"
  final String barcode;

  ReceiptLineItem({
    required this.moveId,
    required this.productName,
    required this.uomName,
    required this.demandQty,
    required this.doneQty,
    required this.barcode,
  });

  factory ReceiptLineItem.fromJson(Map<String, dynamic> json) {
    // Safe extraction of name from [ID, "Name"]


    return ReceiptLineItem(
      productName: json['product_name'] ?? 'Unknown Product',
      // Use planned_qty as your 'Demand'
      demandQty: (json['planned_qty'] ?? 0.0).toDouble(),
      doneQty: (json['done_qty'] ?? 0.0).toDouble(),
      barcode: json['barcode'] ?? '',
      moveId: json['move_id'] ?? 0, // Keep this for the 'Action' tier later
      uomName: json['uom_name'] ?? 'Units',
    );
  }
}