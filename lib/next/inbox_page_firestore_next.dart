import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class InboxPageFirestoreNext extends StatelessWidget {
  final String currentAlias; // e.g. 'user2'
  const InboxPageFirestoreNext({super.key, required this.currentAlias});

  Stream<QuerySnapshot<Map<String, dynamic>>> _chats() {
    return FirebaseFirestore.instance
        .collection('chats')
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inbox')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _chats(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No chats'));
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final d = docs[i].data();
              final id = docs[i].id;
              final participants =
                  List<String>.from(d['participants'] ?? const []);
              // অন্য পাশের alias
              final other = participants.firstWhere(
                (p) => p != currentAlias,
                orElse: () => 'Unknown',
              );
              final title = other; // UI-তে realName ব্যবহার করবো না
              final subtitle = (d['lastMessage'] ?? '') as String;
              final avatarUrl = (d['avatarUrl'] ?? '') as String;

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage:
                      avatarUrl.isEmpty ? null : NetworkImage(avatarUrl),
                  child:
                      avatarUrl.isEmpty ? const Icon(Icons.person) : null,
                ),
                title: Text(title),
                subtitle: Text(subtitle),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/chat',
                    arguments: {
                      'chatId': id,
                      'name': title,
                      'imageUrl': avatarUrl,
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}