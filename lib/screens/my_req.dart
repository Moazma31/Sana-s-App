import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/req_model.dart';
import '../services/req_service.dart';
import 'req_detail.dart';

class MyReq extends StatelessWidget {
  MyReq({super.key});

  final ReqService service = ReqService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests'),
        backgroundColor: const Color(0xFFD62839),
        foregroundColor: Colors.white,
      ),
      body: user == null
          ? const Center(child: Text('Please login first'))
          : StreamBuilder<List<ReqModel>>(
        stream: service.myReq(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data!;

          if (requests.isEmpty) {
            return const Center(
              child: Text('No blood requests found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];

              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.bloodtype,
                    color: Color(0xFFD62839),
                  ),
                  title: Text(req.patient),
                  subtitle: Text(
                    '${req.bloodGroup} • ${req.hospital}\nStatus: ${req.status}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReqDetail(req: req),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}