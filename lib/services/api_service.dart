import 'package:dio/dio.dart';
import '../models/receipt_list.dart';
import '../models/receipt_details.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://erp.outphet.com/api'));

  // Hardcoded for now, but usually comes from your Login logic
  final String _sessionId = '7b82d3bcbdad01b4badbb6f273fa27ad7119b5da';

  // 1. Fetch the Receipt_List (for Home Screen)
  Future<List<Receipt_List>> fetchReceipts() async {
    try {
      final response = await _dio.post(
        '/receipts/list',
        options: Options(headers: {'Cookie': 'session_id=$_sessionId'}),
        data: {
          "jsonrpc": "2.0",
          "params": {"warehouse_id": 1, "limit": 50, "offset": 0}
        },
      );

      final List data = response.data['result']['receipts'];
      return data.map((json) => Receipt_List.fromJson(json)).toList();
    } catch (e) {
      throw Exception("Failed to load list: $e");
    }
  }

  // 2. Fetch the Receipt_Details (for Details Screen)
  Future<Receipt_Details> fetchReceiptDetails(int receiptId) async {
    try {
      final response = await _dio.post(
        '/receipts/details',
        options: Options(headers: {'Cookie': 'session_id=$_sessionId'}),
        data: {
          "jsonrpc": "2.0",
          "params": {"receipt_id": receiptId}
        },
      );

      final result = response.data['result'];

      // FIX: Look for 'receipt' (singular) and don't use [0]
      if (result != null && result['receipt'] != null) {
        return Receipt_Details.fromJson(result['receipt']);
      } else {
        throw Exception("Receipt key not found in response");
      }
    } catch (e) {
      throw Exception("Failed to load details: $e");
    }
  }

  // 3. send validate to the server
  Future<bool> validateReceipt(int receiptId, String signatureBase64) async {
    try {
      final response = await _dio.post(
        'https://erp.outphet.com/api/receipts/validate',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            // Use the session_id from your Postman screenshot if your API requires it
            'Cookie': 'session_id=7b82d3bcbdad01b4adbb6f273fa27ad7119b5da',
          },
        ),
        data: {
          "jsonrpc": "2.0",
          "params": {
            "receipt_id": receiptId,
            "signature": signatureBase64
          }
        },
      );

      // According to your screenshot, success is inside result -> success
      if (response.data['result'] != null && response.data['result']['success'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      print("API Error: $e");
      return false;
    }
  }
}
