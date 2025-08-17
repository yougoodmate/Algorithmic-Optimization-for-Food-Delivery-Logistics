// main.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Main entry point of the application
void main() {
  runApp(const FoodDeliveryApp());
}

// The root widget of the application
class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Delivery Logistics',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomeScreen(),
    );
  }
}

// Represents the main screen of the app
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  // Mock data for demonstration purposes
  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'ORD-001',
      'restaurant': 'Pizza Palace',
      'destination': '123 Main St',
      'status': 'Pending'
    },
    {
      'id': 'ORD-002',
      'restaurant': 'Burger Barn',
      'destination': '456 Oak Ave',
      'status': 'Pending'
    },
    {
      'id': 'ORD-003',
      'restaurant': 'Sushi Station',
      'destination': '789 Pine Ln',
      'status': 'Pending'
    },
  ];

  String _optimizationResult = "No optimization run yet.";

  // Function to call the backend to run the optimization algorithm
  Future<void> _runOptimization() async {
    setState(() {
      _optimizationResult = "Optimizing...";
    });
    try {
      // Replace with your actual backend URL
      const backendUrl = 'http://127.0.0.1:5000/optimize';
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'orders': _orders}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _optimizationResult =
              "Optimized Batches:\n\n${const JsonEncoder.withIndent('  ').convert(data['batches'])}";
        });
      } else {
        setState(() {
          _optimizationResult = "Error: ${response.reasonPhrase}";
        });
      }
    } catch (e) {
      setState(() {
        _optimizationResult = "Failed to connect to backend. Is it running?";
      });
    }
  }

  // Builds the UI for the selected screen
  Widget _getScreenForIndex(int index) {
    switch (index) {
      case 0:
        return _buildMapScreen();
      case 1:
        return _buildOrdersScreen();
      case 2:
        return _buildWalletScreen();
      default:
        return _buildMapScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Delivery Dashboard'),
      ),
      body: _getScreenForIndex(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  // --- Screen Builder Methods ---

  // Mock map screen
  Widget _buildMapScreen() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[400]!),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 100, color: Colors.orange),
            SizedBox(height: 20),
            Text(
              'Live Map View',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'This is a placeholder for a real-time map integration like Google Maps.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Screen to display orders and run optimization
  Widget _buildOrdersScreen() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.local_shipping),
            label: const Text('Optimize Delivery Routes'),
            onPressed: _runOptimization,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Optimization Result:',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _optimizationResult,
                  style: const TextStyle(
                    color: Colors.lightGreenAccent,
                    fontFamily: 'monospace',
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Pending Orders:',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 3,
            child: ListView.builder(
              itemCount: _orders.length,
              itemBuilder: (context, index) {
                final order = _orders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4.0),
                  child: ListTile(
                    leading: const Icon(Icons.receipt, color: Colors.orange),
                    title: Text('${order['id']} - ${order['restaurant']}'),
                    subtitle: Text('To: ${order['destination']}'),
                    trailing: Text(order['status']!),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Mock wallet screen
  Widget _buildWalletScreen() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 8,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Text(
                    'Wallet Balance',
                    style: TextStyle(fontSize: 22, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '\$1,250.75',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWalletAction(Icons.add_circle, 'Add Funds'),
                      _buildWalletAction(Icons.arrow_circle_up, 'Withdraw'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Recent Transactions',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          // Placeholder for transaction list
        ],
      ),
    );
  }

  Widget _buildWalletAction(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 40, color: Colors.orange),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}
