import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/req_model.dart';
import '../services/req_service.dart';

class ReqDetail extends StatelessWidget {
  final ReqModel req;

  ReqDetail({super.key, required this.req});

  final ReqService service = ReqService();

  static const Color red = Color(0xFFD62839);
  static const Color dark = Color(0xFF241116);
  static const Color green = Color(0xFF168A55);

  int getStep(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0;
      case 'under review':
      case 'approved':
        return 1;
      case 'donor found':
      case 'donor matched':
      case 'matched':
        return 2;
      case 'completed':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3F4),
      appBar: AppBar(
        title: const Text('Request Tracking'),
        backgroundColor: red,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('requests')
            .doc(req.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load request'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('Request not found'),
            );
          }

          final data = snapshot.data!.data()!;
          final status = data['status']?.toString() ?? 'Pending';
          final currentReq = ReqModel.fromMap(data, req.id);

          final cancelled = status == 'Cancelled';
          final currentStep = getStep(status);

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: dark,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'LIVE REQUEST TRACKING',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      currentReq.patient,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${currentReq.bloodGroup} • ${currentReq.hospital}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'Status: $status',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'REQUEST PROGRESS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 20),

              if (cancelled)
                const Text(
                  '✖ Request Cancelled',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                _buildTimeline(currentStep),

              const SizedBox(height: 25),

              const Text(
                'REQUEST DETAILS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 12),

              _detail('Patient', currentReq.patient),
              _detail('Blood Group', currentReq.bloodGroup),
              _detail('Units', currentReq.units),
              _detail('Hospital', currentReq.hospital),
              _detail('City', currentReq.city),
              _detail('Contact', currentReq.phone),
              _detail('Urgency', currentReq.urgency),
              _detail('Details', currentReq.details),

              const SizedBox(height: 20),

              if (!cancelled && status != 'Completed')
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await service.cancelReq(currentReq.id);

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Request cancelled successfully'),
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  child: const Text('Cancel Request'),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTimeline(int currentStep) {
    const steps = [
      'Request Submitted',
      'Under Review',
      'Donor Matched',
      'Completed',
    ];

    return Column(
      children: List.generate(steps.length, (index) {
        final completed = index <= currentStep;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completed ? green : Colors.grey.shade300,
                    border: index == currentStep
                        ? Border.all(color: red, width: 3)
                        : null,
                    boxShadow: index == currentStep
                        ? [
                      BoxShadow(
                        color: red.withOpacity(0.25),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ]
                        : [],
                  ),
                  child: Center(
                    child: completed
                        ? const Text(
                      '✔',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    )
                        : const Icon(
                      Icons.circle_outlined,
                      color: Colors.grey,
                    ),
                  ),
                ),
                if (index != steps.length - 1)
                  Container(
                    width: 3,
                    height: 45,
                    color: index < currentStep
                        ? green
                        : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 15),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                steps[index],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: completed
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: completed ? dark : Colors.grey,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _detail(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}