import 'dart:convert';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:signature/signature.dart';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';
import '../Widgets/receipt_details_lines_card.dart';
import '../models/receipt_line_item.dart';
import '../services/api_service.dart';
import '../models/receipt_details.dart';

class ReceiptDetailsScreen extends StatefulWidget {
  final int receiptId;

  const ReceiptDetailsScreen({
    super.key,
    required this.receiptId
  });

  @override
  State<ReceiptDetailsScreen> createState() => _ReceiptDetailsScreenState();
}

class _ReceiptDetailsScreenState extends State<ReceiptDetailsScreen> {
  final ApiService _apiService = ApiService();
  bool _showDetails = false; // Controls the "Verify Order Details" visibility

  // show error message if the validate failed
  void _showTopErrorMessage(BuildContext context, String message) {
    OverlayState? overlayState = Overlay.of(context);
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.redAccent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(message, style: const TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () => overlayEntry.remove());
  }

  // show signature pad after click on accept to sign
  void _showSignatureSheet(BuildContext context, int receiptId) {
    // 1. Initialize drawing controller
    final SignatureController _controller = SignatureController(
      penStrokeWidth: 5,
      penColor: Colors.black,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Please Sign Below",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            // 2. Signature Pad
            Container(
              child: Signature(
                controller: _controller,
                height: 250,
                backgroundColor: Colors.white,
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => _controller.clear(),
                  child: const Text("Clear",style: TextStyle(fontSize: 20),),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                  // ... inside your ElevatedButton onPressed
                  onPressed: () async {
                    if (_controller.isNotEmpty) {
                      // 1. Show loading spinner
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(child: CircularProgressIndicator()),
                      );

                      try {
                        final signatureBytes = await _controller.toPngBytes();
                        String base64String = base64Encode(signatureBytes!);
                        bool isSuccess = await _apiService.validateReceipt(receiptId, base64String);

                        Navigator.pop(context); // Remove spinner

                        if (isSuccess) {
                          // 2. SHOW DIALOG ON TOP OF PAD
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              title: const Icon(Icons.check_circle, color: Colors.green, size: 50),
                              content: const Text("Order Validated Successfully!", textAlign: TextAlign.center),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context); // Close Dialog
                                    Navigator.pop(context); // Close Signature Pad
                                    setState(() {});        // Refresh UI
                                  },
                                  child: const Text("OK"),
                                ),
                              ],
                            ),
                          );
                        } else {
                          _showTopErrorMessage(context, "Validation failed");
                        }
                      } catch (e) {
                        Navigator.pop(context); // Remove spinner
                        _showTopErrorMessage(context, "Error: $e");
                      }
                    }
                  },
                  child: const Text("Confirm", style: TextStyle(color: Colors.white,fontSize: 20)),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Match the light background from your image
      appBar: AppBar(
        title: const Text("Order Details"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<Receipt_Details>(
        future: _apiService.fetchReceiptDetails(widget.receiptId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("No details found."));
          }

          final detail = snapshot.data!;

          // Calculate Total Pieces for the Summary
          double totalPieces = detail.items.fold(0, (sum, item) => sum + item.demandQty);

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // 1 order summery card
                      _buildOrderSummary(detail, totalPieces),

                      // 2 toggle button
                      TextButton.icon(
                        onPressed: () => setState(() => _showDetails = !_showDetails),
                        icon: Icon(_showDetails ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,size: 20,),
                        label: Text(_showDetails ? "Hide Item Details" : "Verify Order Details",style: TextStyle(fontSize: 20),),
                        style: TextButton.styleFrom(foregroundColor: Colors.blueGrey),
                      ),

                      // 3 items list
                      if (_showDetails)
                        ListView.builder(
                          shrinkWrap: true, // Crucial inside SingleChildScrollView
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: detail.items.length,
                          itemBuilder: (context, index) {
                            return ReceiptDetailsLinesCard(item: detail.items[index]);
                          },
                        ),
                    ],
                  ),
                ),
              ),
              if(detail.state != "done")
              _buildBottomButtons(context,detail),
            ],
          );
        },
      ),
    );
  }

  // Accept and Deny Buttons
  Widget _buildBottomButtons(BuildContext context,Receipt_Details detail) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple[700],
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                if (detail.linesCount == 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Cannot accept: Done quantity is not set."),
                      backgroundColor: Colors.orange,
                    ),
                  );
                } else {
                  _showSignatureSheet(context, widget.receiptId);
                }
              },
              child: const Text("Accept Order", style: TextStyle(color: Colors.white,fontSize: 20)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: BorderSide(color: Colors.purple[700]!),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {},
              child: Text("Deny Order", style: TextStyle(color: Colors.purple[700],fontSize: 20)),
            ),
          ),
        ],
      ),
    );
  }

  // Widget for the Summary Card
  Widget _buildOrderSummary(Receipt_Details detail, double totalPieces) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(height: 30),
          _summaryRow("Quantity (pieces)", totalPieces.toStringAsFixed(0)),
          _summaryRow("Order ID", detail.name),
          _summaryRow("Source Document", detail.origin),
          SizedBox(height: 10,),
          Row(
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: () {
                // later
                },
               child: const Icon(Icons.phone, color: Colors.white,size: 30,),// The Icon
              ),
              SizedBox(width: 10,),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: () {
                  // later
                },
                child: const Icon(Icons.directions, color: Colors.white,size: 30,),// The Icon
              ),
            ],
          ),

        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54, fontSize: 16)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }


}
