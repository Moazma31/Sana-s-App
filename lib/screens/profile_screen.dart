import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../database/database_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LocalStorageService storage = LocalStorageService();

  Map<String, String> userData = {
    'name': '',
    'email': '',
    'phone': '',
    'bloodGroup': '',
  };

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final data = await LocalStorageService.getUserData(email: '');

      if (data.isNotEmpty) {
        userData = {
          'name': data['name'] ?? '',
          'email': data['email'] ?? '',
          'phone': data['phone'] ?? '',
          'bloodGroup': data['bloodGroup'] ?? '',
        };

        if (userData['email']!.isNotEmpty &&
            userData['name']!.isNotEmpty &&
            userData['phone']!.isNotEmpty &&
            userData['bloodGroup']!.isNotEmpty) {
          await DatabaseHelper.instance.saveOrUpdateDonor(
            name: userData['name']!,
            email: userData['email']!,
            phone: userData['phone']!,
            bloodGroup: userData['bloodGroup']!,
          );
        }
      }
    } catch (e) {
      debugPrint('Profile loading error: $e');
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF100B0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF801B2C),
        foregroundColor: Colors.white,
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                loading = true;
              });
              loadProfile();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFD62839),
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),

          const Center(
            child: Icon(
              Icons.account_circle,
              size: 100,
              color: Color(0xFFD62839),
            ),
          ),

          const SizedBox(height: 25),

          profileItem(
            Icons.person,
            'Name',
            userData['name'] ?? '',
          ),

          profileItem(
            Icons.email,
            'Email',
            userData['email'] ?? '',
          ),

          profileItem(
            Icons.phone,
            'Phone',
            userData['phone'] ?? '',
          ),

          profileItem(
            Icons.bloodtype,
            'Blood Group',
            userData['bloodGroup'] ?? '',
          ),
        ],
      ),
    );
  }

  Widget profileItem(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      color: const Color(0xFF211518),
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: Color(0xFF801B2C),
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFFD62839),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
          ),
        ),
        subtitle: Text(
          value.isEmpty ? 'Not available' : value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}