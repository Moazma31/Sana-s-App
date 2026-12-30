import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final service = FirestoreService();

  String selectedGroup = 'A+';
  bool loading = false;
  List<Map<String, dynamic>> donors = [];

  final groups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  Future<void> search() async {
    setState(() => loading = true);

    try {
      donors = await service.searchDonors(selectedGroup);
    } catch (e) {
      donors = [];
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Donors'),
        backgroundColor: const Color(0xFF9D1426),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedGroup,
              decoration: const InputDecoration(
                labelText: 'Select Blood Group',
                border: OutlineInputBorder(),
              ),
              items: groups.map((g) =>
                  DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedGroup = value);
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loading ? null : search,
              child: const Text('Search Donors'),
            ),
            const SizedBox(height: 12),
            if (loading) const CircularProgressIndicator(),
            Expanded(
              child: donors.isEmpty && !loading
                  ? const Center(child: Text('No donors found.'))
                  : ListView.builder(
                itemCount: donors.length,
                itemBuilder: (context, index) {
                  final donor = donors[index];

                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFD62839),
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(donor['name'] ?? 'Donor'),
                      subtitle: Text(
                        '${donor['bloodGroup'] ?? ''}\n'
                            '${donor['phone'] ?? ''}\n'
                            '${donor['email'] ?? ''}',
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}