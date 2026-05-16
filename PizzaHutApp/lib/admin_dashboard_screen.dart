
import 'package:flutter/material.dart';
import 'package:pizza_hut_app/admin_profile_screen.dart';
import 'package:pizza_hut_app/app_state.dart';
import 'package:pizza_hut_app/food_management_screen.dart';
import 'package:pizza_hut_app/user_management_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const AdminDashboardHome(),
    const FoodManagementScreen(),
    const UserManagementScreen(),
    const AdminProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool showAppBar = _selectedIndex == 0;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1C1C1E),
        appBar: showAppBar
            ? AppBar(
                backgroundColor: const Color(0xFF1C1C1E),
                elevation: 0,
                title: const Text('Admin Dashboard', style: TextStyle(color: Colors.white)),
                centerTitle: true,
              )
            : null,
        body: _screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: const Color(0xFF1C1C1E),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.white54,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.fastfood),
              label: 'Food',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Users',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboardHome extends StatelessWidget {
  const AdminDashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                      'Total Orders', appState.totalOrders.toString(), Icons.shopping_cart),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                      'Total Customers', appState.totalCustomers.toString(), Icons.people),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                      'Total Sales', '₱${appState.totalSales.toStringAsFixed(2)}', Icons.attach_money),
                ),
              ],
            ),
            const SizedBox(height: 32), // Increased spacing
            _buildRecentActivities(appState.activities),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      color: const Color(0xFF1A2332),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: Colors.white70),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center,),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: const TextStyle(color: Color(0xFFFFC107), fontSize: 22, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivities(List<Map<String, dynamic>> activities) {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Activities', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (activities.isEmpty)
              const Center(
                  child: Text(
                'No recent activities to display.',
                style: TextStyle(color: Colors.white70),
              ))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  final time = activity['time'] as DateTime;
                  final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
                  final minute = time.minute.toString().padLeft(2, '0');
                  final period = time.hour >= 12 ? 'PM' : 'AM';
                  final formattedTime = '$hour:$minute $period';

                  return ListTile(
                    leading: const Icon(Icons.person, color: Colors.white70),
                    title: Text(activity['user']! as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text(activity['activity']! as String, style: const TextStyle(color: Colors.white70)),
                    trailing: Text(formattedTime, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
