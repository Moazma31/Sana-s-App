import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/notify_model.dart';
import '../services/notify_service.dart';

class NotifyScreen extends StatelessWidget {
  NotifyScreen({super.key});

  final NotifyService service = NotifyService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFFD62839),
        foregroundColor: Colors.white,
      ),
      body: user == null
          ? const Center(child: Text('Please login first'))
          : StreamBuilder<List<NotifyModel>>(
        stream: service.getNotify(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load notifications'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final items = snapshot.data!;

          if (items.isEmpty) {
            return const Center(
              child: Text('No notifications yet'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];

              return Card(
                child: ListTile(
                  leading: Icon(
                    item.isRead
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                    color: const Color(0xFFD62839),
                  ),
                  title: Text(item.title),
                  subtitle: Text(item.message),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await service.deleteNotify(item.id);
                    },
                  ),
                  onTap: () async {
                    if (!item.isRead) {
                      await service.readNotify(item.id);
                    }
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