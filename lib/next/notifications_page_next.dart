import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationsPageNext extends StatelessWidget {
  const NotificationsPageNext({super.key});

  // ---- change this to the current user id you want to see
  static const String _currentUserId = 'demo_user';

  Stream<QuerySnapshot<Map<String, dynamic>>> _stream() {
    // your collection in Firestore is singular: "notification"
    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection('notification')
        .where('userId', isEqualTo: _currentUserId)
        .orderBy('createdAt', descending: true);

    return q.snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            // If a composite index is missing you’ll see an error here.
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Could not load notifications:\n${snap.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No notifications'));
          }

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final data = docs[i].data();
              final title = (data['title'] ?? 'New message').toString();
              final body  = (data['body']  ?? '').toString();
              final read  = (data['read']  ?? false) == true;
              final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

              return ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(title),
                subtitle: Text(
                  body.isEmpty ? (createdAt?.toLocal().toString() ?? '') : body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: read ? null : const Icon(Icons.fiber_new, size: 18),
                onTap: () {
                  // mark as read
                  docs[i].reference.update({'read': true});
                },
              );
            },
          );
        },
      ),
    );
  }
}