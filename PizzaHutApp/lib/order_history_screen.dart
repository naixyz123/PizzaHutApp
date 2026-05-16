import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pizza_hut_app/app_state.dart';

class OrderHistoryScreen extends StatefulWidget {
  final String userEmail;
  const OrderHistoryScreen({super.key, required this.userEmail});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_onAppStateChanged);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Get the orders from the AppState
    final appState = AppState.instance;
    final confirmedOrders = appState.getOrdersForUser(widget.userEmail).where((order) => order['status'] == 'Completed').toList();

    double totalPrice = 0;
    for (var order in confirmedOrders) {
      totalPrice += double.parse(order['price'].substring(1)) * (order['quantity'] as int);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      appBar: AppBar(
        title: const Text('Your Orders', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xFF1C1C1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: confirmedOrders.isEmpty
                ? const Center(
                    child: Text('You have no confirmed orders yet.', style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: confirmedOrders.length,
                    itemBuilder: (context, index) {
                      final order = confirmedOrders[index];
                      return _OrderItemCard(order: order);
                    },
                  ),
          ),
          // Display the total price at the bottom
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Ordered:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                Text(
                  '₱${totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const _OrderItemCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final imagePath = order['image'] as String? ?? 'default_food.jpg';
    final isFileImage = imagePath.startsWith('/');

    return Card(
      color: Colors.grey[900],
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: isFileImage
                  ? Image.file(
                      File(imagePath),
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    )
                  : Image.asset(
                      'assets/$imagePath',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(order['date']!, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
            ),
            Text(
              '₱${(double.parse(order['price'].substring(1)) * (order['quantity'] as int)).toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
