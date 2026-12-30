import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/req_model.dart';
import '../services/req_service.dart';

class AdminScreen extends StatelessWidget {
  AdminScreen({super.key});

  final ReqService service = ReqService();

  Future<bool> checkAdmin() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return false;

    final token = await user.getIdTokenResult(true);

    return token.claims?['admin'] == true;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: checkAdmin(),
      builder: (context, adminSnapshot) {
        if (adminSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (adminSnapshot.data != true) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Access Denied\nAdmin permission required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin Panel'),
            backgroundColor: const Color(0xFFD62839),
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<List<ReqModel>>(
            stream: service.allReq(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final requests = snapshot.data!;

              final pending = requests
                  .where((r) => r.status == 'Pending')
                  .length;

              final approved = requests
                  .where((r) => r.status == 'Approved')
                  .length;

              final rejected = requests
                  .where((r) => r.status == 'Rejected')
                  .length;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        _countCard('Total', requests.length),
                        _countCard('Pending', pending),
                        _countCard('Approved', approved),
                        _countCard('Rejected', rejected),
                      ],
                    ),
                  ),
                  Expanded(
                    child: requests.isEmpty
                        ? const Center(child: Text('No requests found'))
                        : ListView.builder(
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  req.patient,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text('Blood Group: ${req.bloodGroup}'),
                                Text('Units: ${req.units}'),
                                Text('Hospital: ${req.hospital}'),
                                Text('City: ${req.city}'),
                                Text('Urgency: ${req.urgency}'),
                                Text('Status: ${req.status}'),

                                if (req.needsReview)
                                  Text(
                                    'TrustGuard: ${req.reviewReason}',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                const SizedBox(height: 10),

                                DropdownButtonFormField<String>(
                                  initialValue: req.status,
                                  decoration: const InputDecoration(
                                    labelText: 'Update Status',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: const [
                                    'Pending',
                                    'Under Review',
                                    'Approved',
                                    'Donor Matched',
                                    'Completed',
                                    'Rejected',
                                    'Cancelled',
                                  ].map((status) {
                                    return DropdownMenuItem(
                                      value: status,
                                      child: Text(status),
                                    );
                                  }).toList(),
                                  onChanged: (status) async {
                                    if (status == null) return;

                                    try {
                                      await service.updateStatus(
                                        req.id,
                                        status,
                                      );

                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Status updated to $status',
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Error: $e',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _countCard(String title, int count) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}