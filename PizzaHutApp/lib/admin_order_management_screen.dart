
import 'package:flutter/material.dart';

class AdminOrderManagementScreen extends StatefulWidget {
  const AdminOrderManagementScreen({super.key});

  @override
  State<AdminOrderManagementScreen> createState() => _AdminOrderManagementScreenState();
}

class _AdminOrderManagementScreenState extends State<AdminOrderManagementScreen> {
  final List<Map<String, dynamic>> _orders = [
    {
      'customerName': 'John Doe',
      'items': ['Margherita Pizza x 1', 'Coke x 2'],
      'total': '\$15.99',
      'status': 'Pending',
    },
    {
      'customerName': 'Jane Smith',
      'items': ['Pepperoni Pizza x 2'],
      'total': '\$29.98',
      'status': 'Approved',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Order Management', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          return Card(
            color: Colors.grey[900],
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Customer: ${order['customerName']}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Items: ${order['items'].join(', ')}', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text('Total: ${order['total']}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Status: ', style: const TextStyle(color: Colors.white)),
                      _buildStatusChip(order['status']!),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStatusUpdateButtons(index),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'Approved':
        color = const Color(0xFFFF9800);
        break;
      case 'Preparing':
        color = Colors.blue;
        break;
      case 'Completed':
        color = const Color(0xFF4CAF50);
        break;
      case 'Cancelled':
        color = const Color(0xFFF44336);
        break;
      default:
        color = Colors.grey;
    }
    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
    );
  }

  Widget _buildStatusUpdateButtons(int orderIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(onPressed: () => _updateOrderStatus(orderIndex, 'Approved'), child: const Text('Approve'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF9800))),
        ElevatedButton(onPressed: () => _updateOrderStatus(orderIndex, 'Preparing'), child: const Text('Prepare'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue)),
        ElevatedButton(onPressed: () => _updateOrderStatus(orderIndex, 'Completed'), child: const Text('Complete'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50))),
        ElevatedButton(onPressed: () => _updateOrderStatus(orderIndex, 'Cancelled'), child: const Text('Cancel'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF44336))),
      ],
    );
  }

  void _updateOrderStatus(int orderIndex, String newStatus) {
    setState(() {
      _orders[orderIndex]['status'] = newStatus;
    });
  }
}
