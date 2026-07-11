import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:medi_remind/auth/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = const [
    _PlaceholderTab(label: 'Home Overview'),
    _PlaceholderTab(label: 'Medications List'),
    _PlaceholderTab(label: 'Alerts'),
    const DynamicProfileTab(),
  ];

  final List<String> _titles = const [
    'Home',
    'Medications',
    'Alerts',
    'Profile',
  ];

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
      ),
      body: _tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabTapped,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: 'Meds',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String label;
  const _PlaceholderTab({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label\n(coming soon)',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18, color: Colors.grey),
      ),
    );
  }
}


class DynamicProfileTab extends StatefulWidget {
  const DynamicProfileTab({super.key});

  @override
  State<DynamicProfileTab> createState() => _DynamicProfileTabState();
}

class _DynamicProfileTabState extends State<DynamicProfileTab> {
  final AuthService _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _auth.getCurrentUserData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData) {
          return const Center(child: Text("Unable to load profile settings data."));
        }

        var data = snapshot.data!;
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40))),
              const SizedBox(height: 24),
              Text('Name: ${data['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Email: ${data['email']}', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text('Role: ${data['role'].toString().toUpperCase()}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/profile-settings');
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Account Settings'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.missedColor),
                onPressed: () async {
                  await _auth.signOut();
                  Navigator.pushReplacementNamed(context, '/welcome');
                },
                child: const Text('Log Out', style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        );
      },
    );
  }
}