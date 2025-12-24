class Receipt_List {
  final int id;
  final String name;
  final String state;
  final String supplierName;
  final String scheduledDate;

  Receipt_List({
    required this.id,
    required this.name,
    required this.state,
    required this.supplierName,
    required this.scheduledDate,
  });

  // turns Postman JSON into a Dart Object
  factory Receipt_List.fromJson(Map<String, dynamic> json) {
    return Receipt_List(
      id: json['id'],
      name: json['name'],
      state: json['state'],
      supplierName: json['supplier_name'],
      scheduledDate: json['scheduled_date'],
    );
  }
}