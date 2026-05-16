import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pizza_hut_app/app_state.dart';

class FoodDetailScreen extends StatefulWidget {
  final String name;
  final String price;
  final String image;
  final String description;
  final String userName;
  final String userEmail;
  final List<Map<String, dynamic>> cart;

  const FoodDetailScreen(
      {super.key,
      required this.name,
      required this.price,
      required this.image,
      required this.description,
      required this.userName,
      required this.userEmail,
      required this.cart});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int _quantity = 1;
  String _selectedSize = 'Small';
  late final Map<String, double> _prices;

  @override
  void initState() {
    super.initState();
    final basePrice = double.parse(widget.price.replaceAll('₱', ''));
    _prices = {
      'Small': basePrice,
      'Medium': basePrice + 5.00,
      'Large': basePrice + 10.00,
    };
  }

  @override
  Widget build(BuildContext context) {
    final price = _prices[_selectedSize]!;
    final totalPrice = price * _quantity;
    final imagePath = widget.image;
    final isFileImage = imagePath.startsWith('/');

    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(widget.cart),
        ),
        title: const Text('Food Details', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: isFileImage
                    ? Image.file(
                        File(imagePath),
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        'assets/$imagePath',
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Text('25 min', style: TextStyle(color: Colors.white70)),
                  SizedBox(width: 16),
                  Text('750 kcal', style: TextStyle(color: Colors.white70)),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                widget.description,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 24),
              const Text(
                'Size',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSizeButton('Small'),
                  _buildSizeButton('Medium'),
                  _buildSizeButton('Large'),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Quantity',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            if (_quantity > 1) _quantity--;
                          });
                        },
                      ),
                      Text('$_quantity', style: const TextStyle(color: Colors.white, fontSize: 20)),
                      IconButton(
                        icon: const Icon(Icons.add, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _quantity++;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Price',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '₱${totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Confirm Order'),
                          content: const Text('Are you sure you want to place this order?'),
                          actions: [
                            TextButton(
                              child: const Text('Cancel'),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                            ),
                            TextButton(
                              child: const Text('Confirm'),
                              onPressed: () {
                                final order = {
                                  'name': widget.name,
                                  'price': '₱${_prices[_selectedSize]!.toStringAsFixed(2)}',
                                  'image': widget.image,
                                  'quantity': _quantity,
                                  'id': 'PH-${DateTime.now().millisecondsSinceEpoch}',
                                  'date': 'October ${DateTime.now().day}, ${DateTime.now().year}',
                                  'status': 'Completed',
                                  'userName': widget.userName,
                                };
                                AppState.instance.addOrder(widget.userEmail, order);
                                Navigator.of(context).pop([order]);
                              },
                            ),
                          ],
                        );
                      });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Order Now', style: TextStyle(color: Colors.black)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSizeButton(String size) {
    final isSelected = _selectedSize == size;
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedSize = size;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.amber : Colors.grey[800],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
      ),
      child: Text(
        size,
        style: TextStyle(color: isSelected ? Colors.black : Colors.white),
      ),
    );
  }
}
